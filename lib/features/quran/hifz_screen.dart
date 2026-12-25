import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// نطاق البداية لما تختار سورة: من أول آية لآخر آية فيها.
({int from, int to, int current}) hifzRangeForSurah(Surah surah) =>
    (from: 1, to: surah.ayahCount, current: 1);

/// وضع الحفظ: تختار سورة ونطاق آيات، تكرر كل آية بعدد مرات، وتقدر تغطي النص وتسمّع نفسك.
class HifzScreen extends StatefulWidget {
  const HifzScreen({super.key});

  @override
  State<HifzScreen> createState() => _HifzScreenState();
}

class _HifzScreenState extends State<HifzScreen> {
  static const _kSurah = 'hifz_surah';
  static const _kFrom = 'hifz_from';
  static const _kTo = 'hifz_to';
  static const _kTarget = 'hifz_target';

  int _surah = 1;
  int _from = 1;
  int _to = 7;
  int _current = 1;
  int _done = 0;
  int _target = 5;
  bool _hidden = false;

  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _surah = prefs.getInt(_kSurah) ?? 1;
      _target = prefs.getInt(_kTarget) ?? 5;
    });
    _clampToSurah(resetRange: true);
  }

  Surah? _surahOf(QuranData data, int number) {
    if (number < 1 || number > data.surahs.length) return null;
    return data.surahs[number - 1];
  }

  void _clampToSurah({bool resetRange = false}) {
    final data = AppScope.of(context).quran.data;
    if (data == null) return;
    final surah = _surahOf(data, _surah);
    if (surah == null) return;
    if (resetRange) {
      _from = (_prefs?.getInt(_kFrom) ?? 1).clamp(1, surah.ayahCount);
      _to = (_prefs?.getInt(_kTo) ?? surah.ayahCount).clamp(_from, surah.ayahCount);
      _current = (_prefs?.getInt('hifz_ayah') ?? _from).clamp(_from, _to);
    } else {
      _from = _from.clamp(1, surah.ayahCount);
      _to = _to.clamp(_from, surah.ayahCount);
      _current = _current.clamp(_from, _to);
    }
    _done = 0;
  }

  void _save() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setInt(_kSurah, _surah);
    prefs.setInt(_kFrom, _from);
    prefs.setInt(_kTo, _to);
    prefs.setInt(_kTarget, _target);
    prefs.setInt('hifz_ayah', _current);
  }

  void _repeat() {
    setState(() {
      _done++;
      if (_done >= _target) _hidden = true;
    });
    _save();
  }

  void _next() {
    setState(() {
      if (_current < _to) {
        _current++;
        _done = 0;
        _hidden = false;
      }
    });
    _save();
  }

  void _previous() {
    setState(() {
      if (_current > _from) {
        _current--;
        _done = 0;
        _hidden = false;
      }
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final data = AppScope.of(context).quran.data;
    if (data == null) {
      return const PremiumPage(
        title: 'وضع الحفظ',
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final surah = _surahOf(data, _surah) ?? data.surahs.first;
    final ayahText = surah.ayahs[_current - 1];
    final inRange = _to - _from + 1;
    final progress = inRange == 0 ? 0.0 : (_current - _from + 1) / inRange;

    return PremiumPage(
      title: 'وضع الحفظ',
      subtitle: '${surah.name} · آية ${toArabicDigits(_current)} من ${toArabicDigits(_to)}',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: surah.number,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    items: [
                      for (final s in data.surahs)
                        DropdownMenuItem(
                          value: s.number,
                          child: Text(
                            '${toArabicDigits(s.number)} · ${s.name}',
                            style: const TextStyle(
                                fontFamily: 'Cairo', fontSize: 13.5),
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      final range = hifzRangeForSurah(data.surahs[value - 1]);
                      setState(() {
                        _surah = value;
                        _from = range.from;
                        _to = range.to;
                        _current = range.current;
                        _done = 0;
                        _hidden = false;
                      });
                      _save();
                    },
                  ),
                ),
                const Divider(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _RangeField(
                        label: 'من آية',
                        value: _from,
                        max: _to,
                        onChanged: (v) => setState(() {
                          _from = v;
                          if (_current < _from) _current = _from;
                          _done = 0;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RangeField(
                        label: 'لآية',
                        value: _to,
                        min: _from,
                        max: surah.ayahCount,
                        onChanged: (v) => setState(() {
                          _to = v;
                          if (_current > _to) _current = _to;
                          _done = 0;
                        }),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'آية ${toArabicDigits(_current)}',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.accent,
                        ),
                      ),
                    ),
                    Text(
                      '${toArabicDigits(_done)} / ${toArabicDigits(_target)} تكرار',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => setState(() => _hidden = !_hidden),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 150),
                    padding: const EdgeInsets.all(14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.18),
                      ),
                    ),
                    child: _hidden
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.visibility_off_rounded,
                                  size: 26, color: palette.accent),
                              const SizedBox(height: 8),
                              Text(
                                'سمّع لنفسك… دوس على الكارت تشوف الآية',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            ayahText,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'AmiriQuran',
                              fontSize: 25,
                              height: 2.0,
                              color: context.isDark
                                  ? AppColors.cream
                                  : palette.deep,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: palette.accent.withValues(alpha: 0.13),
                    valueColor: AlwaysStoppedAnimation(palette.accent),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final t in const [3, 5, 10, 20])
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _target = t;
                              _done = 0;
                            });
                            _save();
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _target == t
                                  ? palette.accent.withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: palette.accent.withValues(
                                    alpha: _target == t ? 0.5 : 0.18),
                              ),
                            ),
                            child: Text(
                              toArabicDigits(t),
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _target == t
                                    ? palette.accent
                                    : Theme.of(context).hintColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _RoundButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: _current > _from ? _previous : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: _done >= _target
                            ? (_current < _to ? _next : null)
                            : _repeat,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.accent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            _done >= _target
                                ? (_current < _to
                                    ? 'اللي بعدها'
                                    : 'خلصت النطاق ✓')
                                : 'كررت الآية',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: palette.deep,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _RoundButton(
                      icon: Icons.chevron_left_rounded,
                      onTap: _current < _to ? _next : null,
                    ),
                  ],
                ),
                if (_done >= _target && _current >= _to)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'تمّ النطاق كله — تقدر ترجع تعيده أو تختار نطاق جديد.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        color: palette.accent,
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

class _RangeField extends StatelessWidget {
  const _RangeField({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.min = 1,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            color: Theme.of(context).hintColor,
          ),
        ),
        const SizedBox(height: 2),
        DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: value.clamp(min, max),
            isExpanded: true,
            borderRadius: BorderRadius.circular(14),
            items: [
              for (var i = min; i <= max; i++)
                DropdownMenuItem(
                  value: i,
                  child: Text(
                    toArabicDigits(i),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: palette.accent,
                    ),
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.accent
              .withValues(alpha: onTap == null ? 0.05 : 0.14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          size: 20,
          color: onTap == null
              ? Theme.of(context).hintColor.withValues(alpha: 0.4)
              : palette.accent,
        ),
      ),
    );
  }
}
