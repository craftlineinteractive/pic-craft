import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/features/premium/application/plan_prices_controller.dart';
import 'package:piccraft/features/premium/data/mock/mock_plan_prices_source.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/history/application/history_controller.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';
import 'package:piccraft/features/home/presentation/widgets/recent_image_tile.dart';
import 'package:piccraft/features/premium/presentation/screens/premium_screen.dart';

import '../../support/settings_test_support.dart';

class _EmptyHistoryController extends HistoryController {
  @override
  HistoryState build() => const HistoryState(entries: []);
}

Widget _harness({ProviderContainer? container}) {
  final app = MaterialApp(
    theme: buildLightTheme(),
    home: const Scaffold(body: HomeScreen()),
  );
  if (container == null) {
    return ProviderScope(child: app);
  }
  return UncontrolledProviderScope(container: container, child: app);
}

void main() {
  testWidgets('renders the select card, four recent tiles and quick actions', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appTitle), findsOneWidget);
    expect(find.text(AppStrings.selectImage), findsOneWidget);
    expect(find.text(AppStrings.chooseImage), findsOneWidget);
    expect(find.text(AppStrings.browseFiles), findsOneWidget);
    expect(find.byType(RecentImageTile), findsNWidgets(4));
    expect(find.text(AppStrings.camera), findsOneWidget);
    expect(find.text(AppStrings.browse), findsOneWidget);
    expect(find.text(AppStrings.noRecentImages), findsNothing);
  });

  testWidgets('shows the empty block when history is empty', (tester) async {
    final container = ProviderContainer(
      overrides: [
        historyControllerProvider.overrideWith(_EmptyHistoryController.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_harness(container: container));
    await tester.pumpAndSettle();

    expect(find.byType(RecentImageTile), findsNothing);
    expect(find.text(AppStrings.noRecentImages), findsOneWidget);
    expect(find.text(AppStrings.noRecentImagesBody), findsOneWidget);
  });

  testWidgets('PRO pill opens the Premium screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...settingsTestOverrides(),
          planPricesSourceProvider.overrideWithValue(
            const MockPlanPricesSource(delay: Duration.zero),
          ),
        ],
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.pro));
    await tester.pumpAndSettle();

    expect(find.byType(PremiumScreen), findsOneWidget);
  });
}
