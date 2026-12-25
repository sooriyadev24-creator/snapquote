import 'dart:convert';
import 'dart:math';

enum DocType { quote, invoice }

enum DocStatus { draft, sent, approved, pending, paid, overdue }

class CurrencyOption {
  final String code;
  final String symbol;
  final String defaultTaxLabel;
  final double defaultTaxRate;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.defaultTaxLabel,
    required this.defaultTaxRate,
  });

  static const List<CurrencyOption> all = [
    CurrencyOption(code: 'USD', symbol: r'$', defaultTaxLabel: 'Tax', defaultTaxRate: 8),
    CurrencyOption(code: 'INR', symbol: '₹', defaultTaxLabel: 'GST', defaultTaxRate: 18),
    CurrencyOption(code: 'GBP', symbol: '£', defaultTaxLabel: 'VAT', defaultTaxRate: 20),
    CurrencyOption(code: 'EUR', symbol: '€', defaultTaxLabel: 'VAT', defaultTaxRate: 19),
    CurrencyOption(code: 'AUD', symbol: r'A$', defaultTaxLabel: 'GST', defaultTaxRate: 10),
  ];

  static CurrencyOption byCode(String code) {
    return all.firstWhere((c) => c.code == code, orElse: () => all.first);
  }
}

class LineItem {
  String name;
  double qty;
  double unitPrice;

  LineItem({required this.name, this.qty = 1, required this.unitPrice});

  double get total => qty * unitPrice;

  Map<String, dynamic> toJson() => {
        'name': name,
        'qty': qty,
        'unitPrice': unitPrice,
      };

  factory LineItem.fromJson(Map<String, dynamic> json) => LineItem(
        name: json['name'] as String? ?? 'Service',
        qty: (json['qty'] as num?)?.toDouble() ?? 1,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      );
}

class RateItem {
  final String id;
  String name;
  double unitPrice;
  String unit;

  RateItem({
    required this.id,
    required this.name,
    required this.unitPrice,
    this.unit = 'job',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unitPrice': unitPrice,
        'unit': unit,
      };

  factory RateItem.fromJson(Map<String, dynamic> json) => RateItem(
        id: json['id'] as String? ?? 'rate-${Random().nextInt(9999)}',
        name: json['name'] as String? ?? 'Service',
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] as String? ?? 'job',
      );
}

class BusinessDoc {
  String id;
  DocType type;
  DocStatus status;
  String clientName;
  String clientPhone;
  String clientEmail;
  String createdDate;
  String dueDate;
  List<LineItem> items;
  double taxRate;
  double discount;
  String notes;

  BusinessDoc({
    required this.id,
    required this.type,
    required this.status,
    required this.clientName,
    this.clientPhone = '',
    this.clientEmail = '',
    required this.createdDate,
    required this.dueDate,
    required this.items,
    this.taxRate = 8,
    this.discount = 0,
    this.notes = '',
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get discountedSubtotal => max(0, subtotal - discount);
  double get taxAmount => discountedSubtotal * (taxRate / 100);
  double get grandTotal => discountedSubtotal + taxAmount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'status': status.name,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'clientEmail': clientEmail,
        'createdDate': createdDate,
        'dueDate': dueDate,
        'items': items.map((e) => e.toJson()).toList(),
        'taxRate': taxRate,
        'discount': discount,
        'notes': notes,
      };

  factory BusinessDoc.fromJson(Map<String, dynamic> json) => BusinessDoc(
        id: json['id'] as String? ?? 'DOC-0001',
        type: DocType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => DocType.quote,
        ),
        status: DocStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => DocStatus.sent,
        ),
        clientName: json['clientName'] as String? ?? 'Client',
        clientPhone: json['clientPhone'] as String? ?? '',
        clientEmail: json['clientEmail'] as String? ?? '',
        createdDate: json['createdDate'] as String? ?? todayLabel(),
        dueDate: json['dueDate'] as String? ?? plusDaysLabel(7),
        items: ((json['items'] as List<dynamic>?) ?? [])
            .map((e) => LineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        taxRate: (json['taxRate'] as num?)?.toDouble() ?? 8,
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        notes: json['notes'] as String? ?? '',
      );
}

class BusinessProfile {
  String businessName;
  String ownerName;
  String phone;
  String email;
  String paymentLink;
  String currencyCode;
  String taxLabel;
  double defaultTaxRate;
  String footerTerms;

  BusinessProfile({
    this.businessName = 'VoltCraft Electrical',
    this.ownerName = 'Alex Rivera',
    this.phone = '+1 555-0140',
    this.email = 'alex@voltcraft.example',
    this.paymentLink = 'https://pay.snapquote.app/voltcraft',
    this.currencyCode = 'USD',
    this.taxLabel = 'Tax',
    this.defaultTaxRate = 8,
    this.footerTerms = 'Thank you for your business! Payment due within 7 days.',
  });

  CurrencyOption get currency => CurrencyOption.byCode(currencyCode);

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'ownerName': ownerName,
        'phone': phone,
        'email': email,
        'paymentLink': paymentLink,
        'currencyCode': currencyCode,
        'taxLabel': taxLabel,
        'defaultTaxRate': defaultTaxRate,
        'footerTerms': footerTerms,
      };

  factory BusinessProfile.fromJson(Map<String, dynamic> json) => BusinessProfile(
        businessName: json['businessName'] as String? ?? 'VoltCraft Electrical',
        ownerName: json['ownerName'] as String? ?? 'Alex Rivera',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        paymentLink: json['paymentLink'] as String? ?? '',
        currencyCode: json['currencyCode'] as String? ?? 'USD',
        taxLabel: json['taxLabel'] as String? ?? 'Tax',
        defaultTaxRate: (json['defaultTaxRate'] as num?)?.toDouble() ?? 8,
        footerTerms: json['footerTerms'] as String? ??
            'Thank you for your business! Payment due within 7 days.',
      );
}

class SnapQuoteState {
  static const int freeMonthlyLimit = 3;

  BusinessProfile profile;
  List<BusinessDoc> docs;
  List<RateItem> rateCard;
  bool isPro;
  String activePlanId; // 'annual', 'weekly', 'monthly'
  int voiceCredits;
  int nextDocNum;

  SnapQuoteState({
    required this.profile,
    required this.docs,
    required this.rateCard,
    this.isPro = false,
    this.activePlanId = 'annual',
    this.voiceCredits = 10,
    this.nextDocNum = 1045,
  });

  int get freeDocsUsed => docs.length;
  bool get canCreateFreeDoc => isPro || freeDocsUsed < freeMonthlyLimit;

  String formatMoney(double amount) {
    final sym = profile.currency.symbol;
    final rounded = amount.round();
    final str = rounded.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buf.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(',');
      }
    }
    return '${amount < 0 ? '-' : ''}$sym$buf';
  }

  String generateDocId(DocType type) {
    final prefix = type == DocType.quote ? 'QT' : 'INV';
    final id = '$prefix-$nextDocNum';
    nextDocNum++;
    return id;
  }

  String toJsonString() => jsonEncode({
        'profile': profile.toJson(),
        'docs': docs.map((e) => e.toJson()).toList(),
        'rateCard': rateCard.map((e) => e.toJson()).toList(),
        'isPro': isPro,
        'activePlanId': activePlanId,
        'voiceCredits': voiceCredits,
        'nextDocNum': nextDocNum,
      });

  factory SnapQuoteState.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return SnapQuoteState(
      profile: BusinessProfile.fromJson(
        (map['profile'] as Map<String, dynamic>?) ?? {},
      ),
      docs: ((map['docs'] as List<dynamic>?) ?? [])
          .map((e) => BusinessDoc.fromJson(e as Map<String, dynamic>))
          .toList(),
      rateCard: ((map['rateCard'] as List<dynamic>?) ?? [])
          .map((e) => RateItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      isPro: map['isPro'] as bool? ?? false,
      activePlanId: map['activePlanId'] as String? ?? 'annual',
      voiceCredits: map['voiceCredits'] as int? ?? 10,
      nextDocNum: map['nextDocNum'] as int? ?? 1045,
    );
  }

  factory SnapQuoteState.seeded() {
    return SnapQuoteState(
      profile: BusinessProfile(),
      isPro: false,
      voiceCredits: 10,
      nextDocNum: 1045,
      docs: [
        BusinessDoc(
          id: 'INV-1042',
          type: DocType.invoice,
          status: DocStatus.paid,
          clientName: 'Elena Rostova',
          clientPhone: '+1 555-0148',
          clientEmail: 'elena@example.com',
          createdDate: 'Dec 21, 2026',
          dueDate: 'Dec 28, 2026',
          taxRate: 8,
          items: [
            LineItem(name: 'Panel breaker replacement', qty: 1, unitPrice: 280),
            LineItem(name: 'Diagnostic & safety test', qty: 1, unitPrice: 85),
          ],
          notes: 'Paid via card link. 12-month labor warranty included.',
        ),
        BusinessDoc(
          id: 'INV-1043',
          type: DocType.invoice,
          status: DocStatus.overdue,
          clientName: 'Marcus Chen',
          clientPhone: '+1 555-0192',
          clientEmail: 'marcus@example.com',
          createdDate: 'Dec 10, 2026',
          dueDate: 'Dec 17, 2026',
          taxRate: 8,
          items: [
            LineItem(name: 'EV charger 240V outlet install', qty: 1, unitPrice: 420),
            LineItem(name: '6-AWG copper wire (ft)', qty: 25, unitPrice: 4),
          ],
          notes: 'Overdue by 8 days — send WhatsApp reminder.',
        ),
        BusinessDoc(
          id: 'QT-1044',
          type: DocType.quote,
          status: DocStatus.sent,
          clientName: 'Priya Nair',
          clientPhone: '+91 98200 11223',
          clientEmail: 'priya@example.com',
          createdDate: 'Dec 24, 2026',
          dueDate: 'Jan 7, 2027',
          taxRate: 8,
          items: [
            LineItem(name: 'Kitchen LED recessed lights', qty: 6, unitPrice: 55),
            LineItem(name: 'Smart dimmer switch install', qty: 2, unitPrice: 75),
          ],
          notes: 'Quote valid for 14 days. Materials included.',
        ),
      ],
      rateCard: [
        RateItem(id: 'r1', name: 'Service Call / Diagnostic', unitPrice: 85, unit: 'visit'),
        RateItem(id: 'r2', name: 'Hourly Labor Rate', unitPrice: 95, unit: 'hr'),
        RateItem(id: 'r3', name: 'AC Deep Clean & Gas Top-up', unitPrice: 180, unit: 'unit'),
        RateItem(id: 'r4', name: 'Breaker Panel Inspection', unitPrice: 140, unit: 'job'),
        RateItem(id: 'r5', name: 'Smart Thermostat Setup', unitPrice: 110, unit: 'unit'),
      ],
    );
  }
}

class ParsedVoiceQuote {
  final DocType type;
  final String clientName;
  final List<LineItem> items;
  final double taxRate;
  final int dueDays;

  ParsedVoiceQuote({
    required this.type,
    required this.clientName,
    required this.items,
    required this.taxRate,
    this.dueDays = 7,
  });
}

/// Zero-latency offline natural-language parser for field contractors.
/// Example: "Quote AC deep clean $180 + gas refill $65 for Rahul Sharma 18% GST"
ParsedVoiceQuote parseVoiceTranscript(String input, {double defaultTax = 8}) {
  final trimmed = input.trim();
  final lower = trimmed.toLowerCase();
  final isInvoice = lower.contains('invoice') || lower.contains('bill ');
  final type = isInvoice ? DocType.invoice : DocType.quote;

  // Client extraction ("for First Last")
  final clientRegex = RegExp(r'\bfor\s+([A-Za-z][A-Za-z]+(?:\s+[A-Za-z]+)?)');
  final clientMatch = clientRegex.firstMatch(trimmed);
  final rawClient = clientMatch?.group(1)?.trim();
  final clientName = (rawClient != null && rawClient.isNotEmpty)
      ? rawClient
          .split(' ')
          .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ')
      : 'Walk-in Client';

  // Tax extraction ("18% GST", "10% tax", "20% vat")
  final taxRegex = RegExp(r'(\d+(?:\.\d+)?)\s*%\s*(?:tax|gst|vat)?', caseSensitive: false);
  final taxMatch = taxRegex.firstMatch(trimmed);
  final taxRate = taxMatch != null
      ? (double.tryParse(taxMatch.group(1)!) ?? defaultTax)
      : defaultTax;

  // Due days extraction ("due in 14 days")
  final dueRegex = RegExp(r'due\s+(?:in\s+)?(\d+)\s*days?', caseSensitive: false);
  final dueMatch = dueRegex.firstMatch(trimmed);
  final dueDays = dueMatch != null ? (int.tryParse(dueMatch.group(1)!) ?? 7) : 7;

  // Line items extraction split by +, comma, or " and "
  final segments = trimmed
      .split(RegExp(r'\+|,|\band\b', caseSensitive: false))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty);

  final items = <LineItem>[];
  final itemRegex = RegExp(r'^(.*?)(?:\$|₹|£|€|\b)(\d+(?:\.\d{1,2})?)\b');

  for (final seg in segments) {
    final cleanedSeg = seg
        .replaceAll(RegExp(r'\d+(?:\.\d+)?\s*%\s*(?:tax|gst|vat)?', caseSensitive: false), '')
        .replaceAll(RegExp(r'due\s+(?:in\s+)?\d+\s*days?', caseSensitive: false), '')
        .trim();
    if (cleanedSeg.isEmpty) continue;
    final match = itemRegex.firstMatch(cleanedSeg);
    if (match != null) {
      final price = double.tryParse(match.group(2) ?? '');
      if (price != null && price > 0) {
        var label = (match.group(1) ?? '')
            .replaceAll(RegExp(r'^(quote|invoice|bill)\s+', caseSensitive: false), '')
            .replaceAll(RegExp(r'\bfor\s+[A-Za-z]+(?:\s+[A-Za-z]+)?', caseSensitive: false), '')
            .replaceAll(RegExp(r'[\$₹£€]'), '')
            .trim();
        if (label.isEmpty) label = 'Service Job';
        label = '${label[0].toUpperCase()}${label.substring(1)}';
        items.add(LineItem(name: label, qty: 1, unitPrice: price));
      }
    }
  }

  if (items.isEmpty) {
    items.add(
      LineItem(
        name: trimmed.isEmpty ? 'Service Job' : trimmed.substring(0, min(32, trimmed.length)),
        qty: 1,
        unitPrice: 150,
      ),
    );
  }

  return ParsedVoiceQuote(
    type: type,
    clientName: clientName,
    items: items,
    taxRate: taxRate,
    dueDays: dueDays,
  );
}

String todayLabel() => _formatDate(DateTime.now());
String plusDaysLabel(int days) => _formatDate(DateTime.now().add(Duration(days: days)));

String _formatDate(DateTime dt) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
}

String buildShareMessage(BusinessDoc doc, SnapQuoteState state, {String chaserTone = 'standard'}) {
  final total = state.formatMoney(doc.grandTotal);
  final label = doc.type == DocType.quote ? 'Quote' : 'Invoice';
  final payLine = state.profile.paymentLink.isNotEmpty
      ? '\nPay / View: ${state.profile.paymentLink}'
      : '';

  if (chaserTone == 'day3') {
    return 'Hi ${doc.clientName}, quick friendly reminder that $label ${doc.id} ($total) from ${state.profile.businessName} is due on ${doc.dueDate}. Let me know if you need anything!$payLine';
  }
  if (chaserTone == 'day7') {
    return 'Hi ${doc.clientName}, following up on $label ${doc.id} for $total, which is now 7 days past due. Could you confirm when payment will go through? Thank you! — ${state.profile.businessName}$payLine';
  }
  if (chaserTone == 'day14') {
    return 'Hi ${doc.clientName}, this is a final reminder for overdue $label ${doc.id} ($total) from ${state.profile.businessName}. Please settle at your earliest convenience.$payLine';
  }

  final lines = doc.items
      .map((i) => '• ${i.name} (x${i.qty.toStringAsFixed(i.qty % 1 == 0 ? 0 : 1)}) — ${state.formatMoney(i.total)}')
      .join('\n');
  return '${state.profile.businessName} — $label ${doc.id}\nHi ${doc.clientName},\n\n$lines\n\n${state.profile.taxLabel} (${doc.taxRate.toStringAsFixed(0)}%): ${state.formatMoney(doc.taxAmount)}\nTotal: $total\nDue: ${doc.dueDate}$payLine';
}

String escapeHtml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Builds a print-ready branded HTML invoice/quote for Android PrintManager PDF export.
String buildInvoiceHtml(BusinessDoc doc, SnapQuoteState state) {
  final rows = doc.items
      .map((i) => '''
      <tr>
        <td style="padding:10px 8px;border-bottom:1px solid #e5e7eb;">${escapeHtml(i.name)}</td>
        <td style="padding:10px 8px;border-bottom:1px solid #e5e7eb;text-align:right;">${i.qty % 1 == 0 ? i.qty.toInt() : i.qty}</td>
        <td style="padding:10px 8px;border-bottom:1px solid #e5e7eb;text-align:right;">${state.formatMoney(i.unitPrice)}</td>
        <td style="padding:10px 8px;border-bottom:1px solid #e5e7eb;text-align:right;font-weight:600;">${state.formatMoney(i.total)}</td>
      </tr>''')
      .join();

  final docLabel = doc.type == DocType.quote ? 'QUOTE' : 'INVOICE';
  final p = state.profile;
  return '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><style>
  body { font-family: -apple-system, Roboto, sans-serif; color: #111827; padding: 32px; max-width: 720px; margin: auto; }
  .header { display: flex; justify-content: space-between; border-bottom: 2px solid #0f766e; padding-bottom: 16px; margin-bottom: 24px; }
  .brand { font-size: 22px; font-weight: 700; color: #0f766e; }
  .muted { color: #6b7280; font-size: 13px; }
  table { width: 100%; border-collapse: collapse; margin: 24px 0; font-size: 14px; }
  th { text-align: left; padding: 10px 8px; background: #f3f4f6; font-size: 12px; text-transform: uppercase; color: #374151; }
  .totals { margin-left: auto; width: 260px; font-size: 14px; }
  .totals div { display: flex; justify-content: space-between; padding: 5px 0; }
  .grand { font-size: 18px; font-weight: 700; border-top: 2px solid #111827; padding-top: 8px !important; margin-top: 6px; }
  .paybox { margin-top: 28px; padding: 14px; background: #f0fdfa; border: 1px solid #99f6e4; border-radius: 8px; font-size: 13px; }
</style></head>
<body>
  <div class="header">
    <div>
      <div class="brand">${escapeHtml(p.businessName)}</div>
      <div class="muted">${escapeHtml(p.ownerName)} • ${escapeHtml(p.phone)}</div>
      <div class="muted">${escapeHtml(p.email)}</div>
    </div>
    <div style="text-align:right;">
      <div style="font-size:20px;font-weight:700;">$docLabel</div>
      <div class="muted">${escapeHtml(doc.id)}</div>
      <div class="muted">Issued: ${escapeHtml(doc.createdDate)}</div>
      <div class="muted">Due: ${escapeHtml(doc.dueDate)}</div>
    </div>
  </div>
  <div style="margin-bottom:20px;">
    <div class="muted" style="text-transform:uppercase;font-size:11px;font-weight:600;">Bill To</div>
    <div style="font-size:16px;font-weight:600;margin-top:4px;">${escapeHtml(doc.clientName)}</div>
    <div class="muted">${escapeHtml(doc.clientPhone)} ${escapeHtml(doc.clientEmail)}</div>
  </div>
  <table>
    <thead><tr><th>Description</th><th style="text-align:right;">Qty</th><th style="text-align:right;">Rate</th><th style="text-align:right;">Amount</th></tr></thead>
    <tbody>$rows</tbody>
  </table>
  <div class="totals">
    <div><span>Subtotal</span><span>${state.formatMoney(doc.subtotal)}</span></div>
    ${doc.discount > 0 ? '<div><span>Discount</span><span>-${state.formatMoney(doc.discount)}</span></div>' : ''}
    <div><span>${escapeHtml(p.taxLabel)} (${doc.taxRate.toStringAsFixed(0)}%)</span><span>${state.formatMoney(doc.taxAmount)}</span></div>
    <div class="grand"><span>Total</span><span>${state.formatMoney(doc.grandTotal)}</span></div>
  </div>
  ${p.paymentLink.isNotEmpty ? '<div class="paybox"><strong>Online Payment / UPI:</strong> ${escapeHtml(p.paymentLink)}</div>' : ''}
  <p class="muted" style="margin-top:24px;">${escapeHtml(doc.notes.isNotEmpty ? doc.notes : p.footerTerms)}</p>
</body>
</html>
''';
}
