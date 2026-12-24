import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakinah/core/app_state.dart';
import 'package:sakinah/data/models.dart';
import 'package:sakinah/data/quran_repository.dart';
import 'package:sakinah/features/prayer/prayer_screen.dart';
import 'package:sakinah/widgets/common.dart';

void main() {
  testWidgets('الضغط على علامة الصح بيسجّل الصلاة في السجل', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs);

    await tester.pumpWidget(
      AppScope(
        state: state,
        quran: QuranRepository(),
        adhkar: const AdhkarData(source: 'test', categories: []),
        asma: const AsmaData(source: 'test', names: []),
        child: const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: PrayerScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final today = DateTime.now();
    expect(state.prayedOn(today).length, 0);

    final checks = find.byIcon(Icons.check_rounded);
    expect(checks.evaluate().isNotEmpty, isTrue);

    await tester.tap(checks.first);
    await tester.pump(const Duration(milliseconds: 300));

    expect(state.prayedOn(today).length, 1,
        reason: 'المفروض صلاة واحدة اتعلّمت');
  });
}
