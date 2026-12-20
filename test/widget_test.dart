import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatmilku/database/app_database.dart';
import 'package:khatmilku/main.dart';

void main() {
  testWidgets('renders app shell', (WidgetTester tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(MyApp(db: db));
    await tester.pumpAndSettle();
    expect(find.text('Khatmilku'), findsOneWidget);
    await db.close();
  });
}
