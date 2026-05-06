class PeruBank {
  final String id;
  final String name;
  final String shortName;
  final List<String> emailDomains;
  final List<RegExp> notificationPatterns;

  const PeruBank({
    required this.id,
    required this.name,
    required this.shortName,
    required this.emailDomains,
    required this.notificationPatterns,
  });
}

final List<PeruBank> peruBanks = [
  PeruBank(
    id: 'bcp',
    name: 'Banco de Credito del Peru',
    shortName: 'BCP',
    emailDomains: ['viabcp.com', 'bcp.com.pe'],
    notificationPatterns: [
      RegExp(
        r'BCP[:\s]+.*?(?:operaci[oó]n|compra|cargo|pago).*?(?:S/|PEN|USD|\$)\s*([\d,]+\.?\d*)\s*(?:en|a)\s+(.+)',
        caseSensitive: false,
      ),
      RegExp(
        r'BCP[:\s]+.*?[Tt]ransferencia.*?(?:S/|PEN|\$)\s*([\d,]+\.?\d*)',
        caseSensitive: false,
      ),
    ],
  ),
  PeruBank(
    id: 'yape',
    name: 'Yape (BCP)',
    shortName: 'Yape',
    emailDomains: ['yape.com.pe', 'viabcp.com'],
    notificationPatterns: [
      RegExp(
        r'Yape[:\s]+.*?[Ee]nviaste\s+(?:S/|PEN)\s*([\d,]+\.?\d*)\s+a\s+(.+)',
        caseSensitive: false,
      ),
      RegExp(
        r'Yape[:\s]+.*?[Rr]ecibiste\s+(?:S/|PEN)\s*([\d,]+\.?\d*)\s+de\s+(.+)',
        caseSensitive: false,
      ),
      RegExp(
        r'Yape[:\s]+.*?[Pp]agaste\s+(?:S/|PEN)\s*([\d,]+\.?\d*)\s+en\s+(.+)',
        caseSensitive: false,
      ),
    ],
  ),
  PeruBank(
    id: 'interbank',
    name: 'Interbank',
    shortName: 'Interbank',
    emailDomains: ['interbank.pe', 'interbank.com.pe'],
    notificationPatterns: [
      RegExp(
        r'Interbank[:\s]+.*?(?:compra|cargo|consumo).*?(?:S/|PEN|\$)\s*([\d,]+\.?\d*)\s*(.+)',
        caseSensitive: false,
      ),
      RegExp(
        r'Interbank[:\s]+.*?[Pp]lin.*?(?:S/|PEN)\s*([\d,]+\.?\d*)',
        caseSensitive: false,
      ),
    ],
  ),
  PeruBank(
    id: 'bbva',
    name: 'BBVA Peru',
    shortName: 'BBVA',
    emailDomains: ['bbva.pe', 'bbvacontinental.pe'],
    notificationPatterns: [
      RegExp(
        r'BBVA[:\s]+.*?(?:consumo|compra|cargo|operaci[oó]n).*?(?:S/|PEN|\$)\s*([\d,]+\.?\d*)\s*(?:en|a)?\s*(.+)?',
        caseSensitive: false,
      ),
      RegExp(
        r'BBVA[:\s]+.*?[Pp]lin.*?(?:S/|PEN)\s*([\d,]+\.?\d*)',
        caseSensitive: false,
      ),
    ],
  ),
  PeruBank(
    id: 'scotiabank',
    name: 'Scotiabank Peru',
    shortName: 'Scotiabank',
    emailDomains: ['scotiabank.com.pe'],
    notificationPatterns: [
      RegExp(
        r'Scotiabank[:\s]+.*?(?:compra|cargo|consumo).*?(?:S/|PEN|\$)\s*([\d,]+\.?\d*)\s*(?:en)?\s*(.+)?',
        caseSensitive: false,
      ),
    ],
  ),
  PeruBank(
    id: 'banbif',
    name: 'BanBif',
    shortName: 'BanBif',
    emailDomains: ['banbif.com.pe'],
    notificationPatterns: [
      RegExp(
        r'BanBif[:\s]+.*?(?:compra|cargo|consumo).*?(?:S/|PEN|\$)\s*([\d,]+\.?\d*)\s*(?:en)?\s*(.+)?',
        caseSensitive: false,
      ),
    ],
  ),
  PeruBank(
    id: 'plin',
    name: 'Plin',
    shortName: 'Plin',
    emailDomains: [],
    notificationPatterns: [
      RegExp(
        r'[Pp]lin[:\s]+.*?(?:enviado|recibido|pagaste).*?(?:S/|PEN)\s*([\d,]+\.?\d*)',
        caseSensitive: false,
      ),
    ],
  ),
];
