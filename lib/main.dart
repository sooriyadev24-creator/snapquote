import 'package:material_ui/material_ui.dart';
import 'models.dart';
import 'native_bridge.dart';
import 'screens/clients_rates_screen.dart';
import 'screens/document_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/paywall_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/voice_builder_screen.dart';
import 'theme.dart';

void main() {
  runApp(const SnapQuoteApp());
}

class SnapQuoteApp extends StatelessWidget {
  const SnapQuoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapQuote',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const SnapQuoteShell(),
    );
  }
}

class SnapQuoteShell extends StatefulWidget {
  const SnapQuoteShell({super.key});

  @override
  State<SnapQuoteShell> createState() => _SnapQuoteShellState();
}

class _SnapQuoteShellState extends State<SnapQuoteShell> {
  SnapQuoteState _state = SnapQuoteState.seeded();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _loadPersisted();
  }

  Future<void> _loadPersisted() async {
    final raw = await NativeBridge.loadState();
    if (raw == null || raw.isEmpty || !mounted) return;
    try {
      setState(() => _state = SnapQuoteState.fromJsonString(raw));
    } catch (_) {
      // Keep seeded demo data if JSON is corrupt.
    }
  }

  void _persist() {
    setState(() {});
    NativeBridge.saveState(_state.toJsonString());
  }

  void _cycleCurrency() {
    final list = CurrencyOption.all;
    final idx = list.indexWhere((c) => c.code == _state.profile.currencyCode);
    final next = list[(idx + 1) % list.length];
    _state.profile.currencyCode = next.code;
    _state.profile.taxLabel = next.defaultTaxLabel;
    _state.profile.defaultTaxRate = next.defaultTaxRate;
    _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Switched to ${next.code} (${next.defaultTaxLabel} ${next.defaultTaxRate.toStringAsFixed(0)}%)',
        ),
      ),
    );
  }

  void _openDoc(BusinessDoc doc) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentDetailScreen(
          doc: doc,
          state: _state,
          onChanged: _persist,
        ),
      ),
    );
  }

  void _handleCreateDoc(BusinessDoc doc) {
    _state.docs.insert(0, doc);
    _persist();
    setState(() => _tab = 0);
    _openDoc(doc);
  }

  void _resetDemo() {
    _state = SnapQuoteState.seeded();
    _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo workspace restored!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        state: _state,
        onOpenVoiceBuilder: () => setState(() => _tab = 1),
        onOpenPaywall: () => setState(() => _tab = 3),
        onOpenDoc: _openDoc,
        onCycleCurrency: _cycleCurrency,
      ),
      VoiceBuilderScreen(
        state: _state,
        onCreateDoc: _handleCreateDoc,
        onLimitReached: () {
          setState(() => _tab = 3);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Free limit reached (3/3 docs) — Upgrade to Pro.'),
            ),
          );
        },
      ),
      ClientsRatesScreen(state: _state, onChanged: _persist),
      PaywallScreen(state: _state, onChanged: _persist),
      SettingsScreen(
        state: _state,
        onChanged: _persist,
        onResetDemo: _resetDemo,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (idx) => setState(() => _tab = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_none_rounded),
            selectedIcon: Icon(Icons.mic_rounded),
            label: 'Voice',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Book',
          ),
          NavigationDestination(
            icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium_rounded),
            label: 'Pro',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
