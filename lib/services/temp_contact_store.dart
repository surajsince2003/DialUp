import 'dart:convert';
import 'package:get_storage/get_storage.dart';

class TempContact {
  final String name;
  final String number;
  final DateTime createdAt;
  final DateTime expiresAt;

  TempContact({
    required this.name,
    required this.number,
    required this.createdAt,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  Duration get timeLeft => expiresAt.difference(DateTime.now());

  Map<String, dynamic> toJson() => {
    'name': name,
    'number': number,
    'createdAt': createdAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
  };

  factory TempContact.fromJson(Map<String, dynamic> map) => TempContact(
    name: map['name'] ?? 'Unknown',
    number: map['number'] ?? '',
    createdAt: DateTime.parse(map['createdAt']),
    expiresAt: DateTime.parse(map['expiresAt']),
  );
}

class TempContactStore {
  static const _key = 'tempContactsV2';
  static final _box = GetStorage();

  static Future<void> init() async {
    await GetStorage.init();
    await migrateIfNeeded();
    await purgeExpired();
  }

  /// Migrate old SharedPreferences StringList("tempContacts") format: "name|number"
  static Future<void> migrateIfNeeded() async {
    // no-op if already present
    if (_box.hasData(_key)) return;
    // look for legacy key moved into get_storage earlier (optional)
    final legacy = _box.read<List>('tempContacts') ?? [];
    if (legacy.isEmpty) return;

    final now = DateTime.now();
    final twoDays = now.add(const Duration(days: 2));

    final list = legacy.map((e) {
      final parts = (e is String ? e.split('|') : <String>[]) ;
      final name = parts.isNotEmpty ? parts[0] : 'Unknown';
      final num  = parts.length > 1 ? parts[1] : '';
      return TempContact(
        name: name,
        number: num,
        createdAt: now,
        expiresAt: twoDays,
      );
    }).toList();

    await _saveAll(list);
  }

  static List<TempContact> _readAll() {
    final raw = _box.read<List>(_key) ?? [];
    return raw
        .whereType<String>()
        .map((s) => jsonDecode(s))
        .map<TempContact>((m) => TempContact.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  static Future<void> _saveAll(List<TempContact> items) async {
    final raw = items.map((e) => jsonEncode(e.toJson())).toList();
    await _box.write(_key, raw);
  }

  static Future<void> add({required String name, required String number, required Duration ttl}) async {
    final list = _readAll();
    final now = DateTime.now();
    list.add(TempContact(
      name: name.isEmpty ? 'Unknown' : name.trim(),
      number: number.trim(),
      createdAt: now,
      expiresAt: now.add(ttl),
    ));
    await _saveAll(list);
  }

  static Future<void> remove(String number) async {
    final list = _readAll()..removeWhere((e) => e.number == number);
    await _saveAll(list);
  }

  static Future<void> extend(String number, Duration extra) async {
    final list = _readAll().map((e) {
      if (e.number == number) {
        final newExpiry = e.expiresAt.isAfter(DateTime.now())
            ? e.expiresAt.add(extra)
            : DateTime.now().add(extra);
        return TempContact(
          name: e.name,
          number: e.number,
          createdAt: e.createdAt,
          expiresAt: newExpiry,
        );
      }
      return e;
    }).toList();
    await _saveAll(list);
  }

  static List<TempContact> all({bool includeExpired = false}) {
    final list = _readAll();
    return includeExpired ? list : list.where((e) => !e.isExpired).toList()
      ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
  }

  static Future<void> purgeExpired() async {
    final list = _readAll().where((e) => !e.isExpired).toList();
    await _saveAll(list);
  }
}
