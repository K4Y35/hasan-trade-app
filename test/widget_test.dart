import 'package:flutter_test/flutter_test.dart';
import 'package:hasan_trade/main.dart';

void main() {
  testWidgets('Shows Hasan Trade shop tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const HasanTradeApp());
    await tester.pump();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Shop'), findsWidgets);
    expect(find.text('Cart'), findsWidgets);
    expect(find.text('Account'), findsWidgets);
  });
}
