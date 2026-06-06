import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:code_dna/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CodeDnaApp()));
    await tester.pump();
    expect(find.byType(CodeDnaApp), findsOneWidget);
  });
}
