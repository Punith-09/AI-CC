import 'package:aicc/core/di/injection_container.dart';
import 'package:aicc/features/auth/data/models/register_request.dart';
import 'package:aicc/features/safety/data/models/safety_models.dart';
import 'package:aicc/features/safety/data/repository/safety_repository.dart';
import 'package:aicc/features/safety/presentation/pages/blocked_users_screen.dart';
import 'package:aicc/features/safety/presentation/pages/terms_screen.dart';
import 'package:aicc/features/safety/presentation/widgets/report_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() async {
    await sl.reset();
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('report dialog requires a reason and submits the selection', (
    tester,
  ) async {
    ReportReason? submittedReason;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => ReportDialog(
                  targetType: ReportTargetType.post,
                  targetId: 'post-1',
                  onSubmit:
                      ({
                        required targetType,
                        required targetId,
                        required reason,
                        description,
                      }) async {
                        submittedReason = reason;
                      },
                ),
              ),
              child: const Text('Open report'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit report'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a reason for your report.'), findsOneWidget);

    await tester.ensureVisible(find.text('Spam').first);
    await tester.tap(find.text('Spam').first);
    await tester.tap(find.text('Submit report'));
    await tester.pumpAndSettle();
    expect(submittedReason, ReportReason.spam);
  });

  test(
    'registration payload includes explicit terms acceptance and version',
    () {
      final request = RegisterRequest(
        username: 'jane',
        email: 'jane@example.com',
        password: 'a-secure-password',
        role: 'artist',
        mobile: '1234567890',
        age: 25,
        gender: 'Other',
        termsAccepted: true,
      );

      expect(request.toJson()['termsAccepted'], isTrue);
      expect(request.toJson()['termsVersion'], SafetyTerms.version);
    },
  );

  testWidgets('blocked users screen loads and unblocks an account', (
    tester,
  ) async {
    final repository = _FakeSafetyRepository([
      const BlockedUserModel(
        id: 'user-1',
        username: 'blocked',
        displayName: 'Blocked User',
      ),
    ]);
    sl.registerSingleton<SafetyRepository>(repository);

    await tester.pumpWidget(const MaterialApp(home: BlockedUsersScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Blocked User'), findsOneWidget);
    expect(find.text('Unblock'), findsOneWidget);

    await tester.tap(find.text('Unblock'));
    await tester.pumpAndSettle();
    expect(repository.unblockedIds, ['user-1']);
    expect(find.text('Blocked User'), findsNothing);
    expect(find.text('You have not blocked anyone.'), findsOneWidget);
  });

  testWidgets('terms page explains reporting and moderation consequences', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TermsScreen()));
    expect(find.text('Terms of Use'), findsOneWidget);
    expect(find.textContaining('Report inappropriate content'), findsOneWidget);
    expect(find.textContaining('may be removed'), findsOneWidget);
  });
}

class _FakeSafetyRepository implements SafetyRepository {
  final List<BlockedUserModel> users;
  final List<String> unblockedIds = [];

  _FakeSafetyRepository(this.users);

  @override
  Future<List<BlockedUserModel>> getBlockedUsers() async => users;

  @override
  Future<void> unblockUser(String userId) async {
    unblockedIds.add(userId);
    users.removeWhere((user) => user.id == userId);
  }

  @override
  Future<void> blockUser(String userId) async {}

  @override
  Future<void> submitReport({
    required ReportTargetType targetType,
    required String targetId,
    required ReportReason reason,
    String? description,
  }) async {}
}
