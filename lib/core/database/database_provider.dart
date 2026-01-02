import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:educapay/core/database/database.dart'; // 💡 Ganti sesuai nama project kamu

final driftDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});
