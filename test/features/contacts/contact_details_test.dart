import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/features/contacts/contact_details_section.dart';
import 'package:local_jobs_mobile/features/contacts/listing_contact_actions.dart';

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

  testWidgets(
    'call and WhatsApp actions follow listing permissions and hide number',
    (tester) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListingContactActions(
              contactPersonName: 'Asha',
              contactMobileNumber: '+919876543210',
              allowPhoneCall: true,
              allowWhatsApp: false,
              launch: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Asha'), findsOneWidget);
      expect(find.text('Call'), findsOneWidget);
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('+919876543210'), findsNothing);
      await tester.tap(find.text('Call'));
      await tester.pumpAndSettle();
      expect(opened.single.scheme, 'tel');
      expect(opened.single.path, '+919876543210');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListingContactActions(
              contactPersonName: 'Asha',
              contactMobileNumber: '9876543210',
              allowPhoneCall: false,
              allowWhatsApp: true,
              launch: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      );
      expect(find.text('Call'), findsNothing);
      expect(find.text('WhatsApp'), findsOneWidget);
      await tester.tap(find.text('WhatsApp'));
      await tester.pumpAndSettle();
      expect(opened.last.host, 'wa.me');
      expect(opened.last.path, '/919876543210');
      expect(tester.takeException(), isNull);
    },
  );
}
