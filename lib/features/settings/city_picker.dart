import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';

/// اختيار المدينة — بيظهر أول تشغيل عشان المواقيت تبقى على مكان المستخدم.
class CityPickerSheet extends StatefulWidget {
  const CityPickerSheet({super.key, this.dismissible = true});

  final bool dismissible;

  @override
  State<CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<CityPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final cities = Cities.search(_query);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                'اختَر مدينتك',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'المواقيت والأذان بيتحسبوا على المدينة اللي تختارها — بدون ما نطلب صلاحية الموقع.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: Colors.grey, height: 1.7),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                autofocus: false,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'ابحث عن مدينة...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Theme.of(context).cardTheme.color,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: ListView.builder(
                itemCount: cities.length,
                itemBuilder: (context, index) {
                  final city = cities[index];
                  final selected = city.id == state.cityId;
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      selected ? Icons.radio_button_checked_rounded : Icons.place_outlined,
                      color: selected ? AppColors.gold : Colors.grey,
                      size: 20,
                    ),
                    title: Text(city.name),
                    trailing: city.id == 'tahta' || city.id == 'sohag'
                        ? const Text('الأقرب لك', style: TextStyle(fontSize: 10, color: AppColors.gold))
                        : null,
                    onTap: () async {
                      await state.setCity(city.id);
                      await state.setCityChosen(true);
                      if (!context.mounted) return;
                      Navigator.of(context).pop(true);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
