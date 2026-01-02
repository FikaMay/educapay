import 'package:drift/drift.dart';

// 1. Tabel Siswa
class Students extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nis => text().unique()();
  TextColumn get name => text()();
  IntColumn get grade => integer()(); // 10, 11, 12
  TextColumn get major => text().nullable()(); // IPA, IPS
  // 0: Active, 1: Graduated, 2: Moved/DroppedOut
  IntColumn get status => integer().withDefault(const Constant(0))(); 
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// 2. Tabel Master Kategori Tagihan
class PaymentCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()(); // "SPP Agustus", "Modul"
  RealColumn get defaultAmount => real()();
  // 0: Monthly, 1: Yearly, 2: OneTime
  IntColumn get categoryType => integer()(); 
  IntColumn get targetGrade => integer().nullable()(); // Null = Semua
}

// 3. Tabel Tagihan Siswa (Bill)
class StudentBills extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studentId => integer().references(Students, #id)();
  IntColumn get categoryId => integer().references(PaymentCategories, #id)();
  RealColumn get totalAmount => real()();
  RealColumn get paidAmount => real().withDefault(const Constant(0.0))();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

// 4. Tabel Transaksi (History Cicilan)
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get billId => integer().references(StudentBills, #id)();
  RealColumn get amount => real()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get transactionDate => dateTime().withDefault(currentDateAndTime)();
}

class Admins extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text().unique()(); // Username tidak boleh sama
  TextColumn get password => text()();
}