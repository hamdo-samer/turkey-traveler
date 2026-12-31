import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
part 'database.g.dart';
class OfflinePacks extends Table {
  TextColumn get city => text()();
  TextColumn get payload => text()();
  DateTimeColumn get downloadedAt => dateTime()();
  @override
  Set<Column<Object>> get primaryKey => {city};
}
@DriftDatabase(tables: [OfflinePacks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'turkey_traveler_offline'));
  @override
  int get schemaVersion => 1;
  Future<void> saveCityPack(String city, Map<String, dynamic> payload) async {
    await into(offlinePacks).insertOnConflictUpdate(OfflinePacksCompanion.insert(city: city, payload: jsonEncode(payload), downloadedAt: DateTime.now()));
  }
  Future<Map<String, dynamic>?> readCityPack(String city) async {
    final row = await (select(offlinePacks)..where((t) => t.city.equals(city))).getSingleOrNull();
    return row == null ? null : jsonDecode(row.payload) as Map<String, dynamic>;
  }
  Future<List<OfflinePack>> allCityPacks() => select(offlinePacks).get();
}
