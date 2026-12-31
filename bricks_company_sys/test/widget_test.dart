import 'package:bricks_company_sys/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders login screen', (tester) async {
    await tester.pumpWidget(const BrickKilnApp());

    expect(find.text('Brick Kiln Management System'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Open Dashboard'), findsOneWidget);
  });
}
