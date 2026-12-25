import 'package:material_ui/material_ui.dart';
import '../models.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  final SnapQuoteState state;
  final VoidCallback onOpenVoiceBuilder;
  final VoidCallback onOpenPaywall;
  final ValueChanged<BusinessDoc> onOpenDoc;
  final VoidCallback onCycleCurrency;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenVoiceBuilder,
    required this.onOpenPaywall,
    required this.onOpenDoc,
    required this.onCycleCurrency,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final cs = Theme.of(context).colorScheme;

    final collected = s.docs
        .where((d) => d.status == DocStatus.paid)
        .fold<double>(0, (sum, d) => sum + d.grandTotal);
    final pending = s.docs
        .where((d) =>
            d.status == DocStatus.sent ||
            d.status == DocStatus.pending ||
            d.status == DocStatus.approved)
        .fold<double>(0, (sum, d) => sum + d.grandTotal);
    final overdue = s.docs
        .where((d) => d.status == DocStatus.overdue)
        .fold<double>(0, (sum, d) => sum + d.grandTotal);

    final filtered = s.docs.where((d) {
      if (_filter == 'all') return true;
      if (_filter == 'overdue') return d.status == DocStatus.overdue;
      if (_filter == 'quote') return d.type == DocType.quote;
      if (_filter == 'invoice') return d.type == DocType.invoice;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'SQ',
                style: TextStyle(
                  color: cs.onPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.profile.businessName,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    s.isPro ? 'Pro Unlimited Active' : 'Solo Trades • Offline Ready',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            ActionChip(
              onPressed: widget.onCycleCurrency,
              label: Text(
                '${s.profile.currency.code} ${s.profile.currency.symbol}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Free Quota / Upgrade Banner
        if (!s.isPro)
          InkWell(
            onTap: widget.onOpenPaywall,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.brandAmber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.brandAmber.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: AppTheme.brandAmber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Free Plan: ${s.freeDocsUsed}/${SnapQuoteState.freeMonthlyLimit} documents used',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '1 won job pays for a full year of SnapQuote Pro.',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: widget.onOpenPaywall,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Upgrade'),
                  ),
                ],
              ),
            ),
          ),
        if (!s.isPro) const SizedBox(height: 16),

        // KPI Row
        Row(
          children: [
            _KpiCard(
              label: 'Collected',
              value: s.formatMoney(collected),
              valueColor: AppTheme.statusPaid,
            ),
            const SizedBox(width: 8),
            _KpiCard(
              label: 'Pending',
              value: s.formatMoney(pending),
            ),
            const SizedBox(width: 8),
            _KpiCard(
              label: 'Overdue',
              value: s.formatMoney(overdue),
              valueColor: overdue > 0 ? AppTheme.statusOverdue : null,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Hero Action
        FilledButton.icon(
          onPressed: widget.onOpenVoiceBuilder,
          icon: const Icon(Icons.mic_rounded),
          label: const Text('30-Second Voice Quote'),
        ),
        const SizedBox(height: 18),

        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final entry in const [
                ('all', 'All'),
                ('quote', 'Quotes'),
                ('invoice', 'Invoices'),
                ('overdue', 'Overdue'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.$2),
                    selected: _filter == entry.$1,
                    onSelected: (_) => setState(() => _filter = entry.$1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Document List
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: 36, color: cs.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text(
                    'No matching documents',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          )
        else
          for (final doc in filtered) ...[
            _DocCard(
              doc: doc,
              formattedTotal: s.formatMoney(doc.grandTotal),
              onTap: () => widget.onOpenDoc(doc),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _KpiCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  final BusinessDoc doc;
  final String formattedTotal;
  final VoidCallback onTap;

  const _DocCard({
    required this.doc,
    required this.formattedTotal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final badge = _statusStyle(doc.status, cs);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      doc.clientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    formattedTotal,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${doc.id} • ${doc.createdDate} • ${doc.items.length} item(s)',
                      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: badge.$1.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badge.$2,
                      style: TextStyle(
                        color: badge.$1,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Color, String) _statusStyle(DocStatus s, ColorScheme cs) {
    switch (s) {
      case DocStatus.paid:
        return (AppTheme.statusPaid, 'PAID');
      case DocStatus.overdue:
        return (AppTheme.statusOverdue, 'OVERDUE');
      case DocStatus.pending:
        return (AppTheme.brandAmber, 'PENDING');
      case DocStatus.approved:
        return (AppTheme.statusPaid, 'APPROVED');
      case DocStatus.draft:
        return (cs.onSurfaceVariant, 'DRAFT');
      case DocStatus.sent:
        return (cs.primary, 'SENT');
    }
  }
}
