import 'package:material_ui/material_ui.dart';
import '../models.dart';
import '../native_bridge.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  final SnapQuoteState state;
  final VoidCallback onChanged;
  final VoidCallback onResetDemo;

  const SettingsScreen({
    super.key,
    required this.state,
    required this.onChanged,
    required this.onResetDemo,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _bizCtrl;
  late TextEditingController _ownerCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _payCtrl;
  late TextEditingController _taxCtrl;

  // Built-in $1K/week founder calculator state
  double _weeklyPrice = 6.99;
  double _subscribers = 170;
  double _storeFee = 15;

  @override
  void initState() {
    super.initState();
    final p = widget.state.profile;
    _bizCtrl = TextEditingController(text: p.businessName);
    _ownerCtrl = TextEditingController(text: p.ownerName);
    _phoneCtrl = TextEditingController(text: p.phone);
    _payCtrl = TextEditingController(text: p.paymentLink);
    _taxCtrl = TextEditingController(text: p.defaultTaxRate.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _bizCtrl.dispose();
    _ownerCtrl.dispose();
    _phoneCtrl.dispose();
    _payCtrl.dispose();
    _taxCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final p = widget.state.profile;
    p.businessName = _bizCtrl.text.trim().isEmpty ? p.businessName : _bizCtrl.text.trim();
    p.ownerName = _ownerCtrl.text.trim();
    p.phone = _phoneCtrl.text.trim();
    p.paymentLink = _payCtrl.text.trim();
    p.defaultTaxRate = double.tryParse(_taxCtrl.text.trim()) ?? p.defaultTaxRate;
    widget.onChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Business profile saved offline!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final cs = Theme.of(context).colorScheme;
    final netWeekly = _subscribers * _weeklyPrice * (1 - _storeFee / 100);
    final neededFor1K = (1000 / (_weeklyPrice * (1 - _storeFee / 100))).ceil();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Text(
          'Business & Growth Lab',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),

        // Business Profile Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Business Profile', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 12),
                TextField(controller: _bizCtrl, decoration: const InputDecoration(labelText: 'Business Name')),
                const SizedBox(height: 10),
                TextField(controller: _ownerCtrl, decoration: const InputDecoration(labelText: 'Owner / Contractor Name')),
                const SizedBox(height: 10),
                TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone / WhatsApp')),
                const SizedBox(height: 10),
                TextField(controller: _payCtrl, decoration: const InputDecoration(labelText: 'Payment Link or UPI ID')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: s.profile.currencyCode,
                        decoration: const InputDecoration(labelText: 'Currency'),
                        items: CurrencyOption.all
                            .map((c) => DropdownMenuItem(value: c.code, child: Text('${c.code} (${c.symbol})')))
                            .toList(),
                        onChanged: (code) {
                          if (code == null) return;
                          final opt = CurrencyOption.byCode(code);
                          setState(() {
                            s.profile.currencyCode = opt.code;
                            s.profile.taxLabel = opt.defaultTaxLabel;
                            s.profile.defaultTaxRate = opt.defaultTaxRate;
                            _taxCtrl.text = opt.defaultTaxRate.toStringAsFixed(0);
                          });
                          widget.onChanged();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _taxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: '${s.profile.taxLabel} %'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(onPressed: _saveProfile, child: const Text('Save Business Profile')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Built-in $1,000/Week Founder Revenue Simulator
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('\$1,000/Week Revenue Simulator', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  'Live subscription unit economics (after Google Play small-biz fee)',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Net Weekly Revenue', style: TextStyle(color: cs.onSurfaceVariant)),
                    Text(
                      '\$${netWeekly.round()}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: netWeekly >= 1000 ? AppTheme.statusPaid : cs.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'You need ~$neededFor1K paying subscribers at \$${_weeklyPrice.toStringAsFixed(2)}/wk (${_storeFee.round()}% fee).',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Text('Weekly Price: \$${_weeklyPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                Slider(
                  min: 2.99,
                  max: 14.99,
                  divisions: 24,
                  value: _weeklyPrice,
                  onChanged: (v) => setState(() => _weeklyPrice = v),
                ),
                Text('Active Subscribers: ${_subscribers.round()}', style: const TextStyle(fontSize: 12)),
                Slider(
                  min: 10,
                  max: 500,
                  divisions: 49,
                  value: _subscribers,
                  onChanged: (v) => setState(() => _subscribers = v),
                ),
                Text('Platform Fee: ${_storeFee.round()}%', style: const TextStyle(fontSize: 12)),
                Slider(
                  min: 3,
                  max: 30,
                  divisions: 27,
                  value: _storeFee,
                  onChanged: (v) => setState(() => _storeFee = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Data Controls
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                onPressed: () => NativeBridge.shareText(
                  s.toJsonString(),
                  subject: 'SnapQuote Backup JSON',
                ),
                icon: const Icon(Icons.download_outlined),
                label: const Text('Export JSON'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                onPressed: widget.onResetDemo,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset Demo'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
