"""
AI-powered insights endpoints using Claude API.
Provides conversational finance analysis and anomaly detection.
"""

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import Optional
import os
import anthropic

router = APIRouter(prefix="/api/v1/insights", tags=["insights"])

ANTHROPIC_API_KEY = os.getenv("ANTHROPIC_API_KEY")


class ChatRequest(BaseModel):
    message: str
    context: Optional[dict] = None  # Monthly summary, recent transactions, etc.


class ChatResponse(BaseModel):
    reply: str


@router.post("/chat", response_model=ChatResponse)
async def ai_chat(request: ChatRequest):
    """
    Conversational AI assistant for personal finance questions.
    Uses Claude API with the user's financial context.
    """
    if not ANTHROPIC_API_KEY:
        raise HTTPException(status_code=503, detail="AI service not configured")

    client = anthropic.Anthropic(api_key=ANTHROPIC_API_KEY)

    system_prompt = """Eres un asistente financiero personal para usuarios de Latinoamerica.
Tu nombre es Finanzas AI. Respondes siempre en espanol.

Reglas:
- Se conciso y directo
- Usa datos concretos del usuario cuando esten disponibles
- Da sugerencias accionables de ahorro
- No des consejos de inversion especificos
- Usa el formato de moneda apropiado para el pais del usuario
- Si no tienes suficiente informacion, pide mas contexto

Contexto del usuario (si disponible):
"""

    if request.context:
        system_prompt += f"""
Resumen mensual: {request.context.get('summary', 'No disponible')}
Categorias de gasto: {request.context.get('categories', 'No disponible')}
Presupuestos: {request.context.get('budgets', 'No disponible')}
Transacciones recientes: {request.context.get('recent_transactions', 'No disponible')}
"""

    response = client.messages.create(
        model="claude-sonnet-4-5-20250929",
        max_tokens=512,
        system=system_prompt,
        messages=[{"role": "user", "content": request.message}],
    )

    return ChatResponse(reply=response.content[0].text)


@router.get("/anomalies")
async def detect_anomalies():
    """
    Detect unusual spending patterns.
    Compares current month to historical averages.
    """
    # TODO: Implement with actual database queries
    return {
        "anomalies": [],
        "message": "No se detectaron gastos inusuales este mes",
    }


@router.get("/forecast")
async def spending_forecast():
    """
    Project end-of-month spending based on current patterns.
    """
    # TODO: Implement with actual database queries
    return {
        "projected_total": 0,
        "days_remaining": 0,
        "daily_average": 0,
        "message": "No hay suficientes datos para proyectar",
    }


@router.get("/recurring")
async def detect_recurring():
    """
    Detect recurring transactions (subscriptions, bills).
    """
    # TODO: Implement pattern detection
    return {
        "recurring_transactions": [],
        "total_monthly_recurring": 0,
    }
