import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rhythm_sheet/main.dart';

void main() {
  testWidgets('App renders clean without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RhythmSheetApp(),
      ),
    );
    expect(find.byType(RhythmSheetApp), findsOneWidget);
  });
}
