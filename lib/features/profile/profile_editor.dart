import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/store.dart';
import '../../shared/image_bytes.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/figcraft_icon.dart';

class ProfileEditor extends ConsumerStatefulWidget {
  const ProfileEditor({super.key});
  @override
  ConsumerState<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<ProfileEditor> {
  final fields = <String, TextEditingController>{};
  String image = '';
  final form = GlobalKey<FormState>();
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final store = ref.read(campusProvider);
    image = store.exportProfileImage;
    for (final key in ['name', 'major', 'faculty', 'student', 'gpa']) {
      final localized = !store.fa && ['name', 'major', 'faculty'].contains(key)
          ? '${key}En'
          : key;
      fields[key] = TextEditingController(
        text: store.setting<String>(localized),
      );
    }
  }

  @override
  void dispose() {
    for (final f in fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final photo = imageBytes(image);
    final labels = {
      'name': tr(c, 'نام', 'Name'),
      'major': tr(c, 'رشته', 'Major'),
      'faculty': tr(c, 'دانشکده', 'Faculty'),
      'student': tr(c, 'شماره دانشجویی (اختیاری)', 'Student ID (optional)'),
      'gpa': tr(c, 'معدل کل (اختیاری)', 'Overall GPA (optional)'),
    };
    return Scaffold(
      appBar: Heading(tr(c, 'ویرایش پروفایل', 'Edit profile'), back: true),
      body: Form(
        key: form,
        child: PageList(
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Palette(c).blueBg,
                foregroundImage: photo == null ? null : MemoryImage(photo),
                child: const FigcraftIcon(CampusGlyph.profile),
              ),
            ),
            Center(
              child: Wrap(
                children: [
                  TextButton(
                    onPressed: () async {
                      try {
                        final item = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 360,
                          maxHeight: 360,
                          imageQuality: 75,
                        );
                        if (item == null) return;
                        final bytes = await item.readAsBytes();
                        if (mounted) {
                          setState(() => image = base64Encode(bytes));
                        }
                      } catch (_) {
                        if (c.mounted) {
                          notice(
                            c,
                            tr(
                              c,
                              'انتخاب تصویر ممکن نبود',
                              'Could not select an image',
                            ),
                          );
                        }
                      }
                    },
                    child: Text(tr(c, 'تغییر تصویر', 'Change photo')),
                  ),
                  if (photo != null)
                    TextButton(
                      onPressed: () => setState(() => image = ''),
                      child: Text(tr(c, 'حذف تصویر', 'Remove photo')),
                    ),
                ],
              ),
            ),
            for (final key in labels.keys)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: fields[key],
                  decoration: InputDecoration(labelText: labels[key]),
                  keyboardType: key == 'gpa'
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : null,
                  validator: (v) {
                    final text = v?.trim() ?? '';
                    if (key == 'name' && text.isEmpty) {
                      return tr(c, 'نام را وارد کنید', 'Enter a name');
                    }
                    if (key == 'gpa' && text.isNotEmpty) {
                      final gpa = double.tryParse(
                        latinDigits(text).replaceAll('٫', '.'),
                      );
                      if (gpa == null || !gpa.isFinite || gpa < 0 || gpa > 20) {
                        return tr(
                          c,
                          'عددی بین ۰ تا ۲۰ وارد کنید',
                          'Enter a number from 0 to 20',
                        );
                      }
                    }
                    return null;
                  },
                ),
              ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!(form.currentState?.validate() ?? false)) return;
                      setState(() => saving = true);
                      final changes = <String, dynamic>{'avatar': image};
                      for (final key in fields.keys) {
                        final value = fields[key]!.text.trim();
                        if (['name', 'major', 'faculty'].contains(key)) {
                          final localized = store.fa ? key : '${key}En';
                          if (value != store.setting<String>(localized)) {
                            changes[key] = value;
                            changes['${key}En'] = value;
                          }
                        } else {
                          changes[key] = key == 'gpa'
                              ? latinDigits(value).replaceAll('٫', '.')
                              : value;
                        }
                      }
                      try {
                        await store.set(changes);
                        if (c.mounted) Navigator.pop(c);
                      } catch (_) {
                        if (c.mounted) {
                          setState(() => saving = false);
                          notice(
                            c,
                            tr(c, 'ذخیره انجام نشد', 'Could not save profile'),
                          );
                        }
                      }
                    },
              child: Text(tr(c, 'ذخیره', 'Save')),
            ),
          ],
        ),
      ),
    );
  }
}
