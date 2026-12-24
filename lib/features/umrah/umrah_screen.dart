import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// دليل العمرة خطوة بخطوة مع الأدعية · كل المحتوى محفوظ داخل التطبيق (أوفلاين).
class UmrahScreen extends StatelessWidget {
  const UmrahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final done = state.umrahDone;
    final progress = done.length / umrahSteps.length;

    return PremiumPage(
      title: 'دليل العمرة',
      subtitle: 'خطوة بخطوة · يشتغل أوفلاين',
      actions: [
        if (done.isNotEmpty)
          TextButton(
            onPressed: () => state.resetUmrahSteps(),
            child: Text(
              'من الأول',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                color: palette.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.mosque_rounded, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'عمرة كاملة في ٧ خطوات',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${toArabicDigits(done.length)} من ${toArabicDigits(umrahSteps.length)}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                    valueColor: AlwaysStoppedAnimation<Color>(palette.accentSoft),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'علّم على الخطوة لما تخلصها، والتطبيق بيفتكر مكانك لما تقفله.',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    height: 1.6,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < umrahSteps.length; i++) ...[
            _StepCard(
              index: i,
              step: umrahSteps[i],
              done: done.contains(i),
              onToggle: () => state.toggleUmrahStep(i),
            ),
            const SizedBox(height: 12),
          ],
          _NoteCard(
            title: 'محظورات الإحرام',
            icon: Icons.block_rounded,
            lines: umrahForbidden,
          ),
          const SizedBox(height: 12),
          _NoteCard(
            title: 'نصايح عملية',
            icon: Icons.lightbulb_outline_rounded,
            lines: umrahTips,
          ),
          const SizedBox(height: 12),
          Text(
            'الأدعية اللي فوق من القرآن والسنة، ومكتوب تحت كل واحدة مصدرها. '
            'لو نسيت دعاء، قول «سبحان الله والحمد لله ولا إله إلا الله والله أكبر» وادعي باللي في قلبك.',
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

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.index,
    required this.step,
    required this.done,
    required this.onToggle,
  });

  final int index;
  final UmrahStep step;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hint = Theme.of(context).hintColor;

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onToggle,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? palette.accent
                        : palette.accent.withValues(alpha: 0.13),
                  ),
                  child: done
                      ? const Icon(Icons.check_rounded, size: 19, color: Colors.white)
                      : Text(
                          toArabicDigits(index + 1),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: palette.accent,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    step.title,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: context.isDark ? palette.accentSoft : palette.deep,
                    ),
                  ),
                ),
              ),
              Icon(step.icon, size: 18, color: palette.accent.withValues(alpha: 0.8)),
            ],
          ),
          const SizedBox(height: 10),
          for (final line in step.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.accent.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        height: 1.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          for (final dua in step.duas) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: context.isDark ? 0.14 : 0.09),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.accent.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dua.text,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      height: 2.0,
                      color: context.isDark ? palette.accentSoft : palette.deep,
                    ),
                  ),
                  if (dua.source.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      dua.source,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 9.5,
                        color: hint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.title, required this.icon, required this.lines});

  final String title;
  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: palette.accent),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: palette.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.accent.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        height: 1.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class UmrahDua {
  const UmrahDua(this.text, this.source);
  final String text;
  final String source;
}

class UmrahStep {
  const UmrahStep({
    required this.title,
    required this.icon,
    required this.lines,
    this.duas = const [],
  });

  final String title;
  final IconData icon;
  final List<String> lines;
  final List<UmrahDua> duas;
}

const List<UmrahStep> umrahSteps = [
  UmrahStep(
    title: '١. الإحرام من الميقات',
    icon: Icons.checkroom_rounded,
    lines: [
      'اغتسل وتطيّب قبل الإحرام (الطيب في البدن قبل الإحرام، مش على ملابس الإحرام).',
      'الرجل يلبس إزار ورداء أبيضين، والمرأة تلبس ملابسها العادية الساترة.',
      'انوِ العمرة بقلبك وقول: «لبّيك عمرة».',
    ],
    duas: [
      UmrahDua(
        'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لَا شَرِيكَ لَكَ',
        'التلبية · متفق عليه (البخاري ومسلم)',
      ),
    ],
  ),
  UmrahStep(
    title: '٢. التلبية في الطريق',
    icon: Icons.record_voice_over_rounded,
    lines: [
      'الأفضل تفضل تلبّي في الطريق لحد ما توصل البيت الحرام.',
      'الرجل يرفع صوته بالتلبية، والمرأة تُسمِع نفسها فقط.',
      'تقطع التلبية أول ما تبدأ الطواف.',
    ],
    duas: [
      UmrahDua(
        'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لَا شَرِيكَ لَكَ',
        'تكرّرها طول الطريق',
      ),
    ],
  ),
  UmrahStep(
    title: '٣. الطواف حول الكعبة · ٧ أشواط',
    icon: Icons.sync_rounded,
    lines: [
      'تبدأ من الحجر الأسود، وتخلي الكعبة على يسارك، وتلف ٧ مرات.',
      'كل ما توصل للحجر الأسود تقول «بسم الله والله أكبر» وتشير إليه بيدك.',
      'بين الركن اليماني والحجر الأسود تقول الآية اللي تحت.',
      'في باقي الشوط: سبحان الله والحمد لله ولا إله إلا الله والله أكبر، ولا حول ولا قوة إلا بالله · وادعي باللي تحب.',
      'الطواف في الأدوار العليا جائز وأهدأ لو الزحمة شديدة.',
    ],
    duas: [
      UmrahDua(
        'بِسْمِ اللَّهِ وَاللَّهُ أَكْبَرُ',
        'عند استقبال الحجر الأسود',
      ),
      UmrahDua(
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        'البقرة: ٢٠١ · تُقال بين الركن اليماني والحجر الأسود',
      ),
    ],
  ),
  UmrahStep(
    title: '٤. ركعتان بعد الطواف',
    icon: Icons.self_improvement_rounded,
    lines: [
      'صلِّ ركعتين خلف مقام إبراهيم لو المكان فاضي، وإلا في أي مكان في المسجد.',
      'اقرأ في الأولى «قل يا أيها الكافرون» وفي الثانية «قل هو الله أحد».',
      'بعدها تقدر تشرب من زمزم.',
    ],
    duas: [
      UmrahDua(
        'قُلْ يَا أَيُّهَا الْكَافِرُونَ  •  قُلْ هُوَ اللَّهُ أَحَدٌ',
        'رواه مسلم عن جابر رضي الله عنه',
      ),
    ],
  ),
  UmrahStep(
    title: '٥. الشرب من زمزم',
    icon: Icons.water_drop_rounded,
    lines: [
      'اشرب من زمزم وادعي، وجاء في الحديث: «ماء زمزم لما شُرب له».',
      'زمزم موجودة في المسجد الحرام في أماكن مخصصة، ولو محتاج تاخد معاك خد قارورة.',
    ],
    duas: [
      UmrahDua(
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا وَاسِعًا وَشِفَاءً مِنْ كُلِّ دَاءٍ',
        'أثر عن ابن عباس رضي الله عنه',
      ),
    ],
  ),
  UmrahStep(
    title: '٦. السعي بين الصفا والمروة · ٧ أشواط',
    icon: Icons.directions_walk_rounded,
    lines: [
      'تطلع الصفا، وتستقبل الكعبة، وتقرأ الآية اللي تحت.',
      'الشوط من الصفا للمروة شوط، والرجوع من المروة للصفا شوط تاني، لحد ٧ عند المروة.',
      'الرجل يسرع بين العلمين الأخضرين، والمرأة تمشي عادي.',
      'على الصفا تقول الذكر اللي تحت ٣ مرات وتدعي بينهم.',
    ],
    duas: [
      UmrahDua(
        'إِنَّ الصَّفَا وَالْمَرْوَةَ مِن شَعَائِرِ اللَّهِ',
        'البقرة: ١٥٨',
      ),
      UmrahDua(
        'اللَّهُ أَكْبَرُ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ، أَنْجَزَ وَعْدَهُ، وَنَصَرَ عَبْدَهُ، وَهَزَمَ الْأَحْزَابَ وَحْدَهُ',
        'رواه مسلم',
      ),
    ],
  ),
  UmrahStep(
    title: '٧. الحلق أو التقصير · تمّت العمرة',
    icon: Icons.content_cut_rounded,
    lines: [
      'الرجل يحلق شعره كله أو يقصّر من كل جهة، والمرأة تقصّر قدر أنملة من شعرها.',
      'بكده تمّت العمرة، وتتحلل من الإحرام وترجع لملابسك العادية.',
      'لو حلق عند حلاق، اتأكد إنه بيستخدم موس جديد.',
    ],
  ),
];

const List<String> umrahForbidden = [
  'الحلق أو التقصير قبل وقته، وتقليم الأظافر.',
  'الطيب في البدن أو الملابس · اللي تطيّب قبل الإحرام يفضل أثره، فالأفضل تغسله قبل الإحرام.',
  'الجماع ومقدماته · وهو أشد المحظورات.',
  'قتل الصيد أو المساعدة فيه، وقطع شجر الحرم.',
  'عقد النكاح أو الخطبة.',
  'الرجل: تغطية الرأس، ولبس المخيط زي القميص والبنطلون · الإزار والرداء والنعل العادي مسموح.',
  'المرأة: النقاب والقفازين، وتغطي وجهها بغير النقاب لو احتاجت.',
];

const List<String> umrahTips = [
  'خد معاك بطاقة فيها اسم الفندق ورقمه ورقم مجموعتك · أسهل حاجة تضيّع الناس.',
  'اتفق مع أهلك على مكان وزمان لو اتفرقتوا (مثلاً باب الملك فهد عند الساعة كذا).',
  'أقل أوقات زحمة: بعد الفجر، وبعد العشاء متأخر.',
  'الطواف والسعي في الدور الأول أو السطح أطول مسافة لكن أهدأ بكتير.',
  'خد ميه كفاية، وشمس مكة قوية · قبعة وشمسية لو هتمشي كتير.',
  'احفظ الأدعية اللي محتاجها قبل ما تدخل، ومش لازم تحفظ كل حاجة.',
];
