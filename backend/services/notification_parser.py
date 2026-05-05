"""
Server-side notification parser for the Finanzas app.
Uses regex patterns first, falls back to Claude API for ambiguous cases.
"""

import re
import os
from typing import Optional
from pydantic import BaseModel
from enum import Enum
import anthropic


class ParsedTransaction(BaseModel):
    amount: float
    currency: str
    merchant: str
    bank: str
    transaction_type: str  # expense, income, transfer
    category: str
    confidence: float
    raw_text: str


CATEGORIES = [
    "groceries", "transport", "restaurants", "entertainment",
    "utilities", "transfer", "salary", "shopping",
    "health", "education", "housing", "savings", "other",
]

# Bank notification regex patterns
BANK_PATTERNS = {
    # Mexico
    "bbva_mx": {
        "currency": "MXN",
        "patterns": [
            (r"BBVA:?\s*[Cc]ompra\s+por\s+\$?([\d,.]+)\s*(?:MXN)?\s*en\s+(.+?)(?:\.\s*[Ss]aldo|$)", "expense"),
            (r"BBVA:?\s*[Rr]etiro\s+(?:de\s+)?\$?([\d,.]+)\s*(?:en\s+)?(.+?)(?:\.|$)", "expense"),
            (r"BBVA:?\s*[Tt]ransferencia\s+enviada\s+por\s+\$?([\d,.]+)\s*(?:a\s+)?(.+?)(?:\.|$)", "transfer"),
            (r"BBVA:?\s*[Tt]ransferencia\s+recibida\s+por\s+\$?([\d,.]+)\s*(?:de\s+)?(.+?)(?:\.|$)", "income"),
        ],
    },
    "santander_mx": {
        "currency": "MXN",
        "patterns": [
            (r"Santander:?\s*[Cc]argo\s+\$?([\d,.]+)\s+(.+?)$", "expense"),
            (r"Santander:?\s*[Aa]bono\s+\$?([\d,.]+)\s+(.+?)$", "income"),
        ],
    },
    "citibanamex": {
        "currency": "MXN",
        "patterns": [
            (r"Citibanamex:?\s*[Cc]argo\s+en\s+tu\s+\w+\s+por\s+\$?([\d,.]+)\s*(?:en\s+)?(.+?)$", "expense"),
        ],
    },
    # Argentina
    "mercadopago": {
        "currency": "ARS",
        "patterns": [
            (r"Mercado\s*Pago:?\s*[Pp]agaste\s+\$?([\d.,]+)\s+(?:en\s+)?(.+?)$", "expense"),
            (r"Mercado\s*Pago:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$", "income"),
            (r"Mercado\s*Pago:?\s*[Ee]nviaste\s+\$?([\d.,]+)\s+a\s+(.+?)$", "transfer"),
        ],
    },
    # Colombia
    "bancolombia": {
        "currency": "COP",
        "patterns": [
            (r"Bancolombia:?\s*[Cc]ompra\s+(?:aprobada\s+)?por\s+\$?([\d.,]+)\s*(?:COP)?\s*en\s+(.+?)$", "expense"),
            (r"Bancolombia\s+le\s+informa\s+\w+\s+por\s+\$?([\d.,]+)\s*en\s+(.+?)$", "expense"),
        ],
    },
    "nequi": {
        "currency": "COP",
        "patterns": [
            (r"Nequi:?\s*[Ee]nviaste\s+\$?([\d.,]+)\s+a\s+(.+?)$", "transfer"),
            (r"Nequi:?\s*[Rr]ecibiste\s+\$?([\d.,]+)\s+de\s+(.+?)$", "income"),
        ],
    },
    # Chile
    "bancoestado": {
        "currency": "CLP",
        "patterns": [
            (r"BancoEstado:?\s*[Cc]ompra\s+\$?([\d.,]+)\s*(?:CLP)?\s+(.+?)$", "expense"),
        ],
    },
    # Peru
    "bcp": {
        "currency": "PEN",
        "patterns": [
            (r"BCP:?\s*[Oo]peraci[oó]n\s+realizada\s+S/?\s*([\d,.]+)\s*(?:en\s+)?(.+?)$", "expense"),
            (r"BCP:?\s*[Cc]ompra\s+con\s+tarjeta\s+S/?\s*([\d,.]+)\s+(.+?)$", "expense"),
        ],
    },
    "yape": {
        "currency": "PEN",
        "patterns": [
            (r"Yape:?\s*[Ee]nviaste\s+S/?\s*([\d,.]+)\s+a\s+(.+?)$", "transfer"),
            (r"Yape:?\s*[Rr]ecibiste\s+S/?\s*([\d,.]+)\s+de\s+(.+?)$", "income"),
        ],
    },
}


def parse_amount(amount_str: str, currency: str) -> float:
    """Parse amount string according to currency formatting conventions."""
    cleaned = amount_str
    if currency in ("ARS", "BRL"):
        cleaned = cleaned.replace(".", "").replace(",", ".")
    elif currency in ("COP", "CLP"):
        cleaned = cleaned.replace(".", "").replace(",", "")
    else:
        cleaned = cleaned.replace(",", "")
    return float(cleaned)


def parse_notification(text: str) -> Optional[ParsedTransaction]:
    """Parse a bank notification using regex patterns."""
    text = text.strip()
    if not text:
        return None

    for bank_id, config in BANK_PATTERNS.items():
        for pattern, tx_type in config["patterns"]:
            match = re.search(pattern, text)
            if match:
                amount_str = match.group(1)
                merchant = match.group(2).strip() if match.lastindex >= 2 else "Unknown"
                amount = parse_amount(amount_str, config["currency"])

                return ParsedTransaction(
                    amount=amount,
                    currency=config["currency"],
                    merchant=merchant,
                    bank=bank_id,
                    transaction_type=tx_type,
                    category="other",  # Will be enriched by AI
                    confidence=0.9,
                    raw_text=text,
                )

    return None


async def parse_with_ai(text: str) -> Optional[ParsedTransaction]:
    """Fall back to Claude API for unrecognized notification formats."""
    client = anthropic.Anthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))

    response = client.messages.create(
        model="claude-sonnet-4-5-20250929",
        max_tokens=256,
        system="""Extract transaction details from this bank notification.
Return ONLY a JSON object with these fields:
- amount (number, always positive)
- currency (one of: MXN, ARS, COP, CLP, PEN, USD, BRL)
- merchant (string)
- bank (string)
- transaction_type (one of: expense, income, transfer)
- category (one of: groceries, transport, restaurants, entertainment, utilities, transfer, salary, shopping, health, education, housing, savings, other)

Return null if the text is not a financial notification.""",
        messages=[{"role": "user", "content": text}],
    )

    import json
    try:
        result = json.loads(response.content[0].text)
        if result is None:
            return None

        return ParsedTransaction(
            amount=result["amount"],
            currency=result["currency"],
            merchant=result["merchant"],
            bank=result.get("bank", "unknown"),
            transaction_type=result["transaction_type"],
            category=result["category"],
            confidence=0.85,
            raw_text=text,
        )
    except (json.JSONDecodeError, KeyError):
        return None
