import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/dharma_typography.dart';

/// Standard Dynamic Bottom Sheet for Dharma Kendra.
///
/// Complies with `docs/08-ui-system/design_system.md`:
/// - Canvas: Pure White `#FFFFFF` canvas (`AppColors.white`)
/// - Corner Radius: 32px top radius (`BorderRadius.vertical(top: Radius.circular(32))`)
/// - Height: Dynamic sizing by default (wraps content height up to 90% screen height)
/// - Drag Handle: 40x4dp centered pill (`AppColors.border`)
class DharmaBottomSheet extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final bool showDragHandle;
  final bool isScrollable;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;
  final EdgeInsetsGeometry? padding;
  final Color backgroundColor;
  final double topRadius;

  const DharmaBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.showDragHandle = true,
    this.isScrollable = false,
    this.initialChildSize = 0.5,
    this.minChildSize = 0.25,
    this.maxChildSize = 0.9,
    this.padding,
    this.backgroundColor = AppColors.white,
    this.topRadius = AppRadius.bottomSheet,
  });

  /// Displays the bottom sheet dynamically with a transparent modal backdrop,
  /// ensuring 32px rounded top corners and pure white canvas render cleanly.
  static Future<T?> show<T>({
    BuildContext? context,
    required Widget child,
    String? title,
    String? subtitle,
    Widget? trailing,
    bool isScrollable = false,
    double initialChildSize = 0.5,
    double minChildSize = 0.25,
    double maxChildSize = 0.9,
    bool showDragHandle = true,
    EdgeInsetsGeometry? padding,
    bool isDismissible = true,
    bool enableDrag = true,
    Color backgroundColor = AppColors.white,
  }) {
    final effectiveContext = context ?? Get.context;
    final content = DharmaBottomSheet(
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      isScrollable: isScrollable,
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      showDragHandle: showDragHandle,
      padding: padding,
      backgroundColor: backgroundColor,
      child: child,
    );

    if (effectiveContext != null) {
      return showModalBottomSheet<T>(
        context: effectiveContext,
        backgroundColor: Colors.transparent,
        elevation: 0,
        isDismissible: isDismissible,
        enableDrag: enableDrag,
        isScrollControlled: true,
        builder: (_) => content,
      );
    } else {
      return Get.bottomSheet<T>(
        content,
        backgroundColor: Colors.transparent,
        isDismissible: isDismissible,
        enableDrag: enableDrag,
        isScrollControlled: true,
        elevation: 0,
      );
    }
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    if (title == null && subtitle == null && trailing == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: DharmaTypography.heading(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.governmentBlue,
                      text: title,
                    ),
                  ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: DharmaTypography.bodyStyle(
                      fontSize: 14,
                      color: AppColors.textTertiary,
                      text: subtitle,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sheetDecoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(topRadius),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, -4),
        ),
      ],
    );

    final bool useDraggable = isScrollable ||
        (initialChildSize != 0.5 || minChildSize != 0.25 || maxChildSize != 0.9);

    if (useDraggable) {
      return DraggableScrollableSheet(
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: sheetDecoration,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showDragHandle) _buildDragHandle(),
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: padding ?? const EdgeInsets.symmetric(horizontal: 20),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    // Dynamic height mode (sizes directly to content height up to 90% screen height)
    final maxHeight = MediaQuery.of(context).size.height * 0.9;
    return Container(
      decoration: sheetDecoration,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showDragHandle) _buildDragHandle(),
                _buildHeader(),
                Padding(
                  padding: padding ??
                      const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
