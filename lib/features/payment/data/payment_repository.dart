import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/database/database_provider.dart';  // Pastikan sudah diimport
import 'package:dartz/dartz.dart';


part 'payment_repository.g.dart';

// ---------------------- DTO / MODEL JOIN ----------------------
class BillWithCategory {
  final StudentBill bill;
  final PaymentCategory category;

  BillWithCategory({
    required this.bill,
    required this.category,
  });
}

class TransactionWithDetails {
  final Transaction transaction;
  final PaymentCategory category;

  TransactionWithDetails({
    required this.transaction,
    required this.category,
  });
}

class TransactionGlobalModel {
  final Transaction transaction;
  final PaymentCategory category;
  final Student student;

  TransactionGlobalModel({
    required this.transaction,
    required this.category,
    required this.student,
  });
}

// ---------------------- REPOSITORY ----------------------
class PaymentRepository {
  final AppDatabase _db;

  PaymentRepository(this._db);

  // =====================================================
  // 1. Watch Semua Kategori Tagihan
  // =====================================================
  Stream<List<PaymentCategory>> watchAllCategories() {
    return _db.select(_db.paymentCategories).watch();
  }

  // =====================================================
  // 2. Tambah Kategori + Generate Tagihan Untuk Siswa
  // =====================================================
  Future<void> addCategoryAndGenerateBills({
    required String name,
    required double amount,
    required int type,
    required int? targetGrade,
  }) async {
    return _db.transaction(() async {
      final categoryId = await _db.into(_db.paymentCategories).insert(
            PaymentCategoriesCompanion.insert(
              name: name,
              defaultAmount: amount,
              categoryType: type,
              targetGrade: Value(targetGrade),
            ),
          );

      final studentQuery = _db.select(_db.students);

      if (targetGrade != null) {
        studentQuery.where((tbl) => tbl.grade.equals(targetGrade));
      }

      studentQuery.where((tbl) => tbl.status.equals(0));

      final students = await studentQuery.get();

      if (students.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.studentBills,
            students.map(
              (s) => StudentBillsCompanion.insert(
                studentId: s.id,
                categoryId: categoryId,
                totalAmount: amount,
                paidAmount: const Value(0),
                isPaid: const Value(false),
              ),
            ),
          );
        });
      }
    });
  }

  // =====================================================
  // 3. Watch Tagihan Per Siswa
  // =====================================================
  Stream<List<BillWithCategory>> watchBillsByStudent(int studentId) {
    final joinQuery = _db.select(_db.studentBills).join([
      innerJoin(
        _db.paymentCategories,
        _db.paymentCategories.id.equalsExp(_db.studentBills.categoryId),
      ),
    ]);

    joinQuery.where(_db.studentBills.studentId.equals(studentId));

    joinQuery.orderBy([
      OrderingTerm(
        expression: _db.studentBills.isPaid,
        mode: OrderingMode.asc,
      ),
    ]);

    return joinQuery.watch().map((rows) {
      return rows
          .map(
            (row) => BillWithCategory(
              bill: row.readTable(_db.studentBills),
              category: row.readTable(_db.paymentCategories),
            ),
          )
          .toList();
    });
  }

  // =====================================================
  // 4. Pembayaran Tagihan (Return: String? untuk error)
  // =====================================================
  Future<String?> payBill({
    required int billId,
    required double amount,
    String? note,
  }) async {
    return _db.transaction<String?>(() async {
      try {
        final bill = await (_db.select(_db.studentBills)
              ..where((tbl) => tbl.id.equals(billId)))
            .getSingle();

        final sisa = bill.totalAmount - bill.paidAmount;

        if (amount > sisa) {
          return "Pembayaran melebihi sisa tagihan (${CurrencyFormatter.format(sisa)})";
        }

        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                billId: billId,
                amount: amount,
                note: Value(note),
                transactionDate: Value(DateTime.now()),
              ),
            );

        final newPaid = bill.paidAmount + amount;
        final isLunas = newPaid >= bill.totalAmount;

        await (_db.update(_db.studentBills)
              ..where((tbl) => tbl.id.equals(billId)))
            .write(
          StudentBillsCompanion(
            paidAmount: Value(newPaid),
            isPaid: Value(isLunas),
          ),
        );

        return null; // berarti sukses
      } catch (e) {
        return "Gagal memproses pembayaran: $e";
      }
    });
  }

  // =====================================================
  // 5. Watch Total Pemasukan Hari Ini
  // =====================================================
  Stream<double> watchTodayIncome() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    final query = _db.select(_db.transactions)
      ..where((tbl) => tbl.transactionDate.isBiggerOrEqualValue(start))
      ..where((tbl) => tbl.transactionDate.isSmallerThanValue(end));

    return query.watch().map(
          (rows) => rows.fold(0.0, (sum, trx) => sum + trx.amount),
        );
  }

  // =====================================================
  // 6. Future Total Pemasukan Hari Ini
  // =====================================================
  Future<double> getTodayIncome() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    final query = _db.select(_db.transactions)
      ..where((tbl) => tbl.transactionDate.isBiggerOrEqualValue(start))
      ..where((tbl) => tbl.transactionDate.isSmallerThanValue(end));

    final rows = await query.get();

    double total = 0.0;
    for (final trx in rows) {
      total += trx.amount;
    }

    return total;
  }

  // =====================================================
  // 7. Riwayat Transaksi Per Siswa
  // =====================================================
  Stream<List<TransactionWithDetails>> watchTransactionsByStudent(int studentId) {
    final q = _db.select(_db.transactions).join([
      innerJoin(_db.studentBills, _db.studentBills.id.equalsExp(_db.transactions.billId)),
      innerJoin(_db.paymentCategories,
          _db.paymentCategories.id.equalsExp(_db.studentBills.categoryId)),
    ]);

    q.where(_db.studentBills.studentId.equals(studentId));

    q.orderBy([
      OrderingTerm(expression: _db.transactions.transactionDate, mode: OrderingMode.desc),
    ]);

    return q.watch().map((rows) {
      return rows
          .map(
            (row) => TransactionWithDetails(
              transaction: row.readTable(_db.transactions),
              category: row.readTable(_db.paymentCategories),
            ),
          )
          .toList();
    });
  }

  // =====================================================
  // 8. Semua Transaksi (JOIN + Student)
  // =====================================================
  Stream<List<TransactionGlobalModel>> watchAllTransactions() {
    final q = _db.select(_db.transactions).join([
      innerJoin(_db.studentBills, _db.studentBills.id.equalsExp(_db.transactions.billId)),
      innerJoin(_db.paymentCategories,
          _db.paymentCategories.id.equalsExp(_db.studentBills.categoryId)),
      innerJoin(_db.students, _db.students.id.equalsExp(_db.studentBills.studentId)),
    ]);

    q.orderBy([
      OrderingTerm(expression: _db.transactions.transactionDate, mode: OrderingMode.desc),
    ]);

    return q.watch().map((rows) {
      return rows
          .map(
            (row) => TransactionGlobalModel(
              transaction: row.readTable(_db.transactions),
              category: row.readTable(_db.paymentCategories),
              student: row.readTable(_db.students),
            ),
          )
          .toList();
    });
  }
  // =====================================================
// 9. Tambah Tagihan Manual Ke Siswa
// =====================================================
Future<String?> addBillToStudent({
  required int studentId,
  required int categoryId,
  required double customAmount,
}) async {
  try {
    await _db.into(_db.studentBills).insert(
          StudentBillsCompanion.insert(
            studentId: studentId,
            categoryId: categoryId,
            totalAmount: customAmount,
            paidAmount: const Value(0),
            isPaid: const Value(false),
          ),
        );

    return null; // sukses
  } catch (e) {
    return "Gagal menambahkan tagihan: $e";
  }
}
Future<String?> deleteBill(int billId) async {
  try {
    await _db.transaction(() async {
      // Hapus transaksi yang terkait dulu
      await (_db.delete(_db.transactions)
            ..where((tbl) => tbl.billId.equals(billId)))
          .go();

      // Hapus bill
      await (_db.delete(_db.studentBills)
            ..where((tbl) => tbl.id.equals(billId)))
          .go();
    });

    return null; // sukses
  } catch (e) {
    return "Gagal menghapus tagihan: $e";
  }
}
// 10. EDIT Kategori Tagihan
  Future<bool> updateCategory({
    required int id,
    required String newName,
    required double newAmount,
  }) async {
    return _db.update(_db.paymentCategories).replace(
          PaymentCategoriesCompanion(
            id: Value(id),
            name: Value(newName),
            defaultAmount: Value(newAmount),
            // Type & TargetGrade biasanya tidak diedit krn kompleks, 
            // tapi kalau mau diedit logic-nya harus ambil data lama dulu.
            // Untuk simpelnya, kita anggap user cuma edit Nama & Nominal.
            categoryType: const Value(0), // Default (perlu logic fetch kalau mau persis)
            targetGrade: const Value(null), // Default
          ),
        );
  }

  // Karena method replace di atas akan menimpa semua kolom dengan null/default jika tidak diisi,
  // Lebih aman kita pakai update statement spesifik:
  Future<bool> editCategory(int id, String name, double amount) async {
    final count = await (_db.update(_db.paymentCategories)
      ..where((tbl) => tbl.id.equals(id)))
      .write(PaymentCategoriesCompanion(
        name: Value(name),
        defaultAmount: Value(amount),
      ));
    return count > 0;
  }

  // 11. HAPUS Kategori Tagihan (Safe Delete)
  Future<Either<String, bool>> deleteCategory(int id) async {
    // Cek apakah kategori ini sudah dipakai di tabel StudentBills?
    final usageCount = await (_db.select(_db.studentBills)
      ..where((tbl) => tbl.categoryId.equals(id)))
      .get()
      .then((rows) => rows.length);

    if (usageCount > 0) {
      return Left("Gagal Hapus: Kategori ini sedang digunakan oleh $usageCount tagihan siswa. Hapus dulu tagihan di siswa terkait.");
    }

    await (_db.delete(_db.paymentCategories)..where((tbl) => tbl.id.equals(id))).go();
    return const Right(true);
  }
}

// ---------------------- RIVERPOD PROVIDERS ----------------------
@riverpod
PaymentRepository paymentRepository(PaymentRepositoryRef ref) {
  return PaymentRepository(ref.watch(driftDatabaseProvider)
);
}

@riverpod
Stream<List<PaymentCategory>> allCategories(AllCategoriesRef ref) {
  return ref.watch(paymentRepositoryProvider).watchAllCategories();
}

@riverpod
Stream<List<BillWithCategory>> studentBills(StudentBillsRef ref, int studentId) {
  return ref.watch(paymentRepositoryProvider).watchBillsByStudent(studentId);
}

@riverpod
Stream<double> todayIncome(TodayIncomeRef ref) {
  return ref.watch(paymentRepositoryProvider).watchTodayIncome();
}

@riverpod
Stream<List<TransactionWithDetails>> studentTransactions(StudentTransactionsRef ref, int studentId) {
  return ref.watch(paymentRepositoryProvider).watchTransactionsByStudent(studentId);
}

@riverpod
Stream<List<TransactionGlobalModel>> allTransactions(AllTransactionsRef ref) {
  return ref.watch(paymentRepositoryProvider).watchAllTransactions();
}
