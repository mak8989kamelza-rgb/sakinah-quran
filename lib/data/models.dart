import 'dart:convert';

/// نموذج سورة من نص القرآن المدمج.
class Surah {
  Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.revelation,
    required this.ayahs,
  });

  final int number;
  final String name;
  final String englishName;
  final String revelation; // مكية / مدنية
  final List<String> ayahs;

  int get ayahCount => ayahs.length;

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: json['n'] as int,
      name: json['name'] as String,
      englishName: (json['en'] ?? '') as String,
      revelation: (json['rev'] ?? '') as String,
      ayahs: (json['ayahs'] as List).cast<String>(),
    );
  }
}

class QuranData {
  QuranData({required this.source, required this.surahs});

  final String source;
  final List<Surah> surahs;

  factory QuranData.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final list = (map['surahs'] as List)
        .map((e) => Surah.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return QuranData(source: (map['source'] ?? '') as String, surahs: list);
  }
}

/// موضع قراءة محفوظ.
class ReadingPosition {
  const ReadingPosition({required this.surah, required this.ayah});

  final int surah; // 1..114
  final int ayah; // 1..ayahCount

  Map<String, dynamic> toJson() => {'surah': surah, 'ayah': ayah};

  static ReadingPosition? fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ReadingPosition(
        surah: map['surah'] as int,
        ayah: map['ayah'] as int,
      );
    } catch (_) {
      return null;
    }
  }

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is ReadingPosition && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);
}

/// نتيجة بحث في المصحف.
class SearchHit {
  const SearchHit({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.text,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String text;
}

/// ذكر واحد داخل قسم.
class Dhikr {
  const Dhikr({required this.id, required this.text, required this.count});

  final String id;
  final String text;
  final int count;
}

class DhikrCategory {
  const DhikrCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.items,
  });

  final String id;
  final String title;
  final String icon;
  final List<Dhikr> items;
}

class AdhkarData {
  const AdhkarData({required this.source, required this.categories});

  final String source;
  final List<DhikrCategory> categories;

  factory AdhkarData.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final cats = (map['categories'] as List).map((e) {
      final c = e as Map<String, dynamic>;
      return DhikrCategory(
        id: c['id'] as String,
        title: c['title'] as String,
        icon: (c['icon'] ?? 'beads') as String,
        items: (c['items'] as List).map((i) {
          final m = i as Map<String, dynamic>;
          return Dhikr(
            id: m['id'] as String,
            text: m['text'] as String,
            count: (m['count'] ?? 1) as int,
          );
        }).toList(growable: false),
      );
    }).toList(growable: false);
    return AdhkarData(source: (map['source'] ?? '') as String, categories: cats);
  }
}

class AsmaName {
  const AsmaName({required this.number, required this.name});

  final int number;
  final String name;
}

class AsmaData {
  const AsmaData({required this.source, required this.names});

  final String source;
  final List<AsmaName> names;

  factory AsmaData.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final names = (map['names'] as List).map((e) {
      final m = e as Map<String, dynamic>;
      return AsmaName(number: m['n'] as int, name: m['name'] as String);
    }).toList(growable: false);
    return AsmaData(source: (map['source'] ?? '') as String, names: names);
  }
}
