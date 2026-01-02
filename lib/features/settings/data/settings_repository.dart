import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/tables.dart'; // Import tables Anda

part 'settings_repository.g.dart';



@riverpod
SettingsRepository settingsRepository(SettingsRepositoryRef ref) {
  return SettingsRepository(ref.watch(driftDatabaseProvider));
}

class SettingsRepository {
  final AppDatabase _db;

  SettingsRepository(this._db);

  /// Proses Kenaikan Kelas (Batch Update)
  /// Urutan eksekusi PENTING agar siswa tidak melompat 2 kelas sekaligus.
  Future<Either<String, Unit>> promoteAllStudents() async {
    try {
      await _db.transaction(() async {
        // 1. Kelas 12 -> Lulus (Status 1)
        await (_db.update(_db.students)
              ..where((tbl) => tbl.grade.equals(12) & tbl.status.equals(0)))
            .write(const StudentsCompanion(
          status: Value(1), // Set jadi Lulus
        ));

        // 2. Kelas 11 -> Naik ke 12
        // Kita gunakan custom update query agar lebih efisien daripada loop satu per satu
        // "UPDATE students SET grade = 12 WHERE grade = 11 AND status = 0"
        await (_db.customStatement(
          'UPDATE students SET grade = 12 WHERE grade = 11 AND status = 0'
        ));

        // 3. Kelas 10 -> Naik ke 11
        await (_db.customStatement(
          'UPDATE students SET grade = 11 WHERE grade = 10 AND status = 0'
        ));
      });

      return const Right(unit);
    } catch (e) {
      return Left('Gagal memproses kenaikan kelas: $e');
    }
  }

  /// Import Data Siswa (Batch Insert)
  Future<Either<String, int>> importStudentsBatch(List<StudentsCompanion> listSiswa) async {
    try {
      if (listSiswa.isEmpty) return const Right(0);

      await _db.batch((batch) {
        // Mode insertOnConflictUpdate: Jika NIS sama, data akan diupdate (opsional)
        // atau insert biasa. Di sini kita pakai insertAll.
        batch.insertAll(_db.students, listSiswa, mode: InsertMode.insertOrIgnore);
      });

      return Right(listSiswa.length);
    } catch (e) {
      return Left('Database Error: $e');
    }
  }
}