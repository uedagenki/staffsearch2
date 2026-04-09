import 'package:flutter_test/flutter_test.dart';
import 'package:staff_search/main.dart';

void main() {
  testWidgets('Staff Search app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StaffSearchApp());
    expect(find.byType(StaffSearchApp), findsOneWidget);
  });
}
