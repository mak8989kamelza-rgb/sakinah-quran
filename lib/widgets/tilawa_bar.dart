import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/tilawa_service.dart';
import 'common.dart';

/// شريط تشغيل التلاوة أسفل شاشة السورة · يشتغل من الملفات على الجهاز بس.
class TilawaBar extends StatefulWidget {
  const TilawaBar({super.key, required this.surahNumber, required this.surahName});

  final int surahNumber;
  final String surahName;

  @override
  State<TilawaBar> createState() => _TilawaBarState();
}

class _TilawaBarState extends State<TilawaBar> {
  final _service = TilawaService.instance;
  bool? _downloaded;
  int? _size;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onService);
    _refresh();
  }

  @override
  void dispose() {
    _service.removeListener(_onService);
    super.dispose();
  }

  void _onService() {
    if (mounted) setState(() {});
  }

  Future<void> _refresh() async {
    final downloaded = await _service.isDownloaded(widget.surahNumber);
    final size = downloaded ? await _service.downloadedSize(widget.surahNumber) : null;
    if (!mounted) return;
    setState(() {
      _downloaded = downloaded;
      _size = size;
    });
  }

  String _mb(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} م.ب';
    }
    return '${(bytes / 1024).round()} ك.ب';
  }

  String _clock(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _pickReciter(BuildContext context) async {
    final palette = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.accent.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 6, 18, 6),
              child: Text('اختار القارئ',
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            ),
            for (final r in Reciter.all)
              ListTile(
                dense: true,
                title: Text(r.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                trailing: _service.reciter.id == r.id
                    ? Icon(Icons.check_circle_rounded, color: palette.accent, size: 18)
                    : null,
                onTap: () async {
                  await _service.setReciter(r.id);
                  if (context.mounted) Navigator.of(context).pop();
                  await _refresh();
                },
              ),
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 4, 18, 8),
              child: Text(
                'كل قارئ بيتنزّل في مجلد منفصل · التنزيلات بتفضل محفوظة.',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isThis = _service.currentSurah == widget.surahNumber;
    final downloading = _service.downloadingSurah == widget.surahNumber;

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: palette.accent.withValues(alpha: 0.25))),
        boxShadow: [
          BoxShadow(
            color: palette.deep.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (downloading) ...[
              Row(
                children: [
                  Icon(Icons.downloading_rounded, size: 18, color: palette.accent),
                  const SizedBox(width: 8),
                  Text(
                    'بينزّل سورة ${widget.surahName}…',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5),
                  ),
                  const Spacer(),
                  Text(
                    '${(_service.downloadProgress * 100).round()}%',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: palette.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _service.downloadProgress,
                  minHeight: 6,
                  backgroundColor: palette.accent.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
                ),
              ),
            ] else if (_downloaded == true) ...[
              Row(
                children: [
                  Material(
                    color: palette.accent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () async {
                        if (isThis && _service.playing) {
                          await _service.pause();
                        } else {
                          await _service.play(widget.surahNumber, surahName: widget.surahName);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          isThis && _service.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: palette.deep,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => _pickReciter(context),
                          child: Row(
                            children: [
                              Text(
                                _service.reciter.name.split('(').first.trim(),
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Icon(Icons.expand_more_rounded,
                                  size: 14, color: palette.accent),
                            ],
                          ),
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            overlayShape: SliderComponentShape.noOverlay,
                          ),
                          child: Slider(
                            value: isThis
                                ? (_service.duration.inMilliseconds == 0
                                    ? 0
                                    : (_service.position.inMilliseconds /
                                            _service.duration.inMilliseconds)
                                        .clamp(0.0, 1.0))
                                : 0,
                            activeColor: palette.accent,
                            onChanged: isThis
                                ? (v) => _service.seek(Duration(
                                      milliseconds:
                                          (v * _service.duration.inMilliseconds).round(),
                                    ))
                                : null,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              _clock(isThis ? _service.position : Duration.zero),
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _clock(isThis ? _service.duration : Duration.zero),
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    children: [
                      IconButton(
                        tooltip: 'مسح التنزيل',
                        onPressed: () async {
                          await _service.deleteDownload(widget.surahNumber);
                          await _refresh();
                        },
                        icon: Icon(Icons.delete_outline_rounded,
                            size: 18, color: Theme.of(context).hintColor),
                      ),
                      if (_size != null)
                        Text(
                          _mb(_size!),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 9,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Icon(Icons.offline_pin_rounded, size: 18, color: palette.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تلاوة أوفلاين',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _pickReciter(context),
                          child: Text(
                          'تنزيل مرة واحدة (${_service.reciter.name.split('(').first.trim()}) وتشتغل بدون نت',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () async {
                      final ok = await _service.download(widget.surahNumber);
                      await _refresh();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? 'تم تنزيل سورة ${widget.surahName} · تشتغل دلوقتي بدون نت'
                              : (_service.lastError ?? 'التنزيل فشل · اتأكد من النت')),
                        ),
                      );
                    },
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text('تنزيل', style: TextStyle(fontSize: 12.5)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                  ),
                ],
              ),
              if (_service.lastError != null && !downloading)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _service.lastError!,
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: Colors.orange),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
