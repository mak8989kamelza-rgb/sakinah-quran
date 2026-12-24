import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../services/tilawa_service.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// اختيار القارئ الافتراضي للتلاوة · ١٥ قارئ، كلهم رجال.
class ReciterPickerScreen extends StatefulWidget {
  const ReciterPickerScreen({super.key});

  @override
  State<ReciterPickerScreen> createState() => _ReciterPickerScreenState();
}

class _ReciterPickerScreenState extends State<ReciterPickerScreen> {
  final _service = TilawaService.instance;

  @override
  void initState() {
    super.initState();
    _service.init().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return PremiumPage(
      title: 'القرّاء',
      subtitle: '${toArabicDigits(Reciter.all.length)} قارئ · اختار اللي يريحك',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 26),
        children: [
          for (final r in Reciter.all) ...[
            SoftCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: InkWell(
                onTap: () async {
                  await _service.setReciter(r.id);
                  if (mounted) setState(() {});
                },
                child: Row(
                  children: [
                    Icon(
                      _service.reciter.id == r.id
                          ? Icons.check_circle_rounded
                          : Icons.person_outline_rounded,
                      size: 20,
                      color: _service.reciter.id == r.id
                          ? palette.accent
                          : Theme.of(context).hintColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.name,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: context.isDark ? palette.accentSoft : palette.deep,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'حفص عن عاصم · مرتّل · ١١٤ سورة',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 6),
          Text(
            'كل قارئ بيتنزّل في مجلد منفصل، والسورة اللي نزّلتها بتشتغل بدون نت. '
            'بتقدر تمسح أي تنزيل من شريط التلاوة في شاشة السورة.',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10.5,
              height: 1.7,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }
}
