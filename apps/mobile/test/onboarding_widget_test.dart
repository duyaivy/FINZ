import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finz_mobile/shell/learner_shell.dart';
import 'package:finz_mobile/onboarding.dart';

import 'onboarding_test.dart' as fixtures;

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  testWidgets('shell offers internal session entry and privacy context', (
    tester,
  ) async {
    await tester.pumpWidget(const OnboardingTestApp());
    expect(find.text('FinZ'), findsWidgets);
    await tapText(tester, 'Phiên thử nội bộ');
    await tester.pumpAndSettle();
    expect(find.text('Địa chỉ API'), findsOneWidget);
    expect(find.text('Access token'), findsOneWidget);
  });
  testWidgets(
    'six steps save drafts, back restores selections, refuse accepted and goals ordered max two',
    (tester) async {
      final api = fixtures.MemoryApi();
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('A'), repository: api),
      );
      await tester.pumpAndSettle();
      expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
      expect(find.textContaining('quyền riêng tư'), findsOneWidget);
      await tapText(tester, 'F. Không muốn cung cấp.');
      await tester.pump();
      await tapText(tester, 'Tiếp tục');
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Hiện tại bạn đang là?')).dy,
        greaterThanOrEqualTo(56),
      );
      await tapText(tester, 'Quay lại');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tapText(tester, 'Tiếp tục');
      await tester.pumpAndSettle();
      await tapText(tester, 'B. Sinh viên.');
      await tapText(tester, 'Tiếp tục');
      await tester.pumpAndSettle();
      await tapText(tester, 'F. Không muốn chia sẻ.');
      await tapText(tester, 'Tiếp tục');
      await tester.pumpAndSettle();
      await tapText(tester, 'B. Kiểm soát mua sắm theo cảm xúc.');
      await tapText(tester, 'A. Quản lý thu nhập và chi tiêu hiệu quả.');
      await tapText(tester, 'C. Xây dựng thói quen tiết kiệm.');
      await tester.pump();
      expect(find.text('Chỉ chọn tối đa 2 mục tiêu.'), findsOneWidget);
      await tapText(tester, 'Tiếp tục');
      await tester.pumpAndSettle();
      expect(api.saves.last['answers']['Q04'], ['B', 'A']);
      await tapText(tester, 'D. Khá tự tin và muốn nâng cao kiến thức.');
      await tapText(tester, 'Tiếp tục');
      await tester.pumpAndSettle();
      await tapText(tester, 'A. Dưới 5 phút.');
      await tapText(tester, 'Hoàn tất');
      await tester.pumpAndSettle();
      expect(find.text('Học tập'), findsWidgets);
      expect(find.text('Tổ Ong'), findsNothing);
      expect(find.text('Kiến thức: Chưa có dữ liệu'), findsOneWidget);
      await tapText(tester, 'Hồ sơ');
      await tester.pumpAndSettle();
      expect(find.text('XP: 42'), findsOneWidget);
      await tapText(tester, 'Chỉnh sửa hồ sơ');
      await tester.pumpAndSettle();
      expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
      await tester.tap(find.byTooltip('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(find.text('XP: 42'), findsNothing);
      expect(find.text('Độ tuổi của bạn là?'), findsNothing);
    },
  );
  testWidgets(
    'server 422 shows field and retry keeps answers; completion waits for server',
    (tester) async {
      final api = fixtures.MemoryApi();
      api.failure = const ApiFailure(
        422,
        'INVALID_ONBOARDING',
        fields: ['answers.Q01'],
      );
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('A'), repository: api),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'F. Không muốn cung cấp.');
      await tapText(tester, 'Tiếp tục');
      await tester.pumpAndSettle();
      expect(find.textContaining('Q01'), findsWidgets);
      expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
      api.failure = null;
      await tester.drag(find.byType(ListView), const Offset(0, 1000));
      await tester.pumpAndSettle();
      await tapText(tester, 'Thử lại');
      await tester.pumpAndSettle();
      expect(api.saves.last['answers']['Q01'], 'F');
      expect(find.text('Hiện tại bạn đang là?'), findsOneWidget);
    },
  );
  testWidgets(
    'host account change clears prior completed XP and loads new draft',
    (tester) async {
      final api = fixtures.MemoryApi();
      api.data['A'] = fixtures.snapshot(
        answers: fixtures.completeAnswers,
        complete: true,
        xp: 999,
      );
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('A'), repository: api),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'Hồ sơ');
      await tester.pumpAndSettle();
      expect(find.text('XP: 999'), findsOneWidget);
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('B'), repository: api),
      );
      await tester.pumpAndSettle();
      expect(find.text('XP: 999'), findsNothing);
      expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
    },
  );
  testWidgets(
    'server draft after confirm stays in onboarding and simulation requires flag',
    (tester) async {
      final api = DraftConfirmApi();
      api.data['A'] = fixtures.snapshot(answers: fixtures.completeAnswers);
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('A'), repository: api),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tapText(tester, 'Tiếp tục');
        await tester.pumpAndSettle();
      }
      await tapText(tester, 'Hoàn tất');
      await tester.pumpAndSettle();
      expect(find.text('Hồ sơ đã hoàn tất'), findsNothing);
      final enabled = fixtures.snapshot(
        answers: fixtures.completeAnswers,
        complete: true,
      );
      enabled['featureFlags']['learningEnabled'] = false;
      enabled['featureFlags']['simulationEnabled'] = true;
      api.data['B'] = enabled;
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('B'), repository: api),
      );
      await tester.pumpAndSettle();
      expect(find.text('Học tập'), findsNothing);
      expect(find.text('Tổ Ong'), findsWidgets);
      expect(find.textContaining('Tính năng đã được bật'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Tổ Ong'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tính năng đã được bật'), findsOneWidget);
    },
  );
  testWidgets(
    'draft restart confirmation from old session cannot wipe new account',
    (tester) async {
      final api = fixtures.MemoryApi();
      api.data['B'] = fixtures.snapshot(answers: {'Q01': 'B'});
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('A'), repository: api),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'Làm lại bản nháp');
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        OnboardingTestApp(session: fixtures.session('B'), repository: api),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Làm lại'));
      await tester.pumpAndSettle();
      expect(api.saves, isEmpty);
      expect(api.data['B']!['answers'], {'Q01': 'B'});
    },
  );
}

class DraftConfirmApi extends fixtures.MemoryApi {
  @override
  Future<LearningSnapshot> save(
    AuthenticatedSession session,
    Map<String, dynamic> request,
  ) async => LearningSnapshot.fromJson(
    fixtures.snapshot(
      answers: Map<String, dynamic>.from(request['answers'] as Map),
      revision: (request['revision'] as int) + 1,
    ),
  );
}

class OnboardingTestApp extends StatelessWidget {
  const OnboardingTestApp({super.key, this.session, this.repository});
  final AuthenticatedSession? session;
  final LearningRepository? repository;
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: LearnerShell(session: session, repository: repository),
  );
}
