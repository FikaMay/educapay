import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Sesuaikan import ini dengan lokasi file database Anda
import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';

part 'auth_repository.g.dart';

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  // Mengambil instance database dari provider global
  final db = ref.watch(driftDatabaseProvider);
  return AuthRepository(db);
}

class AuthRepository {
  final AppDatabase _db;

  AuthRepository(this._db);

  /// Fungsi Login
  /// Mengembalikan data User (Admin) jika sukses, atau melempar Exception jika gagal.
  Future<void> login(String username, String password) async {
    // 1. Cari user berdasarkan username
    final admin = await (_db.select(_db.admins)
          ..where((tbl) => tbl.username.equals(username)))
        .getSingleOrNull();

    // 2. Jika user tidak ditemukan
    if (admin == null) {
      throw Exception('Username tidak ditemukan.');
    }

    // 3. Cek apakah password cocok
    // Catatan: Untuk aplikasi produksi, disarankan menggunakan hashing (seperti bcrypt)
    if (admin.password != password) {
      throw Exception('Password salah.');
    }

    // Login Sukses
    // (Opsional: Di sini Anda bisa menyimpan status login ke SharedPreferences 
    // agar user tetap login saat aplikasi ditutup)
  }

  /// Fungsi Register
  /// Mendaftarkan admin baru ke database.
  Future<void> register(String username, String password) async {
    // 1. Validasi input sederhana
    if (username.isEmpty || password.isEmpty) {
      throw Exception('Username dan password tidak boleh kosong.');
    }

    // 2. Cek apakah username sudah dipakai
    final existingUser = await (_db.select(_db.admins)
          ..where((tbl) => tbl.username.equals(username)))
        .getSingleOrNull();

    if (existingUser != null) {
      throw Exception('Username "$username" sudah digunakan. Silakan pilih yang lain.');
    }

    // 3. Masukkan data admin baru
    // Menggunakan AdminsCompanion untuk insert data
    await _db.into(_db.admins).insert(
          AdminsCompanion.insert(
            username: username,
            password: password,
          ),
        );
  }
}