import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_colors.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/premium/presentation/widgets/plan_price_skeleton.dart';
import '../../app/theme/contrast_helper.dart';

void main() {
  const cases = <(String, Color, Color)>[
    (
      'light selected card',
      AppColors.lightTextDisabled,
      AppColors.lightSurfaceSelected,
    ),
    (
      'light unselected card',
      AppColors.lightTextDisabled,
      AppColors.lightSurfaceSecondary,
    ),
    (
      'dark selected card',
      AppColors.darkTextDisabled,
      AppColors.darkSurfaceElevated,
    ),
    ('dark unselected card', AppColors.darkTextDisabled, AppColors.darkSurface),
  ];

  for (final (name, bar, background) in cases) {
    test('skeleton is at least 1.5:1 on the $name', () {
      final ratio = contrastRatio(bar, background);
      // ignore: avoid_print
      print('$name skeleton contrast = ${ratio.toStringAsFixed(2)}');
      expect(ratio, greaterThanOrEqualTo(1.5));
    });
  }

  for (final dark in [false, true]) {
    testWidgets('skeleton bars use textDisabled in ${dark ? 'dark' : 'light'}', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: dark ? buildDarkTheme() : buildLightTheme(),
            home: const Scaffold(body: Center(child: PlanPriceSkeleton())),
          ),
        ),
      );
      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(PlanPriceSkeleton),
              matching: find.byType(Container),
            ),
          )
          .toList();
      expect(containers, hasLength(2));
      for (final container in containers) {
        final decoration = container.decoration! as BoxDecoration;
        expect(
          decoration.color,
          dark ? AppColors.darkTextDisabled : AppColors.lightTextDisabled,
        );
      }
    });
  }
}
