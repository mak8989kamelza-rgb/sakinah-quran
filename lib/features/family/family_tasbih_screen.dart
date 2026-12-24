import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// سبحة العائلة: جهاز واحد، عدّاد لكل فرد، والمجموع بيتجمع.
class FamilyTasbihScreen extends StatelessWidget {
  const FamilyTasbihScreen({super.key});

  Future<void> _addMember(BuildContext context, AppState state) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('اسم الفرد',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          autofocus: true,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontFamily: 'Cairo'),
          decoration: const InputDecoration(hintText: 'مثال: ماما'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('ضيف', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
    if (name != null) await state.addFamilyMember(name);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final members = state.familyCounters.entries.toList();

    return PremiumPage(
      title: 'سبحة العائلة',
      subtitle: 'كل واحد بيسبّح على عدّاده',
      actions: [
        GestureDetector(
          onTap: () => _addMember(context, state),
          child: Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.person_add_alt_1_rounded,
                    size: 15, color: palette.accent),
                const SizedBox(width: 5),
                Text(
                  'ضيف فرد',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              children: [
                Text(
                  'مجموع البيت',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                Text(
                  toArabicDigits(state.familyTotal),
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                Text(
                  members.isEmpty
                      ? 'ضيف أفراد البيت وابدأوا التسبيح مع بعض'
                      : '${toArabicDigits(members.length)} فرد · تسبيح جماعي',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (members.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Text(
                'ضيف أسماء البيت من الزرار اللي فوق. كل واحد له عدّاد، ودوسة واحدة بتزيد عدّاده.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  height: 1.9,
                  color: Theme.of(context).hintColor,
                ),
              ),
            )
          else
            for (final member in members)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () => state.familyTap(member.key),
                  child: SoftCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.accent.withValues(alpha: 0.15),
                          ),
                          child: Text(
                            member.key.characters.first,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: palette.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            member.key,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          toArabicDigits(member.value),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: palette.accent,
                          ),
                        ),
                        IconButton(
                          onPressed: () => state.removeFamilyMember(member.key),
                          icon: Icon(Icons.close_rounded,
                              size: 16, color: Theme.of(context).hintColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          if (members.isNotEmpty) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: state.resetFamily,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('تصفير عدّادات البيت',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
