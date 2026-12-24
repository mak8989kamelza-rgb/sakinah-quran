import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart' as ja;
import 'package:just_audio_background/just_audio_background.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// قارئ متاح للتنزيل.
class Reciter {
  const Reciter({required this.id, required this.name, required this.baseUrl});

  final String id;
  final String name;
  final String baseUrl;

  /// كل قارئ له مجلد مستقل على الجهاز.
  String get folder => 'tilawa_$id';

  static const all = <Reciter>[
    Reciter(
      id: 'husary',
      name: 'محمود خليل الحصري (مرتّل)',
      baseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1/',
    ),
    Reciter(
      id: 'minshawi',
      name: 'محمد صديق المنشاوي (مرتّل)',
      baseUrl: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/',
    ),
  ];

  static Reciter byId(String id) =>
      all.firstWhere((r) => r.id == id, orElse: () => all.first);
}

/// تلاوة تعمل بدون إنترنت: التنزيل مرة واحدة، والتشغيل من الجهاز فقط.
class TilawaService extends ChangeNotifier {
  TilawaService._();

  static final TilawaService instance = TilawaService._();

  static const _kReciter = 'tilawa_reciter';

  final ja.AudioPlayer _player = ja.AudioPlayer();
  SharedPreferences? _prefs;
  Directory? _root;
  Timer? _ticker;

  Reciter _reciter = Reciter.all.first;
  int? _currentSurah;
  bool _playing = false;
  bool _preparing = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  int? _downloadingSurah;
  double _downloadProgress = 0;
  String? _lastError;

  Reciter get reciter => _reciter;
  int? get currentSurah => _currentSurah;
  bool get playing => _playing;
  bool get preparing => _preparing;
  Duration get position => _position;
  Duration get duration => _duration;
  int? get downloadingSurah => _downloadingSurah;
  double get downloadProgress => _downloadProgress;
  String? get lastError => _lastError;

  Future<void> init() async {
    if (_prefs != null) return;
    _prefs = await SharedPreferences.getInstance();
    _reciter = Reciter.byId(_prefs!.getString(_kReciter) ?? Reciter.all.first.id);
    _player.playerStateStream.listen((state) {
      if (state.processingState == ja.ProcessingState.completed) {
        _playing = false;
        _position = Duration.zero;
        notifyListeners();
      }
    });
  }

  Future<Directory> _dir() async {
    if (_root != null) return _root!;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/${_reciter.folder}');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    _root = dir;
    return dir;
  }

  Future<void> setReciter(String id) async {
    await init();
    if (_reciter.id == id) return;
    await stop();
    _reciter = Reciter.byId(id);
    _root = null;
    await _prefs!.setString(_kReciter, id);
    notifyListeners();
  }

  String _fileFor(Directory dir, int surah) =>
      '${dir.path}/${surah.toString().padLeft(3, '0')}.mp3';

  /// هل السورة متحمّلة على الجهاز؟
  Future<bool> isDownloaded(int surah) async {
    if (kIsWeb) return false;
    await init();
    try {
      final dir = await _dir();
      return File(_fileFor(dir, surah)).existsSync();
    } catch (_) {
      return false;
    }
  }

  /// حجم السورة على الجهاز (بايت)، أو null لو مش متحمّلة.
  Future<int?> downloadedSize(int surah) async {
    if (kIsWeb) return null;
    await init();
    try {
      final dir = await _dir();
      final file = File(_fileFor(dir, surah));
      if (!file.existsSync()) return null;
      return file.lengthSync();
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteDownload(int surah) async {
    await init();
    if (_currentSurah == surah) await stop();
    final dir = await _dir();
    final file = File(_fileFor(dir, surah));
    if (file.existsSync()) file.deleteSync();
    notifyListeners();
  }

  /// ينزّل السورة مرة واحدة (بيانات فقط، مفيش تشغيل من النت).
  Future<bool> download(int surah) async {
    if (kIsWeb) {
      _lastError = 'التنزيل والتشغيل متاحين على الأندرويد';
      notifyListeners();
      return false;
    }
    await init();
    if (_downloadingSurah != null) return false;
    _downloadingSurah = surah;
    _downloadProgress = 0;
    _lastError = null;
    notifyListeners();

    final dir = await _dir();
    final target = File(_fileFor(dir, surah));
    final temp = File('${target.path}.part');
    final url = '${_reciter.baseUrl}${surah.toString().padLeft(3, '0')}.mp3';

    try {
      final client = http.Client();
      final request = http.Request('GET', Uri.parse(url));
      request.headers['User-Agent'] = 'SakinahQuran/1.0';
      final response = await client.send(request);
      if (response.statusCode != 200) {
        _lastError = 'السيرفر رجّع ${response.statusCode}';
        return false;
      }
      final total = response.contentLength ?? 0;
      final sink = temp.openWrite();
      var received = 0;
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          _downloadProgress = received / total;
          notifyListeners();
        }
      }
      await sink.flush();
      await sink.close();
      client.close();
      if (target.existsSync()) target.deleteSync();
      temp.renameSync(target.path);
      _downloadProgress = 1;
      return true;
    } catch (e) {
      _lastError = 'التنزيل فشل · اتأكد من النت';
      debugPrint('tilawa download failed: $e');
      if (temp.existsSync()) {
        try {
          temp.deleteSync();
        } catch (_) {}
      }
      return false;
    } finally {
      _downloadingSurah = null;
      notifyListeners();
    }
  }

  /// يشغّل السورة من الملف الموجود على الجهاز فقط · مفيش أي طلب نت هنا.
  Future<bool> play(int surah, {String? surahName}) async {
    if (kIsWeb) {
      _lastError = 'التشغيل متاح على الأندرويد';
      notifyListeners();
      return false;
    }
    await init();
    final dir = await _dir();
    final file = File(_fileFor(dir, surah));
    if (!file.existsSync()) {
      _lastError = 'السورة مش متحمّلة';
      notifyListeners();
      return false;
    }
    _preparing = true;
    _lastError = null;
    notifyListeners();
    try {
      if (_currentSurah != surah) {
        await _player.stop();
        _position = Duration.zero;
        _duration = Duration.zero;
        _currentSurah = surah;
        await _player.setAudioSource(
          ja.AudioSource.file(
            file.path,
            tag: MediaItem(
              id: 'surah_$surah',
              title: 'سورة ${surahName ?? ''}'.trim(),
              artist: _reciter.name,
              album: 'سكينة · القرآن الكريم',
            ),
          ),
        );
        _duration = _player.duration ?? Duration.zero;
        final saved = _prefs?.getInt('tilawa_pos_${_reciter.id}_$surah') ?? 0;
        if (saved > 0) {
          await _player.seek(Duration(milliseconds: saved));
        }
      }
      await _player.play();
      _playing = true;
      _startTicker();
      return true;
    } catch (e) {
      _lastError = 'مش قادر يشغّل الملف';
      debugPrint('tilawa play failed: $e');
      return false;
    } finally {
      _preparing = false;
      notifyListeners();
    }
  }

  Future<void> pause() async {
    await _player.pause();
    _playing = false;
    _persistPosition();
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    _playing = false;
    _persistPosition();
    _ticker?.cancel();
    notifyListeners();
  }

  Future<void> seek(Duration to) async {
    await _player.seek(to);
    _position = to;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    var ticks = 0;
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _position = _player.position;
      _duration = _player.duration ?? _duration;
      ticks++;
      if (ticks % 10 == 0) _persistPosition();
      notifyListeners();
    });
  }

  void _persistPosition() {
    final surah = _currentSurah;
    if (surah == null) return;
    _prefs?.setInt(
      'tilawa_pos_${_reciter.id}_$surah',
      _position.inMilliseconds,
    );
  }

  Future<Duration?> savedPosition(int surah) async {
    await init();
    final ms = _prefs?.getInt('tilawa_pos_${_reciter.id}_$surah');
    if (ms == null || ms == 0) return null;
    return Duration(milliseconds: ms);
  }

  /// التلاوة (تنزيل وتشغيل من الجهاز) للأندرويد؛ الويب للعرض بس.
  static bool get supported => !kIsWeb;

  @override
  void dispose() {
    _ticker?.cancel();
    _player.dispose();
    super.dispose();
  }
}
