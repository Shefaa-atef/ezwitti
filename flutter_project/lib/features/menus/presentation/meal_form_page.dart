// AI-assisted change: Create or edit a meal: names and descriptions in both languages, a short code, a photo from the bundled dish images, availability, and delete when editing.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../restaurants/domain/models/restaurant.dart' show assetForImageKey;
import '../data/menu_repository.dart';
import '../domain/models/menu.dart';
import '../providers/menu_providers.dart';
import 'menu_widgets.dart';

/// Dish photos bundled under assets/images/. The API stores the file name.
/// TODO(backend): replace with photo upload once the backend stores images.
const mealPhotoKeys = [
  'falafel.png',
  'food-hummus.png',
  'food-foul-medames.png',
  'food-tomato-qalayet.png',
  'food-potato-mufarakeh.png',
  'food-chicken-sandwich.png',
  'food-falafel-sandwich.png',
  'food-egg-sandwich.png',
  'food-shawarma-mutabbaq.png',
  'food-luqaimat.png',
  'chicken-rice.png',
  'jordanian-table.png',
];

final _slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');

/// "Falafel Wrap!" -> "falafel-wrap".
String slugFrom(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

class MealFormPage extends ConsumerStatefulWidget {
  const MealFormPage({super.key, required this.restaurantId, this.meal});
  final int restaurantId;

  /// The meal being edited, or null for a new one.
  final ManagedMeal? meal;

  @override
  ConsumerState<MealFormPage> createState() => _MealFormPageState();
}

class _MealFormPageState extends ConsumerState<MealFormPage> {
  final _form = GlobalKey<FormState>();
  late final _nameAr = TextEditingController(text: widget.meal?.nameAr);
  late final _nameEn = TextEditingController(text: widget.meal?.nameEn);
  late final _slug = TextEditingController(text: widget.meal?.slug);
  late final _descriptionAr = TextEditingController(
    text: widget.meal?.descriptionAr,
  );
  late final _descriptionEn = TextEditingController(
    text: widget.meal?.descriptionEn,
  );
  late var _imageKey = widget.meal?.imageKey ?? mealPhotoKeys.first;
  late var _available = widget.meal?.available ?? true;
  var _busy = false;

  /// A new meal's code follows its English name until staff edit the code.
  late var _slugTouched = widget.meal != null;

  bool get _editing => widget.meal != null;

  @override
  void initState() {
    super.initState();
    _nameEn.addListener(() {
      if (!_slugTouched) _slug.text = slugFrom(_nameEn.text);
    });
  }

  @override
  void dispose() {
    for (final c in [_nameAr, _nameEn, _slug, _descriptionAr, _descriptionEn]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final draft = MealDraft(
      slug: _slug.text.trim(),
      nameAr: _nameAr.text.trim(),
      nameEn: _nameEn.text.trim(),
      descriptionAr: _descriptionAr.text.trim(),
      descriptionEn: _descriptionEn.text.trim(),
      imageKey: _imageKey,
      available: _available,
    );
    setState(() => _busy = true);
    try {
      final MenuRepository repo = ref.read(menuRepositoryProvider);
      final saved = _editing
          ? await repo.updateMeal(widget.meal!.id, draft)
          : await repo.createMeal(widget.restaurantId, draft);
      if (!mounted) return;
      refreshMenus(ref);
      Navigator.pop(context, saved);
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final s = l10n(context);
    final ok = await confirmDelete(
      context,
      title: s.deleteMealTitle,
      body: s.deleteMealBody,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(menuRepositoryProvider).deleteMeal(widget.meal!.id);
      if (!mounted) return;
      refreshMenus(ref);
      Navigator.pop(context);
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final photos = [
      if (!mealPhotoKeys.contains(_imageKey)) _imageKey,
      ...mealPhotoKeys,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? s.editMeal : s.newMeal)),
      body: Form(
        key: _form,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(s.mealPhoto, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 8),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final key = photos[i];
                  final selected = key == _imageKey;
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: '${s.mealPhoto} ${i + 1}',
                    child: Pressable(
                      onTap: () => setState(() => _imageKey = key),
                      child: AnimatedContainer(
                        duration: AppMotion.of(context, AppMotion.quick),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppRadii.medium + 3,
                          ),
                          border: Border.all(
                            width: 2.5,
                            color: selected
                                ? AppColors.ink
                                : Colors.transparent,
                          ),
                        ),
                        child: FramedPhoto(
                          assetForImageKey(key),
                          width: 72,
                          height: 72,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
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
            Focus(
              onFocusChange: (focused) {
                if (focused) _slugTouched = true;
              },
              child: FormTextField(
                controller: _slug,
                label: s.slugLabel,
                helper: s.slugHint,
                maxLength: 100,
                textDirection: TextDirection.ltr,
                validator: (value) =>
                    _slugPattern.hasMatch(value) ? null : s.slugInvalid,
              ),
            ),
            FormTextField(
              controller: _descriptionAr,
              label: s.descriptionArLabel,
              maxLength: 2000,
              maxLines: 3,
              textDirection: TextDirection.rtl,
            ),
            FormTextField(
              controller: _descriptionEn,
              label: s.descriptionEnLabel,
              maxLength: 2000,
              maxLines: 3,
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 4),
            SettingSwitch(
              title: s.mealAvailableLabel,
              subtitle: s.mealAvailableHint,
              value: _available,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                setState(() => _available = value);
              },
            ),
            if (_editing) ...[
              const SizedBox(height: 28),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.clay,
                ),
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline),
                label: Text(s.deleteMeal),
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
