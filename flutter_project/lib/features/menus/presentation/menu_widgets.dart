// AI-assisted change: Pieces shared by the menu-management screens: loading and error states, a delete confirmation, form helpers and the meal row.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../domain/models/menu.dart';

/// Shows a spinner while [value] loads, an error with a retry button when it
/// fails, and [data] once it is ready.
class AsyncSection<T> extends StatelessWidget {
  const AsyncSection({
    super.key,
    required this.value,
    required this.onRetry,
    required this.data,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    return switch (value) {
      AsyncData(:final value) => data(value),
      AsyncError() => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: s.common_error,
        message: s.common_somethingWentWrong,
        action: OutlinedButton(onPressed: onRetry, child: Text(s.common_retry)),
      ),
      _ => Center(
        child: Semantics(
          label: s.common_loading,
          child: const CircularProgressIndicator(),
        ),
      ),
    };
  }
}

/// Asks before deleting. Returns true when the person confirms.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final s = l10n(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.common_cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.clay),
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.deleteLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// A labelled text field for the management forms.
class FormTextField extends StatelessWidget {
  const FormTextField({
    super.key,
    required this.controller,
    required this.label,
    this.required = true,
    this.maxLength = 200,
    this.maxLines = 1,
    this.textDirection,
    this.helper,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLength, maxLines;
  final TextDirection? textDirection;
  final String? helper;
  final String? Function(String value)? validator;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        minLines: 1,
        maxLength: maxLength,
        textDirection: textDirection,
        textInputAction: maxLines == 1
            ? TextInputAction.next
            : TextInputAction.newline,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper ?? (required ? null : s.fieldOptional),
          counterText: '',
        ),
        validator: (raw) {
          final value = raw?.trim() ?? '';
          if (required && value.isEmpty) return s.fieldRequired;
          return validator?.call(value);
        },
      ),
    );
  }
}

/// An on/off setting with a title and an explanation. Drawn without a
/// ListTile so it can sit on the grey [Surface].
class SettingSwitch extends StatelessWidget {
  const SettingSwitch({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Surface(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 10, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    ),
  );
}

/// One meal as a row: photo, name, description and availability.
class ManagedMealRow extends StatelessWidget {
  const ManagedMealRow({
    super.key,
    required this.meal,
    this.onTap,
    this.trailing,
    this.divider = true,
  });

  final ManagedMeal meal;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final lang = language(context);
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: AppColors.line))
            : null,
      ),
      child: Row(
        children: [
          FramedPhoto(
            meal.imageAsset,
            width: 60,
            height: 60,
            dim: !meal.available,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name(lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (meal.description(lang).isNotEmpty)
                  Text(
                    meal.description(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (!meal.available) ...[
                  const SizedBox(height: 4),
                  StatusDot(label: s.mealUnavailableTag, color: AppColors.clay),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              (onTap == null
                  ? const SizedBox.shrink()
                  : const Icon(
                      Icons.chevron_right,
                      color: AppColors.faint,
                      size: 20,
                    )),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: Pressable(onTap: onTap, scale: .985, child: row),
    );
  }
}
