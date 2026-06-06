import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tiktok_algo/main.dart';
import 'package:tiktok_algo/state/app_state.dart';

void main() {
  testWidgets('App loads with feed screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TikTokAlgoApp());
    await tester.pumpAndSettle();

    expect(find.text('TikTok Algo'), findsOneWidget);
    expect(find.text('Video Feed'), findsOneWidget);
    expect(find.text('Watch'), findsWidgets);
  });

  testWidgets('Interaction updates user vector', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const TikTokAlgoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Watch').first);
    await tester.pumpAndSettle();

    expect(find.text('User vector · 1 interactions'), findsOneWidget);
  });
}
