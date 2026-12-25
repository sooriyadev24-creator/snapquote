import 'package:material_ui/material_ui.dart';
import '../models.dart';
import '../native_bridge.dart';
import '../theme.dart';

/// Paywall structured directly from 2026 RevenueCat SOSA & Adapty SOIS data:
/// - Hard-capped quota (3 free docs/mo) converts ~5.1x higher than freemium.
/// - Anchors Annual ($79.99/yr w/ 7-day trial) against Weekly ($6.99/wk,
///   73.6% of Utilities revenue) and Monthly ($19.99/mo).
/// - Hybrid consumable credit pack for AI voice/quote polish.
///
/// Production Billing Hook (Google Play + RevenueCat):
///   1. Add `purchases_flutter` to pubspec.yaml.
///   2. Configure RevenueCat with your Play Store API key.
///   3. Enable Play Billing Grace Period (14 days) + Account Hold (30 days)
///      in Play Console to recover the 31% Android involuntary billing failures.
///   4. Replace `_activateSandbox()` with `Purchases.purchasePackage(pkg)`.
class PaywallScreen extends StatefulWidget {
  final SnapQuoteState state;
  final VoidCallback onChanged;

  const PaywallScreen({
    super.key,
    required this.state,
    required this.onChanged,
  });

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String _selectedPlan = 'annual';
  final TextEditingController _licenseCtrl = TextEditingController();

  @override
  void dispose() {
    _licenseCtrl.dispose();
    super.dispose();
  }

  /// Offline license-key check for ₹0 direct-launch sales (UPI/Razorpay/Gumroad).
  /// Format: SQPRO-YYYY-XXXX where XXXX == (YYYY * 7 + 1319) % 10000 (example: SQPRO-2026-5501).
  /// NOTE: For production scale, validate keys against your own backend so keys cannot be shared.
  bool _isValidLicenseKey(String raw) {
    final normalized = raw.trim().toUpperCase();
    final match = RegExp(r'^SQPRO-(\d{4})-(\d{4})$').firstMatch(normalized);
    if (match == null) return false;
    final year = int.tryParse(match.group(1)!) ?? 0;
    final code = int.tryParse(match.group(2)!) ?? -1;
    return year >= 2026 && code == ((year * 7 + 1319) % 10000);
  }

  void _redeemLicenseKey() {
    if (_isValidLicenseKey(_licenseCtrl.text)) {
      widget.state.isPro = true;
      widget.state.activePlanId = 'license';
      widget.onChanged();
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('License key accepted! SnapQuote Pro unlocked.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid key. Check your receipt (e.g. SQPRO-2026-XXXX).')),
      );
    }
  }

  void _activateSandbox() {
    widget.state.isPro = true;
    widget.state.activePlanId = _selectedPlan;
    widget.onChanged();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sandbox Pro unlocked ($_selectedPlan plan)!'),
      ),
    );
  }

  void _addVoiceCreditsSandbox() {
    widget.state.voiceCredits += 50;
    widget.onChanged();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('+50 AI Voice Credits added (Sandbox)!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              s.isPro ? 'PRO ACTIVE (SANDBOX)' : 'SNAPQUOTE PRO',
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '1 Won Job Pays for\nthe Entire Year',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
        ),
        const SizedBox(height: 8),
        Text(
          'Stop losing Sunday evenings writing invoices. Send branded quotes before leaving the driveway.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 18),

        // Value List
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: const [
                _BenefitRow('Unlimited voice quotes & branded PDF invoices'),
                _BenefitRow('1-tap Quote → Invoice conversion'),
                _BenefitRow('WhatsApp Day 3 / 7 / 14 overdue payment chasers'),
                _BenefitRow('Multi-currency (USD, INR, GBP, EUR, AUD) + GST/VAT'),
                _BenefitRow('Offline Client Book & reusable Rate Card'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Plan Cards
        _PlanCard(
          selected: _selectedPlan == 'annual',
          title: 'Annual Plan • 7-Day Free Trial',
          subtitle: '\$79.99 / year  (\$1.54 / week)',
          badge: 'SAVE 78%',
          badgeColor: AppTheme.statusPaid,
          onTap: () => setState(() => _selectedPlan = 'annual'),
        ),
        const SizedBox(height: 10),
        _PlanCard(
          selected: _selectedPlan == 'weekly',
          title: 'Weekly Plan • 3-Day Free Trial',
          subtitle: '\$6.99 / week  •  Flexible for busy weeks',
          badge: 'POPULAR',
          badgeColor: cs.primary,
          onTap: () => setState(() => _selectedPlan = 'weekly'),
        ),
        const SizedBox(height: 10),
        _PlanCard(
          selected: _selectedPlan == 'monthly',
          title: 'Monthly Plan',
          subtitle: '\$19.99 / month  •  Cancel anytime',
          onTap: () => setState(() => _selectedPlan = 'monthly'),
        ),
        const SizedBox(height: 18),

        FilledButton(
          onPressed: _activateSandbox,
          child: Text(
            s.isPro
                ? 'Pro Active (${s.activePlanId.toUpperCase()}) — Tap to Switch'
                : 'Start Free Trial (Sandbox Demo)',
          ),
        ),
        if (s.isPro)
          Center(
            child: TextButton(
              onPressed: () {
                s.isPro = false;
                widget.onChanged();
                setState(() {});
              },
              child: const Text('Reset to Free Plan (3-doc cap test)'),
            ),
          ),

        const SizedBox(height: 16),

        // Hybrid Consumable Add-on
        Card(
          child: ListTile(
            leading: const Icon(Icons.auto_awesome_rounded, color: AppTheme.brandAmber),
            title: const Text(
              '50 AI Voice Credits Pack',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text('Current balance: ${s.voiceCredits} credits • \$4.99 one-time'),
            trailing: OutlinedButton(
              onPressed: _addVoiceCreditsSandbox,
              child: const Text('Add'),
            ),
          ),
        ),
        // Direct License Key Unlock (₹0 Play-free monetization via UPI/Razorpay/Gumroad)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Have a Pro License Key?',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pay ₹199/mo or ₹1,499/yr via Razorpay, email your receipt to sooriyadev24@gmail.com, and enter your key below.',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                  ),
                  onPressed: () => NativeBridge.openUrl('https://razorpay.me/@sooriyapragash'),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Pay via Razorpay (UPI / Card)'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _licenseCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'SQPRO-2026-XXXX',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(84, 44),
                      ),
                      onPressed: _redeemLicenseKey,
                      child: const Text('Unlock'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Zero-fee tip: Sell directly with UPI/Razorpay + license keys first, then fund the \$25 Google Play fee from your own profits.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final String text;
  const _BenefitRow(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, size: 18, color: AppTheme.statusPaid),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final String? badge;
  final Color? badgeColor;
  final VoidCallback onTap;

  const _PlanCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    this.badge,
    this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? cs.primary.withValues(alpha: 0.08) : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? cs.primary : cs.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor ?? cs.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
