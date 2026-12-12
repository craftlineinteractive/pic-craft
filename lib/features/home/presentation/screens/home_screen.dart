import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/ui/material_export.dart';
import '../../application/recent_images_provider.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/recent_images_section.dart';
import '../widgets/select_image_card.dart';

/// Home tab: start an edit, see recent images, use a quick action.
class HomeScreen extends ConsumerWidget {
  /// Creates the Home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recents = ref.watch(recentImagesProvider);
    return Column(
      children: [
        const HomeTopBar(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.pageMargin),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const SelectImageCard(),
                          const SizedBox(height: AppSpacing.gutterMd),
                          RecentImagesSection(
                            entries: recents,
                            onViewAll: () => context.go(AppRoutes.history),
                            onOpenEntry: (entry) =>
                                goToEditor(context, fileName: entry.fileName),
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          const QuickActionsRow(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
