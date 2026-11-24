import 'package:com.rsmn574.app/features/startup/data/pages/onboarding_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('onboarding exposes primary navigation controls', (tester) async {
    await tester.pumpWidget(
      buildTestApp(OnboardingPage(onCompleted: () async {})),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('公共運輸'), findsOneWidget);
    expect(find.text('下一步'), findsOneWidget);
    expect(find.text('略過'), findsOneWidget);

    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(find.textContaining('即時掌握'), findsOneWidget);
  });

  testWidgets('onboarding is fully translated in English', (tester) async {
    await tester.pumpWidget(
      buildTestApp(OnboardingPage(onCompleted: () async {}), locale: en),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('All your transit'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    // 英文介面不應殘留中文
    expect(find.textContaining('公共運輸'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('REAL TIME'), findsOneWidget);
  });
}
