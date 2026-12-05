// AI-assisted change: Create or edit a menu: names and descriptions in Arabic and English, a show/hide switch, and delete when editing.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../data/menu_repository.dart';
import '../domain/models/menu.dart';
import '../providers/menu_providers.dart';
import 'menu_widgets.dart';

/// Result of the form, so the screen behind it knows what happened.
enum MenuFormResult { saved, deleted }

class MenuFormPage extends ConsumerStatefulWidget {
  const MenuFormPage({super.key, required this.restaurantId, this.menu});
  final int restaurantId;

  /// The menu being edited, or null for a new one.
  final RestaurantMenu? menu;

  @override
  ConsumerState<MenuFormPage> createState() => _MenuFormPageState();
}

class _MenuFormPageState extends ConsumerState<MenuFormPage> {
  final _form = GlobalKey<FormState>();
  late final _nameAr = TextEditingController(text: widget.menu?.nameAr);
  late final _nameEn = TextEditingController(text: widget.menu?.nameEn);
  late final _descriptionAr = TextEditingController(
    text: widget.menu?.descriptionAr,
  );
  late final _descriptionEn = TextEditingController(
    text: widget.menu?.descriptionEn,
  );
  late var _active = widget.menu?.isActive ?? true;
  var _busy = false;

  bool get _editing => widget.menu != null;

  @override
  void dispose() {
    for (final c in [_nameAr, _nameEn, _descriptionAr, _descriptionEn]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(
    Future<void> Function(MenuRepository repo) action,
    MenuFormResult result,
  ) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(menuRepositoryProvider));
      if (!mounted) return;
      refreshMenus(ref);
      Navigator.pop(context, result);
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final draft = MenuDraft(
      nameAr: _nameAr.text.trim(),
      nameEn: _nameEn.text.trim(),
      descriptionAr: _descriptionAr.text.trim(),
      descriptionEn: _descriptionEn.text.trim(),
      isActive: _active,
    );
    await _run(
      (repo) => _editing
          ? repo.updateMenu(widget.restaurantId, widget.menu!.id, draft)
          : repo.createMenu(widget.restaurantId, draft),
      MenuFormResult.saved,
    );
  }

  Future<void> _delete() async {
    final s = l10n(context);
    final ok = await confirmDelete(
      context,
      title: s.deleteMenuTitle,
      body: s.deleteMenuBody,
    );
    if (!ok || !mounted) return;
    await _run(
      (repo) => repo.deleteMenu(widget.restaurantId, widget.menu!.id),
      MenuFormResult.deleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? s.editMenu : s.newMenu)),
      body: Form(
        key: _form,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            FormTextField(
              controller: _nameAr,
              label: s.nameArLabel,
              textDirection: TextDirection.rtl,
            ),
            FormTextField(
              controller: _nameEn,
              label: s.nameEnLabel,
              textDirection: TextDirection.ltr,
            ),
            FormTextField(
              controller: _descriptionAr,
              label: s.descriptionArLabel,
              required: false,
              maxLines: 3,
              textDirection: TextDirection.rtl,
            ),
            FormTextField(
              controller: _descriptionEn,
              label: s.descriptionEnLabel,
              required: false,
              maxLines: 3,
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 4),
            SettingSwitch(
              title: s.menuActiveLabel,
              subtitle: s.menuActiveHint,
              value: _active,
              onChanged: (value) => setState(() => _active = value),
            ),
            if (_editing) ...[
              const SizedBox(height: 28),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.clay,
                ),
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline),
                label: Text(s.deleteMenu),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(s.saveLabel),
        ),
      ),
    );
  }
}
