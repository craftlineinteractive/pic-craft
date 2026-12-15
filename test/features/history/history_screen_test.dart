import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/history/presentation/screens/history_screen.dart';
import 'package:piccraft/features/history/presentation/widgets/history_item_tile.dart';

import '../../support/settings_test_support.dart';

Widget _harness() {
  return ProviderScope(
    overrides: settingsTestOverrides(),
    child: MaterialApp(
      theme: buildLightTheme(),
      home: const Scaffold(body: HistoryScreen()),
    ),
  );
}

Future<void> _setPhoneSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1236, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('renders the groups and entries', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.groupToday), findsOneWidget);
    expect(find.text(AppStrings.groupYesterday), findsOneWidget);
    expect(find.text('mountain_landscape.jpg'), findsOneWidget);
    expect(find.byType(HistoryItemTile), findsWidgets);
  });

  testWidgets('search narrows the list and clear restores it', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'mountain');
    await tester.pumpAndSettle();
    expect(find.byType(HistoryItemTile), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noMatchingImages), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryItemTile), findsWidgets);
  });

  testWidgets('favorites filter keeps two entries', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.filterFavorites));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryItemTile), findsNWidgets(2));
    expect(find.text('portrait_image.webp'), findsOneWidget);
  });

  testWidgets('item sheet opens from the overflow button', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('More actions for city_photo.png'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.openInEditor), findsOneWidget);
    expect(find.text(AppStrings.deleteFromHistory), findsOneWidget);
  });

  testWidgets('clear history flow ends in the empty state', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.moreVertical).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.clearHistory));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.clearHistoryQuestion), findsOneWidget);
    await tester.tap(find.text(AppStrings.clear));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.noHistory), findsOneWidget);
    expect(find.byType(HistoryItemTile), findsNothing);
  });
}
