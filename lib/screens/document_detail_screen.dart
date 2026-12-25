import 'package:material_ui/material_ui.dart';
import '../models.dart';
import '../native_bridge.dart';
import '../theme.dart';

class DocumentDetailScreen extends StatelessWidget {
  final BusinessDoc doc;
  final SnapQuoteState state;
  final VoidCallback onChanged;

  const DocumentDetailScreen({
    super.key,
    required this.doc,
    required this.state,
    required this.onChanged,
  });

  Future<void> _exportPdf(BuildContext context) async {
    final html = buildInvoiceHtml(doc, state);
    final ok = await NativeBridge.printHtml(html, '${doc.id}-${doc.clientName}');
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Opening Android Print / Save-as-PDF...'
              : 'PDF print dialog is available on Android devices.',
        ),
      ),
    );
  }

  Future<void> _shareDoc(BuildContext context, {String tone = 'standard'}) async {
    final msg = buildShareMessage(doc, state, chaserTone: tone);
    await NativeBridge.shareText(msg, subject: '${state.profile.businessName} ${doc.id}');
  }

  Future<void> _sendWhatsApp(BuildContext context, {String tone = 'standard'}) async {
    final msg = Uri.encodeComponent(buildShareMessage(doc, state, chaserTone: tone));
    final cleanPhone = doc.clientPhone.replaceAll(RegExp(r'[^\d]'), '');
    final url = cleanPhone.isNotEmpty
        ? 'https://wa.me/$cleanPhone?text=$msg'
        : 'https://wa.me/?text=$msg';
    final ok = await NativeBridge.openUrl(url);
    if (!ok && context.mounted) {
      await _shareDoc(context, tone: tone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = state.profile;

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.id),
        actions: [
          IconButton(
            tooltip: 'Save PDF / Print',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => _exportPdf(context),
          ),
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareDoc(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          // Branded Invoice Sheet Preview
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.businessName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: cs.primary,
                              ),
                            ),
                            Text(p.phone, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                            Text(p.email, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            doc.type == DocType.quote ? 'QUOTE' : 'INVOICE',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          Text(doc.id, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: (doc.status == DocStatus.paid
                                      ? AppTheme.statusPaid
                                      : doc.status == DocStatus.overdue
                                          ? AppTheme.statusOverdue
                                          : cs.primary)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              doc.status.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: doc.status == DocStatus.paid
                                    ? AppTheme.statusPaid
                                    : doc.status == DocStatus.overdue
                                        ? AppTheme.statusOverdue
                                        : cs.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Text('BILL TO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(doc.clientName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  if (doc.clientPhone.isNotEmpty)
                    Text(doc.clientPhone, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 16),

                  for (final item in doc.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('${item.name} ×${item.qty % 1 == 0 ? item.qty.toInt() : item.qty}'),
                          ),
                          Text(
                            state.formatMoney(item.total),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  _sumRow('Subtotal', state.formatMoney(doc.subtotal), cs),
                  _sumRow(
                    '${p.taxLabel} (${doc.taxRate.toStringAsFixed(0)}%)',
                    state.formatMoney(doc.taxAmount),
                    cs,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      Text(
                        state.formatMoney(doc.grandTotal),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  if (p.paymentLink.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Pay Online / UPI: ${p.paymentLink}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Primary State Transitions
          if (doc.type == DocType.quote)
            FilledButton.icon(
              onPressed: () {
                doc.type = DocType.invoice;
                doc.status = DocStatus.pending;
                doc.id = doc.id.replaceFirst('QT-', 'INV-');
                onChanged();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Converted to ${doc.id}!')),
                );
              },
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text('Convert Quote → Invoice'),
            )
          else if (doc.status != DocStatus.paid)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.statusPaid),
              onPressed: () {
                doc.status = DocStatus.paid;
                onChanged();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${doc.id} marked Paid!')),
                );
              },
              icon: const Icon(Icons.check_circle_rounded),
              label: Text('Mark Paid (${state.formatMoney(doc.grandTotal)})'),
            ),

          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _exportPdf(context),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Save PDF'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _sendWhatsApp(context),
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ),

          // Smart Overdue Chaser Sequences
          if (doc.status != DocStatus.paid) ...[
            const SizedBox(height: 22),
            const Text(
              '1-Tap Overdue Payment Chasers',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'Replaces expensive invoice-chasing tools (\$259/mo) with instant WhatsApp nudges.',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 16),
                  label: const Text('Day 3 Friendly Nudge'),
                  onPressed: () => _sendWhatsApp(context, tone: 'day3'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.notifications_active_outlined, size: 16),
                  label: const Text('Day 7 Follow-Up'),
                  onPressed: () => _sendWhatsApp(context, tone: 'day7'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.warning_amber_rounded, size: 16),
                  label: const Text('Day 14 Final Notice'),
                  onPressed: () => _sendWhatsApp(context, tone: 'day14'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _sumRow(String label, String val, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
          Text(val, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
