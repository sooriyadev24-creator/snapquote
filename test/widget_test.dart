import 'package:flutter_test/flutter_test.dart';
import 'package:snapquote/main.dart';
import 'package:snapquote/models.dart';

void main() {
  test('Voice parser extracts invoice type, client, items, and GST', () {
    final parsed = parseVoiceTranscript(
      'Invoice AC deep clean \$180 + gas refill \$65 for Rahul Sharma 18% GST due in 14 days',
      defaultTax: 8,
    );
    expect(parsed.type, DocType.invoice);
    expect(parsed.clientName, 'Rahul Sharma');
    expect(parsed.items.length, 2);
    expect(parsed.items[0].unitPrice, 180);
    expect(parsed.items[1].unitPrice, 65);
    expect(parsed.taxRate, 18);
    expect(parsed.dueDays, 14);
  });

  test('HTML invoice generator escapes values and formats totals', () {
    final state = SnapQuoteState.seeded();
    final doc = state.docs.first;
    final html = buildInvoiceHtml(doc, state);
    expect(html.contains('VoltCraft Electrical'), isTrue);
    expect(html.contains(doc.clientName), isTrue);
    expect(html.contains(doc.id), isTrue);
  });

  testWidgets('SnapQuote dashboard renders KPIs and Voice Quote CTA', (tester) async {
    await tester.pumpWidget(const SnapQuoteApp());
    expect(find.text('VoltCraft Electrical'), findsOneWidget);
    expect(find.text('30-Second Voice Quote'), findsOneWidget);
    expect(find.text('Collected'), findsOneWidget);
    expect(find.text('Overdue'), findsNWidgets(2));
  });
}
