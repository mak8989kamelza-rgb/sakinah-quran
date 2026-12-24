import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'adhan_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 26),
          children: [
            const SectionHeader('المظهر'),
            Card(
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    groupValue: state.themeMode,
                    title: const Text('نهاري'),
                    onChanged: (v) => state.setThemeMode(v!),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    groupValue: state.themeMode,
                    title: const Text('ليلي'),
                    onChanged: (v) => state.setThemeMode(v!),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    groupValue: state.themeMode,
                    title: const Text('حسب النظام'),
                    onChanged: (v) => state.setThemeMode(v!),
                  ),
                ],
              ),
            ),
            const SectionHeader('حجم خط المصحف'),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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
                            activeColor: AppColors.gold,
                            label: '${(state.fontScale * 100).round()}%',
                            onChanged: (v) => state.setFontScale(v),
                          ),
                        ),
                        const Icon(Icons.text_increase_rounded, size: 22),
                      ],
                    ),
                    Text(
                      'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                      style: TextStyle(
                        fontFamily: 'AmiriQuran',
                        fontSize: 22 * state.fontScale,
                        height: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            const SectionHeader('الأذان والتنبيهات'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_active_rounded,
                    color: AppColors.gold),
                title: const Text('أذان تلقائي في وقت كل صلاة'),
                subtitle: Text(
                  state.adhanEnabled
                      ? 'مفعّل — مجدول ${state.adhanScheduledCount} أذان'
                      : 'مقفول — اضغط للتفعيل',
                  style: const TextStyle(fontSize: 11.5),
                ),
                trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdhanSettingsScreen()),
                ),
              ),
            ),
            const SectionHeader('عن التطبيق'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'سكينة القرآن — تطبيق إسلامي يعمل بالكامل بدون إنترنت: المصحف كاملًا، الأذكار، السبحة، '
                      'أسماء الله الحسنى، ومواقيت الصلاة. لا يوجد سيرفر ولا يتم إرسال أي بيانات.',
                      style: TextStyle(fontSize: 12.5, height: 1.9),
                    ),
                    const SizedBox(height: 14),
                    const Text('مصادر النصوص',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(height: 6),
                    Text(scope.quran.data!.source,
                        style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.7)),
                    const SizedBox(height: 8),
                    Text(scope.adhkar.source,
                        style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.7)),
                    const SizedBox(height: 8),
                    Text(scope.asma.source,
                        style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.7)),
                    const SizedBox(height: 8),
                    const Text(
                      'الخطوط: Amiri وAmiri Quran وCairo — رخصة الخطوط المفتوحة OFL.',
                      style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.7),
                    ),
                    const SizedBox(height: 14),
                    const Text('الإصدار ١.٠.٠',
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
