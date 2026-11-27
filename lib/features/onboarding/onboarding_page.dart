import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/campus_logo.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<OnboardingPage> {
  bool configure = false;
  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final p = Palette(c);
    if (!configure) {
      return Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (c, constraints) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 570),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 52),
                          const Center(child: CampusLogo(size: 130)),
                          const SizedBox(height: 18),
                          Center(
                            child: Label(
                              tr(c, 'کمپس‌لایف', 'CampusLife'),
                              size: 24,
                              bold: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Label(
                              tr(
                                c,
                                'مدیریت آفلاین زندگی دانشگاهی',
                                'Plan your campus life offline',
                              ),
                              size: 15,
                              bold: true,
                              color: p.blue,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            tr(
                              c,
                              'کلاس‌ها، تکالیف، پروژه‌ها و امتحانات خود را بدون نیاز به اینترنت مدیریت کنید.',
                              'Organize classes, assignments, projects and exams on your device.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: p.muted, fontSize: 13),
                          ),
                          const Spacer(),
                          const SizedBox(height: 36),
                          FilledButton(
                            onPressed: () => setState(() => configure = true),
                            child: Text(tr(c, 'شروع', 'Get started')),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => store.set({'onboarded': true}),
                            child: Text(
                              tr(c, 'ورود بدون تنظیمات', 'Skip setup'),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final modes = ['light', 'dark', 'system'];
    return Scaffold(
      appBar: Heading(
        tr(c, 'زبان و پوسته', 'Language & appearance'),
        subtitle: tr(
          c,
          'زبان و ظاهر برنامه را انتخاب کنید.',
          'Choose your preferred language and appearance.',
        ),
      ),
      body: PageList(
        padding: const EdgeInsets.all(24),
        children: [
          for (final lang in ['fa', 'en']) ...[
            Panel(
              color: store.setting<String>('language') == lang
                  ? p.blueBg
                  : p.surface,
              onTap: () => store.set({'language': lang}),
              child: Row(
                children: [
                  Icon(
                    lang == store.setting<String>('language')
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: p.blue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Label(
                          lang == 'fa' ? 'فارسی' : 'English',
                          size: 15,
                          bold: true,
                        ),
                        Label(
                          lang == 'fa'
                              ? 'تقویم شمسی • راست‌چین'
                              : 'Gregorian calendar • LTR',
                          size: 11,
                          color: p.muted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 6),
          Label(tr(c, 'پوسته برنامه', 'Appearance'), bold: true),
          const SizedBox(height: 8),
          ChoiceRow(
            [
              tr(c, 'روشن', 'Light'),
              tr(c, 'تاریک', 'Dark'),
              tr(c, 'سیستم', 'System'),
            ],
            modes.indexOf(store.setting<String>('theme')),
            (i) => store.set({'theme': modes[i]}),
            fill: true,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => store.set({'onboarded': true}),
            child: Text(tr(c, 'شروع استفاده', 'Open CampusLife')),
          ),
        ],
      ),
    );
  }
}
