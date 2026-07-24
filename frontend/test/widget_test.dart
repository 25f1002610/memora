import 'package:flutter_test/flutter_test.dart';
import 'package:recall_frontend/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RecallApp()));
    await tester.pumpAndSettle();
    
    // Verify that the placeholder text is present
    expect(find.text('Welcome to Recall'), findsOneWidget);
  });
}
