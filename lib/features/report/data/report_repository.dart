import 'package:drift/drift.dart';
import 'package:educapay/core/database/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/database.dart';
import '../../../core/database/tables.dart';

part 'report_repository.g.dart';

// --- DEFINISI CLASS MODEL DISINI AGAR DIKENALI ---
class TransactionReportItem {
  final int transactionId;
  final DateTime date;
  final double amount;
  final String studentName;
  final int studentGrade; // Kelas 10, 11, 12
  final String categoryName; // Contoh: "SPP", "Modul"

  TransactionReportItem({
    required this.transactionId,
    required this.date,
    required this.amount,
    required this.studentName,
    required this.studentGrade,
    required this.categoryName,
  });
}
// ------------------------------------------------

@riverpod
ReportRepository reportRepository(ReportRepositoryRef ref) {
  return ReportRepository(ref.watch(driftDatabaseProvider));
}

class ReportRepository {
  final AppDatabase _db;

  ReportRepository(this._db);

  /// Mengambil data laporan transaksi berdasarkan rentang tanggal.
  /// Melakukan Join: Transactions -> StudentBills -> (Students & PaymentCategories)
  Future<List<TransactionReportItem>> getReportByDateRange(
      DateTime start, DateTime end) async {
    
    // 1. Normalisasi Tanggal (Start: 00:00:00, End: 23:59:59)
    final startDate = DateTime(start.year, start.month, start.day, 0, 0, 0);
    final endDate = DateTime(end.year, end.month, end.day, 23, 59, 59);

    // 2. Query dengan Multiple Joins
    final query = _db.select(_db.transactions).join([
      // Join Transaksi ke Tagihan (Bill)
      innerJoin(
        _db.studentBills,
        _db.studentBills.id.equalsExp(_db.transactions.billId),
      ),
      // Join Tagihan ke Siswa (untuk dapat Nama Siswa & Kelas)
      innerJoin(
        _db.students,
        _db.students.id.equalsExp(_db.studentBills.studentId),
      ),
      // Join Tagihan ke Kategori (untuk dapat Nama Tagihan, misal: SPP)
      innerJoin(
        _db.paymentCategories,
        _db.paymentCategories.id.equalsExp(_db.studentBills.categoryId),
      ),
    ])
      // Filter berdasarkan tanggal transaksi
      ..where(_db.transactions.transactionDate.isBetweenValues(startDate, endDate))
      // Urutkan dari yang terbaru
      ..orderBy([OrderingTerm.desc(_db.transactions.transactionDate)]);

    // 3. Eksekusi Query
    final result = await query.get();

    // 4. Mapping hasil query Drift ke Model Custom kita
    return result.map((row) {
      final transaction = row.readTable(_db.transactions);
      final student = row.readTable(_db.students);
      final category = row.readTable(_db.paymentCategories);

      return TransactionReportItem(
        transactionId: transaction.id,
        date: transaction.transactionDate,
        amount: transaction.amount,
        studentName: student.name,
        studentGrade: student.grade,
        categoryName: category.name,
      );
    }).toList();
  }
}