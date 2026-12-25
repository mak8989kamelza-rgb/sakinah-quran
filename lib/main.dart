import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'data/adhkar_repository.dart';
import 'data/hijri.dart';
import 'data/models.dart';
import 'data/quran_repository.dart';
import 'features/adhkar/adhkar_screen.dart';
import 'features/adhkar/hisn_screen.dart';
import 'features/quran/hifz_screen.dart';
import 'features/quran/mushaf_pages_screen.dart';
import 'features/stats/monthly_stats_screen.dart';
import 'features/asma/asma_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/splash/splash_screen.dart';
import 'features/prayer/prayer_screen.dart';
import 'features/qada/qada_screen.dart';
import 'features/travel/travel_screen.dart';
import 'features/jumuah/jumuah_screen.dart';
import 'features/family/family_tasbih_screen.dart';
import 'features/mawaqif/mawaqif_screen.dart';
import 'features/kids/kids_screen.dart';
import 'features/wird/wird_report_screen.dart';
import 'features/quran/favorites_screen.dart';
import 'features/quran/quran_screen.dart';
import 'features/quran/surah_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/home/home_screen.dart';
import 'features/more/more_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/qibla/qibla_screen.dart';
import 'features/khatma/khatma_screen.dart';
import 'features/masjid/masjid_board_screen.dart';
import 'features/ramadan/ramadan_screen.dart';
import 'features/tafsir/tafsir_screen.dart';
import 'features/umrah/umrah_screen.dart';
import 'features/settings/adhan_settings_screen.dart';
import 'features/settings/muezzin_picker_screen.dart';
import 'features/settings/reciter_picker_screen.dart';
import 'features/tasbih/tasbih_screen.dart';
import 'features/wird/wird_screen.dart';
import 'services/prayer_notifications.dart';
import 'services/tilawa_service.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HijriDate.init();
  final state = await AppState.load();
  // تحقق من المواقيت مقابل المصدر في الخلفية · ما بيعطّلش فتح التطبيق.
  final verification = state.verifyPrayerTimes();
  if (!kIsWeb) {
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.sakinah.quran.tilawa',
        androidNotificationChannelName: 'تلاوة القرآن',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      );
    } catch (e) {
      debugPrint('audio background init failed: $e');
    }
  }
  TilawaService.instance.init();
  if (!kIsWeb && state.silentEnabled) {
    // إعادة جدولة الصامت التلقائي في كل تشغيل.
    state.applySilentMode();
  }
  final quran = QuranRepository();
  await quran.load();
  final adhkar = await AdhkarRepository.load();
  final asma = await AsmaRepository.load();
  if (!kIsWeb) {
    try {
      await PrayerNotifications.init();
      await PrayerNotifications.scheduleAdhkarReminders(
        enabled: state.adhkarReminder,
        morningMinutes: state.adhkarMorning,
        eveningMinutes: state.adhkarEvening,
      );
      if (state.adhanEnabled) {
        // إعادة جدولة الأذان في كل تشغيل (الأندرويد بيمسح الجدولة بعد إعادة التشغيل أحيانًا).
        await PrayerNotifications.scheduleAhead(
          city: state.city,
          method: state.method,
          prayers: state.adhanPrayers,
          muezzinId: state.muezzinId,
          prayerMuezzins: state.prayerMuezzins,
          preAdhanMinutes: state.preAdhanMinutes,
          fajrAlarm: state.fajrAlarm,
          offsets: state.prayerOffsets,
        );
      }
    } catch (e) {
      debugPrint('notifications init failed: $e');
    }
  }
  runApp(SakinahApp(state: state, quran: quran, adhkar: adhkar, asma: asma));

  // لو التحقق طلّع تصحيح، نعيد جدولة الأذان على المواقيت المصححة.
  verification.then((ok) async {
    if (!ok || kIsWeb || !state.adhanEnabled || state.prayerOffsets.isEmpty)
      return;
    try {
      await PrayerNotifications.scheduleAhead(
        city: state.city,
        method: state.method,
        prayers: state.adhanPrayers,
        muezzinId: state.muezzinId,
        prayerMuezzins: state.prayerMuezzins,
        preAdhanMinutes: state.preAdhanMinutes,
        fajrAlarm: state.fajrAlarm,
        offsets: state.prayerOffsets,
      );
    } catch (e) {
      debugPrint('reschedule after verification failed: $e');
    }
  });
}

class SakinahApp extends StatelessWidget {
  const SakinahApp({
    super.key,
    required this.state,
    required this.quran,
    required this.adhkar,
    required this.asma,
  });

  final AppState state;
  final QuranRepository quran;
  final AdhkarData adhkar;
  final AsmaData asma;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      quran: quran,
      adhkar: adhkar,
      asma: asma,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return MaterialApp(
            title: 'سكينة',
            debugShowCheckedModeBanner: false,
            // مسار البداية (لأخذ لقطات شاشة لشاشة معينة؛ الافتراضي '/').
            initialRoute: kIsWeb && Uri.base.fragment.length > 1
                ? Uri.base.fragment
                : const String.fromEnvironment('SHOT_ROUTE', defaultValue: '/'),
            theme: AppTheme.light(AppPalettes.byId(state.paletteId)),
            darkTheme: AppTheme.dark(AppPalettes.byId(state.paletteId)),
            // ثيم OLED أسود بالكامل · بيشتغل في الوضع الليلي بس.
            themeMode: state.paletteId == 'oled'
                ? ThemeMode.dark
                : state.themeMode,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const SplashGate(child: AppShell()),
            routes: {
              '/quran': (_) => const QuranScreen(),
              '/adhkar': (_) => const AdhkarScreen(),
              '/tasbih': (_) => const TasbihScreen(),
              '/prayer': (_) => const PrayerScreen(),
              '/masjid': (_) => const MasjidBoardScreen(),
              '/asma': (_) => const AsmaScreen(),
              '/favorites': (_) => const FavoritesScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/onboarding': (_) => const OnboardingScreen(),
              '/more': (_) => const MoreScreen(),
              '/themes': (_) => const ThemePickerScreen(),
              '/qibla': (_) => const QiblaScreen(),
              '/qada': (_) => const QadaScreen(),
              '/travel': (_) => const TravelScreen(),
              '/jumuah': (_) => const JumuahScreen(),
              '/family': (_) => const FamilyTasbihScreen(),
              '/mawaqif': (_) => const MawaqifScreen(),
              '/hisn': (_) => const HisnScreen(),
              '/stats': (_) => const MonthlyStatsScreen(),
              '/hifz': (_) => const HifzScreen(),
              '/mushaf': (_) => const MushafPagesScreen(),
              '/kids': (_) => const KidsScreen(),
              '/wird-report': (_) => const WirdReportScreen(),
              '/muezzin': (_) => const MuezzinPickerScreen(),
              '/reciters': (_) => const ReciterPickerScreen(),
              '/wird': (_) => const WirdScreen(),
              '/adhan': (_) => const AdhanSettingsScreen(),
              '/khatma': (_) => const KhatmaScreen(),
              '/ramadan': (_) => const RamadanScreen(),
              '/umrah': (_) => const UmrahScreen(),
              '/tafsir': (_) => const TafsirScreen(),
            },
            onGenerateRoute: (settings) {
              final name = settings.name ?? '/';
              if (name.startsWith('/mushaf/')) {
                final page = int.tryParse(name.split('/').last) ?? 1;
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => MushafPagesScreen(initialPage: page),
                );
              }
              if (name.startsWith('/hisn/')) {
                final id = int.tryParse(name.split('/').last) ?? 1;
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => HisnScreen(initialChapterId: id),
                );
              }
              if (name.startsWith('/surah/')) {
                final parts = name.split('/');
                final number = int.tryParse(parts[2]) ?? 1;
                final ayah = parts.length > 3 ? int.tryParse(parts[3]) : null;
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => SurahScreen(
                    surahNumber: number.clamp(1, 114),
                    initialAyah: ayah,
                  ),
                );
              }
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => const HomeScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
