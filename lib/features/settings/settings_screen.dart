import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';
import 'adhan_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final palette = context.palette;

    return PremiumPage(
      title: 'الإعدادات',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          _SectionTitle('المظهر'),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final mode in [
                  (ThemeMode.light, 'نهاري', Icons.light_mode_rounded),
                  (ThemeMode.dark, 'ليلي', Icons.dark_mode_rounded),
                  (ThemeMode.system, 'حسب النظام', Icons.brightness_auto_rounded),
                ])
                  ListTile(
                    leading: Icon(mode.$3,
                        color: state.themeMode == mode.$1
                            ? palette.accent
                            : Theme.of(context).hintColor,
                        size: 20),
                    title: Text(mode.$2,
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
                    trailing: state.themeMode == mode.$1
                        ? Icon(Icons.check_circle_rounded, color: palette.accent, size: 20)
                        : null,
                    onTap: () => state.setThemeMode(mode.$1),
                  ),
              ],
            ),
          ),
          _SectionTitle('حجم خط المصحف'),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.text_decrease_rounded, size: 18),
                    Expanded(
                      child: Slider(
                        value: state.fontScale,
                        min: 0.8,
                        max: 1.8,
                        divisions: 10,
                        activeColor: palette.accent,
                        label: '${(state.fontScale * 100).round()}%',
                        onChanged: (v) => state.setFontScale(v),
                      ),
                    ),
                    const Icon(Icons.text_increase_rounded, size: 22),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                  style: TextStyle(
                    fontFamily: 'AmiriQuran',
                    fontSize: 22 * state.fontScale,
                    height: 2,
                  ),
                ),
              ],
            ),
          ),
          _SectionTitle('الأذان والتنبيهات'),
          SoftCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdhanSettingsScreen()),
            ),
            child: ListTile(
              leading: Icon(Icons.notifications_active_rounded, color: palette.accent, size: 20),
              title: const Text('أذان تلقائي في وقت كل صلاة',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(
                state.adhanEnabled
                    ? 'مفعّل · مجدول ${state.adhanScheduledCount} أذان'
                    : 'مقفول · اضغط للتفعيل',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 11.5),
              ),
              trailing: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 13, color: Theme.of(context).hintColor),
            ),
          ),
          _SectionTitle('خلفية كارت الصلاة'),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              children: [
                for (final img in AppState.heroImages)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => state.setHeroImage(img.id),
                      child: Column(
                        children: [
                          Container(
                            height: 46,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: state.heroImageId == img.id
                                    ? palette.accent
                                    : Colors.transparent,
                                width: 2,
                              ),
                              image: img.asset == null
                                  ? null
                                  : DecorationImage(
                                      image: AssetImage(img.asset!),
                                      fit: BoxFit.cover,
                                    ),
                              color: img.asset == null
                                  ? palette.primary.withValues(alpha: 0.12)
                                  : null,
                            ),
                            child: img.asset == null
                                ? Icon(Icons.block_rounded,
                                    size: 18,
                                    color: Theme.of(context).hintColor)
                                : null,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            img.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 9.5,
                              color: state.heroImageId == img.id
                                  ? palette.accent
                                  : Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _SectionTitle('عن التطبيق'),
          SoftCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.mosque_rounded, size: 34, color: palette.accent),
                      const SizedBox(height: 8),
                      const Text(
                        'محمد أحمد كامل',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'تطوير',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10,
                          letterSpacing: 3,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                const Text(
                  'سكينة · تطبيق إسلامي يعمل بالكامل بدون إنترنت: المصحف كاملًا، الأذكار، السبحة، '
                  'أسماء الله الحسنى، ومواقيت الصلاة. لا يوجد سيرفر ولا يتم إرسال أي بيانات.',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.9),
                ),
                const SizedBox(height: 14),
                Text('مصادر النصوص',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: palette.accent)),
                const SizedBox(height: 6),
                for (final src in [scope.quran.data!.source, scope.adhkar.source, scope.asma.source])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      src,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        color: Theme.of(context).hintColor,
                        height: 1.7,
                      ),
                    ),
                  ),
                const Text(
                  'الخطوط: Amiri وAmiri Quran وCairo · رخصة الخطوط المفتوحة OFL.',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, height: 1.7),
                ),
                const SizedBox(height: 12),
                Text(
                  'الإصدار ١.٠.٠',
                  style: TextStyle(fontSize: 10.5, color: Theme.of(context).hintColor),
                ),
              ],
            ),
          ),
          _SectionTitle('المواقيت'),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.calculate_rounded,
                      size: 20, color: palette.accent),
                  title: const Text('طريقة الحساب',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 14)),
                  subtitle: Text(
                    state.methodChosen
                        ? '${state.method.label} · يدوي'
                        : '${state.method.label} · تلقائي حسب المدينة',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        color: Theme.of(context).hintColor),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded, size: 20),
                  onTap: () => _pickMethod(context, state),
                ),
                if (state.methodChosen)
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.autorenew_rounded,
                        size: 18, color: palette.accent),
                    title: const Text('رجوع للتلقائي',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    subtitle: Text(
                      'هيرجع لـ ${state.autoMethod.label}',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          color: Theme.of(context).hintColor),
                    ),
                    onTap: () => state.resetMethodToAuto(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'إزاحة الدقايق لكل صلاة',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.accent),
                ),
                const SizedBox(height: 4),
                Text(
                  state.prayerTimesVerified
                      ? 'الفرق بين حساب التطبيق والمصدر الرسمي (بالدقايق).'
                      : 'المواقيت محسوبة محليًا — مفيش فرق مسجّل.',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      height: 1.6,
                      color: Theme.of(context).hintColor),
                ),
                const SizedBox(height: 8),
                for (final prayer in const [
                  Prayer.fajr,
                  Prayer.dhuhr,
                  Prayer.asr,
                  Prayer.maghrib,
                  Prayer.isha,
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            prayer.label,
                            style: const TextStyle(
                                fontFamily: 'Cairo', fontSize: 13),
                          ),
                        ),
                        Text(
                          _offsetLabel(state.prayerOffsets[prayer] ?? 0),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: (state.prayerOffsets[prayer] ?? 0) == 0
                                ? Theme.of(context).hintColor
                                : palette.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// «+٢ د» / «-١ د» / «مطابقة».
  static String _offsetLabel(int minutes) {
    if (minutes == 0) return 'مطابقة';
    final sign = minutes > 0 ? '+' : '-';
    return '$sign${toArabicDigits(minutes.abs())} د';
  }

  Future<void> _pickMethod(BuildContext context, AppState state) async {
    final palette = context.palette;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('طريقة الحساب',
            style:
                TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              leading: Icon(Icons.autorenew_rounded,
                  size: 18,
                  color: state.methodChosen
                      ? Theme.of(ctx).hintColor
                      : palette.accent),
              title: const Text('تلقائي حسب المدينة',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
              subtitle: Text(
                state.autoMethod.label,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Theme.of(ctx).hintColor),
              ),
              onTap: () {
                Navigator.pop(ctx);
                state.resetMethodToAuto();
              },
            ),
            const Divider(height: 8),
            for (final m in CalcMethod.values)
              ListTile(
                dense: true,
                title: Text(m.label,
                    style:
                        const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                trailing: state.methodChosen && state.method == m
                    ? Icon(Icons.check_circle_rounded,
                        size: 18, color: palette.accent)
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  state.setMethod(m);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 18, 6, 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: palette.accent,
            ),
          ),
        ],
      ),
    );
  }
}
