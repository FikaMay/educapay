import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/database.dart';
import '../../../main.dart'; // Import databaseProvider

part 'student_repository.g.dart';

class StudentRepository {
  final AppDatabase _db;

  StudentRepository(this._db);

  // 1. Ambil Siswa Berdasarkan Kelas (Stream agar realtime update)
  Stream<List<Student>> watchStudentsByGrade(int grade) {
    return (_db.select(_db.students)
          ..where((tbl) => tbl.grade.equals(grade))
          ..where((tbl) => tbl.status.equals(0)) // Hanya yang aktif
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.name)]))
        .watch();
  }
  // Tambahkan fungsi ini di StudentRepository
  Future<void> deleteStudent(int id) async {
    // Menghapus data siswa dari tabel students
    // Karena kita pakai Drift, jika Anda sudah set ON DELETE CASCADE di database, 
    // maka tagihan dan transaksi otomatis terhapus.
    // Jika belum, sebaiknya hapus manual related data atau cukup hapus studentnya saja
    // dan biarkan database menangani sisanya.
    
    await (_db.delete(_db.students)..where((tbl) => tbl.id.equals(id))).go();
  }

  // 2. Tambah Siswa Baru (Pakai Either untuk Error Handling)
  Future<Either<String, int>> addStudent({
    required String name,
    required String nis,
    required int grade,
    String? major,
  }) async {
    try {
      final id = await _db.into(_db.students).insert(
            StudentsCompanion.insert(
              name: name,
              nis: nis,
              grade: grade,
              major: Value(major),
              status: const Value(0),
            ),
          );
      return Right(id);
    } catch (e) {
      // Drift akan throw error jika NIS duplikat (karena unique)
      return Left('Gagal menambah siswa. NIS mungkin sudah terdaftar.\nError: $e');
    }
  }
}

// Provider untuk Repository
@riverpod
StudentRepository studentRepository(StudentRepositoryRef ref) {
  final db = ref.watch(databaseProvider);
  return StudentRepository(db);
}

// Provider untuk Stream Data Siswa (Dipanggil di UI)
@riverpod
Stream<List<Student>> studentsByGrade(StudentsByGradeRef ref, int grade) {
  final repo = ref.watch(studentRepositoryProvider);
  return repo.watchStudentsByGrade(grade);
}