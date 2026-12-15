import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef BarisMentah = Map<String, Object?>;

/// Kontrak Service penyimpanan lokal (stateless, hanya data mentah).
abstract interface class ServiceInventaris {
  Future<List<BarisMentah>> bacaDaftar(String kunci);
  Future<void> tulisDaftar(String kunci, List<BarisMentah> daftar);
}

/// Implementasi Service menggunakan SharedPreferences.
class ServiceSharedPreferences implements ServiceInventaris {
  const ServiceSharedPreferences();

  @override
  Future<List<BarisMentah>> bacaDaftar(String kunci) async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(kunci);

    if (rawJson == null || rawJson.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((item) => Map<String, Object?>.from(item as Map))
        .toList();
  }

  @override
  Future<void> tulisDaftar(String kunci, List<BarisMentah> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    final encodedJson = jsonEncode(daftar);
    await prefs.setString(kunci, encodedJson);
  }
}
