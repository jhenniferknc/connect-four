import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/main.dart';

void main() {
  testWidgets('app inicia', (tester) async {
    await tester.pumpWidget(const Lig4App());
    expect(find.text('Lig 4'), findsOneWidget);
  });
}
