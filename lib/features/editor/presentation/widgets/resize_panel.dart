import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../application/editor_controller.dart';

/// Width and height fields with the aspect lock in the middle.
class ResizePanel extends ConsumerStatefulWidget {
  /// Creates the panel for [fileName].
  const ResizePanel({super.key, required this.fileName});

  /// File name of the session, or null for the default image.
  final String? fileName;

  @override
  ConsumerState<ResizePanel> createState() => _ResizePanelState();
}

class _ResizePanelState extends ConsumerState<ResizePanel> {
  late final TextEditingController _width;
  late final TextEditingController _height;
  final FocusNode _widthFocus = FocusNode();
  final FocusNode _heightFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final edits = ref.read(editorControllerProvider(widget.fileName)).edits;
    _width = TextEditingController(text: '${edits.width}');
    _height = TextEditingController(text: '${edits.height}');
    _widthFocus.addListener(() {
      if (!_widthFocus.hasFocus) {
        _commitWidth();
      }
    });
    _heightFocus.addListener(() {
      if (!_heightFocus.hasFocus) {
        _commitHeight();
      }
    });
  }

  @override
  void dispose() {
    _width.dispose();
    _height.dispose();
    _widthFocus.dispose();
    _heightFocus.dispose();
    super.dispose();
  }

  void _commitWidth() {
    final value = int.tryParse(_width.text);
    final notifier = ref.read(
      editorControllerProvider(widget.fileName).notifier,
    );
    if (value == null) {
      _syncFields();
      return;
    }
    notifier.setResizeWidth(value);
    _syncFields();
  }

  void _commitHeight() {
    final value = int.tryParse(_height.text);
    final notifier = ref.read(
      editorControllerProvider(widget.fileName).notifier,
    );
    if (value == null) {
      _syncFields();
      return;
    }
    notifier.setResizeHeight(value);
    _syncFields();
  }

  void _syncFields() {
    final edits = ref.read(editorControllerProvider(widget.fileName)).edits;
    if (!_widthFocus.hasFocus) {
      _width.text = '${edits.width}';
    }
    if (!_heightFocus.hasFocus) {
      _height.text = '${edits.height}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = editorControllerProvider(widget.fileName);
    final edits = ref.watch(provider.select((state) => state.edits));
    final notifier = ref.read(provider.notifier);

    if (!_widthFocus.hasFocus && _width.text != '${edits.width}') {
      _width.text = '${edits.width}';
    }
    if (!_heightFocus.hasFocus && _height.text != '${edits.height}') {
      _height.text = '${edits.height}';
    }

    return Row(
      children: [
        Expanded(
          child: _SizeField(
            label: AppStrings.widthShort,
            controller: _width,
            focusNode: _widthFocus,
            onSubmitted: _commitWidth,
          ),
        ),
        const SizedBox(width: AppSpacing.gutterXs),
        _LockButton(
          locked: edits.aspectLocked,
          onPressed: notifier.toggleAspectLock,
        ),
        const SizedBox(width: AppSpacing.gutterXs),
        Expanded(
          child: _SizeField(
            label: AppStrings.heightShort,
            controller: _height,
            focusNode: _heightFocus,
            onSubmitted: _commitHeight,
          ),
        ),
      ],
    );
  }
}

class _SizeField extends StatelessWidget {
  const _SizeField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Text(
          label,
          style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
        ),
        const SizedBox(width: AppSpacing.gutterTiny),
        Expanded(
          child: SizedBox(
            height: AppSizes.control32,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => onSubmitted(),
              style: AppTypography.tabularSm.copyWith(color: tokens.onSurface),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                filled: true,
                fillColor: isDark
                    ? tokens.surfaceElevated
                    : tokens.surfaceSecondary,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.base),
                  borderSide: BorderSide(color: tokens.outlineStrong),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.base),
                  borderSide: BorderSide(color: tokens.accent),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LockButton extends StatelessWidget {
  const _LockButton({required this.locked, required this.onPressed});

  final bool locked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      toggled: locked,
      label: AppStrings.lockAspectRatio,
      child: Tooltip(
        message: AppStrings.lockAspectRatio,
        child: InkResponse(
          onTap: onPressed,
          radius: 24,
          child: SizedBox(
            width: AppSizes.control48,
            height: AppSizes.control48,
            child: Center(
              child: Container(
                width: AppSizes.control32,
                height: AppSizes.control32,
                decoration: BoxDecoration(
                  color: tokens.surfaceSelected,
                  borderRadius: BorderRadius.circular(AppRadius.base),
                  border: Border.all(color: tokens.outlineStrong),
                ),
                child: Icon(
                  locked ? AppIcons.link : AppIcons.linkOff,
                  size: AppSizes.icon14,
                  color: tokens.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
