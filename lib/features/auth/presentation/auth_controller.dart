import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/auth_repository.dart';

part 'auth_controller.g.dart';

@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() {
    // State awal adalah null (idle/diam), artinya belum ada proses login/register
    return null;
  }

  /// Fungsi untuk Login
  Future<void> login({required String username, required String password}) async {
    // 1. Ubah state menjadi Loading agar UI menampilkan spinner
    state = const AsyncLoading();

    try {
      // 2. Panggil fungsi login dari repository
      final repository = ref.read(authRepositoryProvider);
      await repository.login(username, password);

      // 3. Jika berhasil, set state menjadi Data (Success)
      state = const AsyncData(null);
    } catch (e, stackTrace) {
      // 4. Jika gagal, set state menjadi Error agar UI menampilkan SnackBar error
      state = AsyncError(e, stackTrace);
    }
  }

  /// Fungsi untuk Register (Daftar Akun)
  Future<void> register({required String username, required String password}) async {
    // 1. Ubah state menjadi Loading
    state = const AsyncLoading();

    try {
      // 2. Panggil fungsi register dari repository
      final repository = ref.read(authRepositoryProvider);
      await repository.register(username, password);

      // 3. Jika berhasil, set state menjadi Data (Success)
      state = const AsyncData(null);
    } catch (e, stackTrace) {
      // 4. Jika gagal (misal username sudah ada), set state menjadi Error
      state = AsyncError(e, stackTrace);
    }
  }
}