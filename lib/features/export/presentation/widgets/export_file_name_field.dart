import 'package:flutter/services.dart';

import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/export_file_name.dart';

/// Name input with a read-only extension chip.
class ExportFileNameField extends StatelessWidget {
  /// Creates the field.
  const ExportFileNameField({
    super.key,
    required this.controller,
    required this.extension,
    required this.onChanged,
    this.errorText,
  });

  /// Text controller owned by the screen.
  final TextEditingController controller;

  /// Extension shown in the chip, without the dot.
  final String extension;

  /// Called on every edit with the sanitized text.
  final ValueChanged<String> onChanged;

  /// Inline error under the row, when invalid.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? tokens.surface : tokens.surfaceSecondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textAlignVertical: TextAlignVertical.center,
                maxLength: ExportFileName.maxLength,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(
                    RegExp('[${RegExp.escape(ExportFileName.forbidden)}]'),
                  ),
                ],
                style: AppTypography.bodyMd.copyWith(color: tokens.onSurface),
                decoration: InputDecoration(
                  counterText: '',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterSm,
                    vertical: 11,
                  ),
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.control44,
                    maxHeight: AppSizes.control44,
                  ),
                  filled: true,
                  fillColor: fill,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(color: tokens.outlineStrong),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(color: tokens.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.gutterTiny),
            Container(
              height: AppSizes.control44,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: tokens.outline),
              ),
              child: Text(
                ExportFileName.extensionLabel(extension),
                style: AppTypography.tabularSm.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            errorText!,
            style: AppTypography.labelSm.copyWith(color: tokens.error),
          ),
        ],
      ],
    );
  }
}
