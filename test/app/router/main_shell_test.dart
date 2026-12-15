import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/features/history/presentation/screens/history_screen.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';
import 'package:piccraft/features/settings/presentation/screens/settings_screen.dart';

import '../../support/settings_test_support.dart';

void main() {
  testWidgets('shows three tabs and switches between them', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: settingsTestOverrides(),
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(HistoryScreen), findsNothing);

    await tester.tap(find.byIcon(AppIcons.history));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryScreen), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.settings));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('back from another tab returns to Home', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: settingsTestOverrides(),
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.history));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
