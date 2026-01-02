import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';

part 'database.g.dart'; // File ini akan digenerate otomatis

@DriftDatabase(tables: [
  Students, 
  PaymentCategories, 
  StudentBills, 
  Transactions,
  Admins, // <--- TAMBAHAN 1: Jangan lupa daftarkan tabel Admins disini
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2; // <--- TAMBAHAN 2: Naikkan versi jadi 2

  // <--- TAMBAHAN 3: Logika Migrasi & Data Awal (Seeding)
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      // 1. Buat semua tabel
      await m.createAll();
      
      // 2. Masukkan data Admin Default saat pertama kali install
      await into(admins).insert(
        AdminsCompanion.insert(
          username: 'admin',
          password: 'admin', // Password default
        ),
      );
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        // Jika update dari versi 1 ke 2, buat tabel admins
        await m.createTable(admins);
        
        // Masukkan admin default juga agar user lama bisa login
        await into(admins).insert(
          AdminsCompanion.insert(
            username: 'admin',
            password: 'admin',
          ),
        );
      }
    },
  );
}
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'sekolah_db.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}