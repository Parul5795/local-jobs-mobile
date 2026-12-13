import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/features/auth/widgets/google_account_type_dialog.dart';

void main() {
  testWidgets('account type chooser has welcoming copy and returns JobSeeker', (
    tester,
  ) async {
    String? selectedType;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                selectedType = await showGoogleAccountTypeDialog(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to LocalJobs!'), findsOneWidget);
    expect(find.text('How would you like to use LocalJobs?'), findsOneWidget);
    expect(find.text("I'm looking for work"), findsOneWidget);
    expect(
      find.text('Find jobs and connect with people nearby.'),
      findsOneWidget,
    );
    expect(find.text("I'm hiring"), findsOneWidget);
    expect(
      find.text('Find local workers for your requirements.'),
      findsOneWidget,
    );
    expect(find.text("Choose how you'd like to get started."), findsOneWidget);

    await tester.tap(find.text("I'm looking for work"));
    await tester.pumpAndSettle();
    expect(selectedType, 'JobSeeker');
  });

  testWidgets('account type chooser returns Employer when hiring is selected', (
    tester,
  ) async {
    String? selectedType;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                selectedType = await showGoogleAccountTypeDialog(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("I'm hiring"));
    await tester.pumpAndSettle();

    expect(selectedType, 'Employer');
  });
}
