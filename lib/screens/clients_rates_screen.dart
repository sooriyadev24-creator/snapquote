import 'package:material_ui/material_ui.dart';
import '../models.dart';

class ClientsRatesScreen extends StatefulWidget {
  final SnapQuoteState state;
  final VoidCallback onChanged;

  const ClientsRatesScreen({
    super.key,
    required this.state,
    required this.onChanged,
  });

  @override
  State<ClientsRatesScreen> createState() => _ClientsRatesScreenState();
}

class _ClientsRatesScreenState extends State<ClientsRatesScreen> {
  int _segment = 0; // 0 = Clients, 1 = Rate Card

  void _showAddRateDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'job');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Rate Card Service'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Service Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Unit Price (${widget.state.profile.currency.symbol})',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: unitCtrl,
              decoration: const InputDecoration(labelText: 'Unit (job, hr, unit)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            onPressed: () {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
              if (name.isNotEmpty && price > 0) {
                widget.state.rateCard.add(
                  RateItem(
                    id: 'r-${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    unitPrice: price,
                    unit: unitCtrl.text.trim().isEmpty ? 'job' : unitCtrl.text.trim(),
                  ),
                );
                widget.onChanged();
                setState(() {});
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final cs = Theme.of(context).colorScheme;

    // Aggregate client history from documents
    final clientMap = <String, ({String phone, int count, double total, double unpaid})>{};
    for (final d in s.docs) {
      final prev = clientMap[d.clientName];
      final due = d.status == DocStatus.paid ? 0.0 : d.grandTotal;
      clientMap[d.clientName] = (
        phone: d.clientPhone.isNotEmpty ? d.clientPhone : (prev?.phone ?? ''),
        count: (prev?.count ?? 0) + 1,
        total: (prev?.total ?? 0) + d.grandTotal,
        unpaid: (prev?.unpaid ?? 0) + due,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Text(
          'Client Book & Rate Card',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Your retention moat — save repeat clients and 1-tap standard job pricing.',
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 0, label: Text('Clients (${clientMap.length})')),
            ButtonSegment(value: 1, label: Text('Rate Card (${s.rateCard.length})')),
          ],
          selected: {_segment},
          onSelectionChanged: (sel) => setState(() => _segment = sel.first),
        ),
        const SizedBox(height: 14),
        if (_segment == 0) ...[
          for (final entry in clientMap.entries)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: cs.primaryContainer,
                  foregroundColor: cs.onPrimaryContainer,
                  child: Text(
                    entry.key.isNotEmpty ? entry.key[0].toUpperCase() : '?',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  '${entry.value.count} doc(s)${entry.value.phone.isNotEmpty ? " • ${entry.value.phone}" : ""}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      s.formatMoney(entry.value.total),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    if (entry.value.unpaid > 0)
                      Text(
                        'Due ${s.formatMoney(entry.value.unpaid)}',
                        style: TextStyle(fontSize: 11, color: cs.error),
                      ),
                  ],
                ),
              ),
            ),
        ] else ...[
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
            onPressed: _showAddRateDialog,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Standard Service'),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < s.rateCard.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  s.rateCard[i].name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('Per ${s.rateCard[i].unit}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.formatMoney(s.rateCard[i].unitPrice),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      onPressed: () {
                        s.rateCard.removeAt(i);
                        widget.onChanged();
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
