import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icf_app/main.dart';

void main() {
  testWidgets('IcfApp renders bootstrap screen', (WidgetTester tester) async {
    await tester.pumpWidget(const IcfApp());

    expect(find.text('ICF 대회준비'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
