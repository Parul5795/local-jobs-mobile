import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/app/app.dart';
import 'package:local_jobs_mobile/features/auth/data/auth_repository.dart';
import 'package:local_jobs_mobile/features/auth/models/auth_state.dart';
import 'package:local_jobs_mobile/features/auth/models/user_model.dart';
import 'package:local_jobs_mobile/features/auth/providers/auth_provider.dart';
import 'package:local_jobs_mobile/features/localjobs/data/localjobs_repository.dart';
import 'package:local_jobs_mobile/features/profile/data/profile_repository.dart';
import 'package:local_jobs_mobile/features/profile/data/user_account_repository.dart';
import 'package:local_jobs_mobile/features/profile/models/profile_model.dart';
import 'package:local_jobs_mobile/features/profile/models/update_user_request.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_localjobs_repository.dart';

void main() {
  Future<void> startApp(WidgetTester tester, String role) async {
    final user = UserModel(
      id: 'profile-user',
      email: 'person@example.test',
      fullName: 'Local Person',
      phone: '9876543210',
      role: role,
      createdAt: DateTime.utc(2026),
    );
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(() => _AuthNotifier(user)),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          profileRepositoryProvider.overrideWithValue(
            _ProfileRepository(user, returnProfile: role == 'Employer'),
          ),
          userAccountRepositoryProvider.overrideWithValue(
            _UserAccountRepository(user),
          ),
          localJobsRepositoryProvider.overrideWithValue(
            FakeLocalJobsRepository(),
          ),
        ],
        child: const LocalJobsApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
  }

  testWidgets('Employer sees both My Posts rows and reaches both managers', (
    tester,
  ) async {
    await startApp(tester, 'Employer');
    await openProfile(tester);

    expect(find.text('My Posts'), findsOneWidget);
    expect(find.text('My Posted Jobs'), findsOneWidget);
    expect(find.text('My Posted Ads'), findsOneWidget);
    expect(find.text('Manage your job listings'), findsOneWidget);
    expect(find.text('Manage your advertisements'), findsOneWidget);

    await tester.tap(find.text('My Posted Jobs'));
    await tester.pumpAndSettle();
    expect(find.text('Your Posted Jobs'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Posted Ads'));
    await tester.pumpAndSettle();
    expect(find.text('My Ads'), findsOneWidget);
    expect(find.text('You have not posted any ads yet.'), findsOneWidget);
    await tester.tap(find.text('Ads').last);
    await tester.pumpAndSettle();
    expect(find.text('Local Classifieds'), findsOneWidget);
    expect(find.text('My Ads'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'JobSeeker sees only My Posted Ads, including first-use profile',
    (tester) async {
      await startApp(tester, 'JobSeeker');
      await openProfile(tester);

      expect(find.text('My Posts'), findsOneWidget);
      expect(find.text('My Posted Jobs'), findsNothing);
      expect(find.text('My Posted Ads'), findsOneWidget);

      await tester.tap(find.text('My Posted Ads'));
      await tester.pumpAndSettle();
      expect(find.text('My Ads'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

class _AuthNotifier extends AuthNotifier {
  _AuthNotifier(this.user);
  final UserModel user;
  @override
  AuthState build() => Authenticated(user);
}

class _ProfileRepository implements ProfileRepository {
  _ProfileRepository(this.user, {required this.returnProfile});
  final UserModel user;
  final bool returnProfile;
  @override
  Future<ProfileModel?> getProfile(UserModel _) async =>
      returnProfile ? ProfileModel.fromUser(user) : null;
  @override
  Future<ProfileModel> updateProfile(ProfileModel profile) async => profile;
}

class _UserAccountRepository implements UserAccountRepository {
  _UserAccountRepository(this.user);
  final UserModel user;
  @override
  Future<UserModel> getMe() async => user;
  @override
  Future<UserModel> updateMe(UpdateUserRequest request) async => UserModel(
    id: user.id,
    email: user.email,
    fullName: request.name,
    phone: request.phoneNumber,
    role: user.role,
    createdAt: user.createdAt,
  );
}
