import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

class AdhkarRepository {
  static Future<AdhkarData> load() async {
    final raw = await rootBundle.loadString('assets/data/adhkar.json');
    return AdhkarData.fromJsonString(raw);
  }
}

class AsmaRepository {
  static Future<AsmaData> load() async {
    final raw = await rootBundle.loadString('assets/data/asma.json');
    return AsmaData.fromJsonString(raw);
  }
}
