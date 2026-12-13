import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_11/main.dart';

void main() {
  testWidgets('EduManage displays the administrator login', (
    tester,
  ) async {
    await tester.pumpWidget(const EduManageApp());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Sign in to your EduManage administrator account.'),
      findsOneWidget,
    );
    expect(find.text('Work email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
