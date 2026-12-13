import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/app/app.dart';
import 'package:local_jobs_mobile/features/auth/data/auth_repository.dart';
import 'package:local_jobs_mobile/features/localjobs/data/localjobs_repository.dart';
import 'package:local_jobs_mobile/features/localjobs/models/localjobs_models.dart';
import 'package:local_jobs_mobile/features/local_ads/screens/create_local_ad_screen.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_localjobs_repository.dart';

void main() {
  Future<void> startApp(
    WidgetTester tester,
    FakeLocalJobsRepository repository,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          localJobsRepositoryProvider.overrideWithValue(repository),
        ],
        child: const LocalJobsApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester, String email) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
  }

  Future<void> openAds(WidgetTester tester) async {
    await tester.tap(find.text('Ads').last);
    await tester.pumpAndSettle();
  }

  Future<void> openMyAds(WidgetTester tester) async {
    await tester.tap(find.byTooltip('My ads'));
    await tester.pumpAndSettle();
  }

  testWidgets('My Ads lists active and inactive ads with status badges', (
    tester,
  ) async {
    final repository = FakeLocalJobsRepository()
      ..ownAds.addAll([
        _ad(id: 'active-ad', title: 'Active Listing', ownerId: 'test-'),
        _ad(
          id: 'inactive-ad',
          title: 'Inactive Listing',
          ownerId: 'test-',
          isActive: false,
        ),
      ]);
    await startApp(tester, repository);
    await login(tester, 'seeker@example.test');
    await openAds(tester);
    await openMyAds(tester);

    expect(find.text('My Ads'), findsOneWidget);
    expect(find.text('Active Listing'), findsOneWidget);
    expect(find.text('Inactive Listing'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Edit'), findsNWidgets(2));
    expect(find.text('Deactivate'), findsOneWidget);
    expect(find.text('Reactivate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit opens existing form and sends the saved ad fields', (
    tester,
  ) async {
    final repository = FakeLocalJobsRepository()
      ..ownAds.add(_ad(id: 'edit-ad', ownerId: 'test-'));
    await startApp(tester, repository);
    await login(tester, 'seeker@example.test');
    await openAds(tester);
    await openMyAds(tester);
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();

    expect(find.text('Edit advertisement'), findsOneWidget);
    expect(find.text('Contact person name'), findsOneWidget);
    expect(find.text('Asha'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Save changes'),
      find.byType(ListView).last,
      const Offset(0, -500),
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.lastUpdatedAdId, 'edit-ad');
    expect(repository.lastAdUpdateRequest?.title, 'Local plumber');
    expect(repository.lastAdUpdateRequest?.contactPersonName, 'Asha');
    expect(repository.lastAdUpdateRequest?.contactMobileNumber, '9876543210');
    expect(repository.lastAdUpdateRequest?.allowPhoneCall, isTrue);
    expect(repository.lastAdUpdateRequest?.allowWhatsApp, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing uses owner ad data when public detail hides phone', (
    tester,
  ) async {
    final repository = FakeLocalJobsRepository()
      ..ownAds.add(_ad(id: 'private-ad', ownerId: 'test-'));
    final redactedAd = _ad(
      id: 'private-ad',
      ownerId: 'test-',
      contactMobileNumber: null,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [localJobsRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: CreateLocalAdScreen(adId: 'private-ad', initialAd: redactedAd),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.myAdsCallCount, 1);
    expect(repository.ownAds.single.contactMobileNumber, '9876543210');
    await tester.dragUntilVisible(
      find.text('Contact details'),
      find.byType(ListView).first,
      const Offset(0, -500),
    );
    final mobileField = tester.widget<TextFormField>(
      find.byType(TextFormField).last,
    );
    expect(mobileField.controller?.text, '9876543210');
    expect(tester.takeException(), isNull);
  });

  testWidgets('owner can deactivate and reactivate from ad details', (
    tester,
  ) async {
    final repository = FakeLocalJobsRepository()
      ..ownAds.add(_ad(id: 'managed-ad', ownerId: 'test-'));
    await startApp(tester, repository);
    await login(tester, 'seeker@example.test');
    await openAds(tester);
    await openMyAds(tester);
    await tester.tap(find.text('View').first);
    await tester.pumpAndSettle();

    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Edit Advertisement'), findsOneWidget);
    expect(find.text('Deactivate Advertisement'), findsOneWidget);
    await tester.tap(find.text('Deactivate Advertisement'));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate this advertisement?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Deactivate'));
    await tester.pumpAndSettle();

    expect(repository.lastDeactivatedAdId, 'managed-ad');
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Reactivate Advertisement'), findsOneWidget);
    await tester.tap(find.text('Reactivate Advertisement'));
    await tester.pumpAndSettle();
    expect(find.text('Reactivate this advertisement?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Reactivate'));
    await tester.pumpAndSettle();

    expect(repository.lastUpdatedAdId, 'managed-ad');
    expect(repository.lastAdUpdateRequest?.isActive, isTrue);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Deactivate Advertisement'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('public ads show active listings only and no owner actions', (
    tester,
  ) async {
    final repository = FakeLocalJobsRepository()
      ..publicAds.addAll([
        _ad(id: 'public-active', title: 'Visible Listing', ownerId: 'other'),
        _ad(
          id: 'public-inactive',
          title: 'Hidden Listing',
          ownerId: 'other',
          isActive: false,
        ),
      ]);
    await startApp(tester, repository);
    await login(tester, 'seeker@example.test');
    await openAds(tester);

    expect(find.text('Visible Listing'), findsOneWidget);
    expect(find.text('Hidden Listing'), findsNothing);
    await tester.tap(find.text('View').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Advertisement'), findsNothing);
    expect(find.text('Deactivate Advertisement'), findsNothing);
    expect(find.text('Reactivate Advertisement'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

ClassifiedAd _ad({
  required String id,
  String title = 'Local plumber',
  required String ownerId,
  bool isActive = true,
  String? contactMobileNumber = '9876543210',
}) => ClassifiedAd(
  id: id,
  title: title,
  description: 'Available for local work',
  categoryId: 2,
  categoryName: 'Services',
  cityId: 1,
  cityName: 'Pune',
  cityState: 'Maharashtra',
  price: 500,
  userId: ownerId,
  userName: 'Local person',
  isActive: isActive,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  area: 'Camp',
  imageUrls: const [],
  contactPersonName: 'Asha',
  contactMobileNumber: contactMobileNumber,
  allowPhoneCall: true,
  allowWhatsApp: true,
);
