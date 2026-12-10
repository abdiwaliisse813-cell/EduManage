import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_11/main.dart';
import 'package:flutter_application_11/services/edu_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('administrator can sign in and open the dashboard', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await EduRepository.load();

    await tester.pumpWidget(EduManageApp(repository: repository));
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Admin'), findsOneWidget);
    expect(find.text('Total students'), findsOneWidget);
    expect(find.text('5'), findsWidgets);
  });

  testWidgets('student management navigation opens the seeded student list', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await EduRepository.load();

    await tester.pumpWidget(EduManageApp(repository: repository));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Students').first);
    await tester.pumpAndSettle();

    expect(
      find.text('Manage student profiles, programs and enrollment.'),
      findsOneWidget,
    );
    expect(find.text('Ava Johnson'), findsOneWidget);
    expect(find.text('Add student'), findsOneWidget);
  });

  testWidgets('new student records are saved across repository reloads', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await EduRepository.load();

    await tester.pumpWidget(EduManageApp(repository: repository));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Students').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add student'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Jordan Lee');
    await tester.enterText(fields.at(1), 'jordan.lee@university.edu');
    await tester.enterText(fields.at(2), 'Information Systems');
    await tester.enterText(fields.at(3), '2');
    await tester.enterText(fields.at(4), '+1 555 0199');
    await tester.tap(find.text('Save student'));
    await tester.pumpAndSettle();

    expect(find.text('Jordan Lee'), findsOneWidget);
    final reloadedRepository = await EduRepository.load();
    expect(
      reloadedRepository.students.any(
        (student) => student.name == 'Jordan Lee',
      ),
      isTrue,
    );
  });
}
