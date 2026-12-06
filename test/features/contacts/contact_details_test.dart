import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/features/contacts/contact_details_section.dart';
import 'package:local_jobs_mobile/features/contacts/listing_contact_actions.dart';
import 'package:local_jobs_mobile/features/localjobs/data/localjobs_repository.dart';
import 'package:local_jobs_mobile/core/network/api_exceptions.dart';
import '../../helpers/fake_localjobs_repository.dart';

void main() {
  testWidgets('contact details require name, valid mobile and a method', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final mobile = TextEditingController();
    var allowCall = false;
    var allowWhatsApp = false;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Form(
              key: formKey,
              child: ListView(
                children: [
                  ContactDetailsSection(
                    nameController: name,
                    mobileController: mobile,
                    allowPhoneCall: allowCall,
                    allowWhatsApp: allowWhatsApp,
                    onPhoneCallChanged: (value) =>
                        setState(() => allowCall = value),
                    onWhatsAppChanged: (value) =>
                        setState(() => allowWhatsApp = value),
                  ),
                  ElevatedButton(
                    onPressed: () => formKey.currentState!.validate(),
                    child: const Text('Validate'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Validate'));
    await tester.pump();
    expect(find.text('Enter a contact person name'), findsOneWidget);
    expect(find.text('Enter a contact mobile number'), findsOneWidget);
    expect(find.text('Choose at least one contact method'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Asha');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(
      find.textContaining('valid Indian 10-digit mobile number'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).at(1), '+919876543210');
    await tester.tap(find.text('Allow WhatsApp'));
    await tester.pump();
    expect(formKey.currentState!.validate(), isTrue);
    expect(tester.takeException(), isNull);
    name.dispose();
    mobile.dispose();
  });

  testWidgets('job Call uses contact-action number, not public DTO number', (
    tester,
  ) async {
    final repository = FakeLocalJobsRepository()
      ..contactActionPhone = '+919876543210';
    final opened = <Uri>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localJobsRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: Scaffold(
            body: ListingContactActions(
              listingId: 'job-42',
              listingType: ContactListingType.job,
              contactPersonName: 'Asha',
              allowPhoneCall: true,
              allowWhatsApp: false,
              launch: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Asha'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('WhatsApp'), findsNothing);
    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    expect(repository.lastContactJobId, 'job-42');
    expect(repository.lastContactMethod, 'Call');
    expect(opened.single.scheme, 'tel');
    expect(opened.single.path, '+919876543210');
    expect(find.text('+919876543210'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ad WhatsApp uses ad contact-action number', (tester) async {
    final repository = FakeLocalJobsRepository()
      ..contactActionPhone = '9876543210';
    final opened = <Uri>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localJobsRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: Scaffold(
            body: ListingContactActions(
              listingId: 'ad-17',
              listingType: ContactListingType.ad,
              contactPersonName: 'Asha',
              allowPhoneCall: false,
              allowWhatsApp: true,
              launch: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(repository.lastContactAdId, 'ad-17');
    expect(repository.lastContactMethod, 'WhatsApp');
    expect(opened.single.host, 'wa.me');
    expect(opened.single.path, '/919876543210');
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable contact action shows a safe message', (
    tester,
  ) async {
    final repository = FakeLocalJobsRepository()
      ..contactActionError = ApiException('Raw server detail', 404);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localJobsRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: Scaffold(
            body: ListingContactActions(
              listingId: 'ad-17',
              listingType: ContactListingType.ad,
              contactPersonName: 'Asha',
              allowPhoneCall: true,
              allowWhatsApp: false,
              launch: (uri) async => true,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    expect(
      find.text('This listing or its contact details are no longer available.'),
      findsOneWidget,
    );
    expect(find.text('Raw server detail'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
