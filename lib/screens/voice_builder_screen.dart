import 'package:material_ui/material_ui.dart';
import '../models.dart';
import '../native_bridge.dart';

class VoiceBuilderScreen extends StatefulWidget {
  final SnapQuoteState state;
  final ValueChanged<BusinessDoc> onCreateDoc;
  final VoidCallback onLimitReached;

  const VoiceBuilderScreen({
    super.key,
    required this.state,
    required this.onCreateDoc,
    required this.onLimitReached,
  });

  @override
  State<VoiceBuilderScreen> createState() => _VoiceBuilderScreenState();
}

class _VoiceBuilderScreenState extends State<VoiceBuilderScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final TextEditingController _clientCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  DocType _type = DocType.quote;
  double _taxRate = 8;
  int _dueDays = 7;
  bool _listening = false;
  List<LineItem> _items = [];

  @override
  void initState() {
    super.initState();
    _taxRate = widget.state.profile.defaultTaxRate;
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _clientCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _applyParse(String raw) {
    final parsed = parseVoiceTranscript(
      raw,
      defaultTax: widget.state.profile.defaultTaxRate,
    );
    setState(() {
      _type = parsed.type;
      _clientCtrl.text = parsed.clientName;
      _items = parsed.items;
      _taxRate = parsed.taxRate;
      _dueDays = parsed.dueDays;
    });
  }

  Future<void> _recordVoice() async {
    setState(() => _listening = true);
    final transcript = await NativeBridge.startVoiceDictation();
    if (!mounted) return;
    setState(() => _listening = false);

    if (transcript != null && transcript.trim().isNotEmpty) {
      _inputCtrl.text = transcript;
      _applyParse(transcript);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voice parsed into quote line items!')),
      );
    } else if (transcript == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Speech recognizer unavailable on this device — tap an example or type below.',
          ),
        ),
      );
    }
  }

  void _addRateItem(RateItem rate) {
    setState(() {
      _items.add(LineItem(name: rate.name, qty: 1, unitPrice: rate.unitPrice));
    });
  }

  void _addBlankItem() {
    setState(() {
      _items.add(LineItem(name: 'Custom service', qty: 1, unitPrice: 100));
    });
  }

  void _saveDocument() {
    if (!widget.state.canCreateFreeDoc) {
      widget.onLimitReached();
      return;
    }
    if (_items.isEmpty && _inputCtrl.text.trim().isNotEmpty) {
      _applyParse(_inputCtrl.text);
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speak, type, or tap a rate card item first.')),
      );
      return;
    }
    final id = widget.state.generateDocId(_type);
    final doc = BusinessDoc(
      id: id,
      type: _type,
      status: _type == DocType.quote ? DocStatus.sent : DocStatus.pending,
      clientName: _clientCtrl.text.trim().isEmpty
          ? 'Walk-in Client'
          : _clientCtrl.text.trim(),
      clientPhone: _phoneCtrl.text.trim(),
      createdDate: todayLabel(),
      dueDate: plusDaysLabel(_dueDays),
      taxRate: _taxRate,
      items: _items
          .map((e) => LineItem(name: e.name, qty: e.qty, unitPrice: e.unitPrice))
          .toList(),
      notes: widget.state.profile.footerTerms,
    );
    widget.onCreateDoc(doc);
    setState(() {
      _inputCtrl.clear();
      _clientCtrl.clear();
      _phoneCtrl.clear();
      _items = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final cs = Theme.of(context).colorScheme;
    final sym = s.profile.currency.symbol;
    final subtotal = _items.fold<double>(0, (sum, i) => sum + i.total);
    final tax = subtotal * (_taxRate / 100);
    final total = subtotal + tax;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Text(
          '30-Second Voice Builder',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Dictate or type naturally. Creates a ready-to-share branded PDF quote or invoice.',
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 16),

        // Native Mic Card
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _listening ? null : _recordVoice,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: _listening ? cs.error : cs.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: cs.primary.withValues(alpha: 0.3),
                          blurRadius: _listening ? 22 : 12,
                          spreadRadius: _listening ? 6 : 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      _listening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                      color: cs.onPrimary,
                      size: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _listening
                      ? 'Listening via Android SpeechRecognizer...'
                      : 'Tap mic to dictate job details',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _inputCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'e.g. Quote AC deep clean ${sym}180 + gas refill ${sym}65 for Rahul Sharma 18% GST',
            suffixIcon: IconButton(
              icon: const Icon(Icons.auto_awesome_rounded),
              tooltip: 'Parse text',
              onPressed: () => _applyParse(_inputCtrl.text),
            ),
          ),
          onChanged: (v) {
            if (v.length > 8 && RegExp(r'\d').hasMatch(v)) {
              _applyParse(v);
            }
          },
        ),
        const SizedBox(height: 10),

        // Sample Quick-Fills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: Text('AC Clean ${sym}180 + Gas ${sym}65'),
              onPressed: () {
                final txt =
                    'Quote AC deep clean ${sym}180 + gas refill ${sym}65 for Rahul Sharma';
                _inputCtrl.text = txt;
                _applyParse(txt);
              },
            ),
            ActionChip(
              label: Text('Panel Check ${sym}140 + Dimmer ${sym}110'),
              onPressed: () {
                final txt =
                    'Invoice panel check ${sym}140 + smart dimmer ${sym}110 for Sarah Kim';
                _inputCtrl.text = txt;
                _applyParse(txt);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Type & Client Row
        SegmentedButton<DocType>(
          segments: const [
            ButtonSegment(value: DocType.quote, label: Text('Quote'), icon: Icon(Icons.description_outlined)),
            ButtonSegment(value: DocType.invoice, label: Text('Invoice'), icon: Icon(Icons.receipt_long_outlined)),
          ],
          selected: {_type},
          onSelectionChanged: (sel) => setState(() => _type = sel.first),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _clientCtrl,
                decoration: const InputDecoration(labelText: 'Client Name'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'WhatsApp / Phone'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Rate Card Quick-Add
        Text(
          'Quick-add from Rate Card',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final r in s.rateCard)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 16),
                    label: Text('${r.name} • ${s.formatMoney(r.unitPrice)}'),
                    onPressed: () => _addRateItem(r),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Line Items
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Line Items (${_items.length})',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            TextButton.icon(
              onPressed: _addBlankItem,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Item'),
            ),
          ],
        ),
        for (int i = 0; i < _items.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: TextFormField(
                      key: ValueKey('name-$i-${_items[i].name}'),
                      initialValue: _items[i].name,
                      decoration: const InputDecoration(
                        isDense: true,
                        labelText: 'Item',
                      ),
                      onChanged: (v) => _items[i].name = v,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      key: ValueKey('price-$i-${_items[i].unitPrice}'),
                      initialValue: _items[i].unitPrice.toStringAsFixed(0),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: sym,
                      ),
                      onChanged: (v) => setState(
                        () => _items[i].unitPrice = double.tryParse(v) ?? 0,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => setState(() => _items.removeAt(i)),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Subtotal', style: TextStyle(color: cs.onSurfaceVariant)),
                    Text(s.formatMoney(subtotal)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${s.profile.taxLabel} (${_taxRate.toStringAsFixed(0)}%)',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                    Text(s.formatMoney(tax)),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(
                      s.formatMoney(total),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        FilledButton.icon(
          onPressed: _saveDocument,
          icon: const Icon(Icons.check_circle_outline_rounded),
          label: Text(
            'Create Branded ${_type == DocType.quote ? "Quote" : "Invoice"}',
          ),
        ),
      ],
    );
  }
}
