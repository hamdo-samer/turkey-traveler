import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database.dart';
final offlineDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
