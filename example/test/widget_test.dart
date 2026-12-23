import 'package:flutter_test/flutter_test.dart';
import 'package:notoq_fonts_example/main.dart';

void main() {
  testWidgets('Notoq Fonts app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const NotoqPreviewApp());

    expect(find.byType(NotoqPreviewApp), findsOneWidget);
    expect(find.text('Notoq Fonts'), findsWidgets);
  });
}