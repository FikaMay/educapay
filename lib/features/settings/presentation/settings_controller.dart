import 'dart:io';
import 'package:drift/drift.dart' as drift;
import 'package:excel/excel.dart'; // Import package excel
import 'package:file_picker/file_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/database.dart';
import '../data/settings_repository.dart';

part 'settings_controller.g.dart';

@riverpod
class SettingsController extends _$SettingsController {
  @override
  FutureOr<void> build() {}

  /// Fungsi Kenaikan Kelas (Tetap sama)
  Future<void> promoteStudents() async {
    state = const AsyncLoading();
    final repo = ref.read(settingsRepositoryProvider);
    final result = await repo.promoteAllStudents();
    result.fold(
      (error) => state = AsyncError(error, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  /// Fungsi Import Excel (.xlsx)
  /// Format Excel: 
  /// Baris 1: Header (Diabaikan)
  /// Kolom A: NIS (Wajib unik)
  /// Kolom B: Nama
  /// Kolom C: Kelas (10, 11, atau 12)
  /// Kolom D: Jurusan
  Future<void> pickAndImportXlsx() async {
    state = const AsyncLoading();

    try {
      // 1. Pilih File .xlsx
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'], // Hanya izinkan Excel
      );

      if (result != null) {
        // 2. Baca File sebagai Bytes
        File file = File(result.files.single.path!);
        var bytes = file.readAsBytesSync();
        
        // 3. Decode Excel
        var excel = Excel.decodeBytes(bytes);

        List<StudentsCompanion> batchData = [];

        // Ambil Sheet pertama saja
        // (Biasanya sheet default bernama "Sheet1", tapi kita ambil index pertama biar aman)
        final table = excel.tables[excel.tables.keys.first];

        if (table != null) {
          // Loop baris (Mulai dari 1 untuk melewati Header)
          // maxRows adalah jumlah baris total
          for (int i = 1; i < table.maxRows; i++) {
            final row = table.rows[i];
            
            // Pastikan row tidak kosong dan punya minimal 2 kolom (NIS, Nama)
            if (row.isNotEmpty && row.length >= 2) {
              
              // Helper function untuk mengambil value cell sebagai String aman
              String getValue(int index) {
                if (index >= row.length) return '';
                final value = row[index]?.value;
                return value?.toString() ?? '';
              }

              // Ambil data per kolom
              String nis = getValue(0);       // Kolom A
              String nama = getValue(1);      // Kolom B
              String kelasStr = getValue(2);  // Kolom C
              String jurusan = getValue(3);   // Kolom D

              // Bersihkan format angka desimal jika ada (misal excel baca "10.0")
              if (kelasStr.endsWith('.0')) {
                kelasStr = kelasStr.replaceAll('.0', '');
              }
              if (nis.endsWith('.0')) {
                nis = nis.replaceAll('.0', '');
              }

              // Validasi sederhana: NIS dan Nama harus ada
              if (nis.isNotEmpty && nama.isNotEmpty) {
                batchData.add(StudentsCompanion(
                  nis: drift.Value(nis),
                  name: drift.Value(nama),
                  grade: drift.Value(int.tryParse(kelasStr) ?? 10),
                  major: drift.Value(jurusan),
                  status: const drift.Value(0), // Default Aktif
                ));
              }
            }
          }
        }

        // 4. Kirim ke Repository
        if (batchData.isNotEmpty) {
          final repo = ref.read(settingsRepositoryProvider);
          final importResult = await repo.importStudentsBatch(batchData);

          importResult.fold(
            (l) => throw l,
            (r) => null, // Berhasil
          );
        } else {
          throw 'Tidak ada data valid yang ditemukan di file Excel.';
        }
      }
      state = const AsyncData(null);
    } catch (e) {
      state = AsyncError(e.toString(), StackTrace.current);
    }
  }
}