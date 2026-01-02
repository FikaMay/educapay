import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart'; // Pastikan import GoRouter ada
import 'package:intl/intl.dart';

import '../../../core/constants/colors.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../payment/data/payment_repository.dart';
import '../../payment/presentation/payment_bottom_sheet.dart';

// Import Repository Siswa (Pastikan path-nya sesuai project Anda)
import '../data/student_repository.dart'; 

class StudentDetailScreen extends ConsumerWidget {
  final Student student;

  const StudentDetailScreen({super.key, required this.student});

  // --- LOGIC: KONFIRMASI HAPUS SISWA ---
  void _confirmDeleteStudent(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Siswa?"),
        content: Text(
            "Anda yakin ingin menghapus data siswa ${student.name}?\n\n"
            "PERINGATAN: Semua data tagihan dan riwayat pembayaran siswa ini juga akan terhapus permanen."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), // Tutup dialog
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              // 1. Tutup Dialog Konfirmasi
              Navigator.pop(ctx);

              // 2. Panggil Repository untuk Hapus
              await ref.read(studentRepositoryProvider).deleteStudent(student.id);

              // 3. Tampilkan Pesan Sukses
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data siswa berhasil dihapus")),
                );
                
                // 4. Kembali ke Halaman List Siswa
                context.pop(); 
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(studentBillsProvider(student.id));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text("Detail Keuangan Siswa"),
          elevation: 0,
          actions: [
            // --- TOMBOL HAPUS SISWA (BARU DITAMBAHKAN) ---
            IconButton(
              icon: const Icon(Icons.delete_forever),
              tooltip: "Hapus Siswa",
              onPressed: () => _confirmDeleteStudent(context, ref),
            ),
          ],
        ),
        body: billsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text("Error: $err")),
          data: (bills) {
            
            // Logika hitung sisa & total
            double totalHarusDibayar = 0; 
            double totalSudahMasuk = 0;   

            for (var item in bills) {
              double sisaItem = item.bill.totalAmount - item.bill.paidAmount;
              totalHarusDibayar += sisaItem;
              totalSudahMasuk += item.bill.paidAmount;
            }

            return Column(
              children: [
                _buildHeaderSummary(context, totalHarusDibayar, totalSudahMasuk),

                Container(
                  color: Colors.white,
                  child: const TabBar(
                    labelColor: AppColors.primary,
                    indicatorColor: AppColors.primary,
                    unselectedLabelColor: Colors.grey,
                    tabs: [
                      Tab(text: "Daftar Tagihan"),
                      Tab(text: "Riwayat Pembayaran"),
                    ],
                  ),
                ),

                Expanded(
                  child: TabBarView(
                    children: [
                      _BillsTab(bills: bills),
                      _HistoryTab(studentId: student.id),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddBillDialog(context, ref),
          label: const Text("Tambah Tagihan"),
          icon: const Icon(Icons.add_card),
          backgroundColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildHeaderSummary(BuildContext context, double sisaTagihan, double uangMasuk) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Text(student.name.substring(0,1), style: const TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Kelas ${student.grade} • NIS: ${student.nis}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.assignment_late_outlined, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            "Total Tagihan (Sisa)", 
                            style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        CurrencyFormatter.format(sisaTagihan),
                        style: const TextStyle(
                          color: AppColors.error, 
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        sisaTagihan == 0 
                            ? "Tidak ada tanggungan" 
                            : "Harus dibayarkan siswa",
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                
                Container(width: 1, height: 50, color: Colors.grey.shade300),
                const SizedBox(width: 20),

                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Sudah Masuk", style: TextStyle(color: Colors.grey, fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(uangMasuk),
                        style: const TextStyle(
                          color: AppColors.success, 
                          fontWeight: FontWeight.bold,
                          fontSize: 16
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddBillDialog(BuildContext context, WidgetRef ref) {
    final amountCtrl = TextEditingController();
    PaymentCategory? selectedCategory;

    showDialog(
      context: context,
      builder: (ctx) => Consumer(
        builder: (_, ref, __) {
          final categoriesAsync = ref.watch(allCategoriesProvider);

          return AlertDialog(
            title: const Text("Tambah Tagihan Manual"),
            content: categoriesAsync.when(
              loading: () => const SizedBox(
                height: 50,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Text("Gagal load kategori: $err"),
              data: (categories) {
                if (categories.isEmpty) {
                  return const Text("Belum ada Master Tagihan. Tambahkan di menu Jenis Tagihan.");
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<PaymentCategory>(
                      decoration: const InputDecoration(labelText: "Pilih Jenis Tagihan"),
                      items: categories
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c.name),
                              ))
                          .toList(),
                      onChanged: (val) {
                        selectedCategory = val;
                        if (val != null) {
                          amountCtrl.text = val.defaultAmount.toInt().toString();
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Nominal Tagihan (Rp)",
                        helperText: "Bisa diubah sesuai kondisi siswa",
                      ),
                    ),
                  ],
                );
              },
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(amountCtrl.text) ?? 0;
                  if (selectedCategory != null && amount > 0) {
                    ref.read(paymentRepositoryProvider).addBillToStudent(
                          studentId: student.id,
                          categoryId: selectedCategory!.id,
                          customAmount: amount,
                        );
                    Navigator.pop(ctx);
                  }
                },
                child: const Text("Simpan"),
              ),
            ],
          );
        },
      ),
    );
  }
}

// -------------------------------------------------------------
// BAGIAN TAB SAMA SEPERTI SEBELUMNYA (TIDAK PERLU DIUBAH)
// SAYA SERTAKAN KEMBALI AGAR KODE TETAP UTUH
// -------------------------------------------------------------

class _BillsTab extends ConsumerWidget {
  final List<BillWithCategory> bills;
  const _BillsTab({super.key, required this.bills});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeBills = bills.where((item) => !item.bill.isPaid).toList();
    final finishedBills = bills.where((item) => item.bill.isPaid).toList();

    if (bills.isEmpty) {
      return const Center(child: Text("Tidak ada tagihan data."));
    }

    return ListView(
      padding: const EdgeInsets.all(16) + const EdgeInsets.only(bottom: 80),
      children: [
        if (activeBills.isEmpty && finishedBills.isNotEmpty)
          _buildAllPaidState() 
        else
          ...activeBills.map((item) => _buildBillCard(context, ref, item)),

        if (finishedBills.isNotEmpty) ...[
          const SizedBox(height: 24),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text(
                "Tagihan Lunas (${finishedBills.length})",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              leading: Icon(Icons.check_circle_outline, color: Colors.grey.shade400),
              children: finishedBills.map((item) => _buildBillCard(context, ref, item)).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAllPaidState() {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.verified_user, size: 64, color: AppColors.success.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            "Semua Tagihan Lunas! 🎉",
            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.success),
          ),
        ],
      ),
    );
  }

  Widget _buildBillCard(BuildContext context, WidgetRef ref, BillWithCategory item) {
    final sisa = item.bill.totalAmount - item.bill.paidAmount;
    final isLunas = item.bill.isPaid;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: isLunas ? 0 : 2, 
        color: isLunas ? Colors.grey.shade50 : Colors.white, 
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isLunas ? BorderSide(color: Colors.grey.shade200) : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.category.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        decoration: isLunas ? TextDecoration.lineThrough : null, 
                        color: isLunas ? Colors.grey : Colors.black,
                      ),
                    ),
                  ),
                  if (item.bill.paidAmount == 0) 
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.grey),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _confirmDelete(context, ref, item),
                    )
                  else if (isLunas)
                     const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                ],
              ),

              if (!isLunas)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "Kurang: ${CurrencyFormatter.format(sisa)}",
                    style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                  ),
                ),

              if (!isLunas) const Divider(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total: ${CurrencyFormatter.format(item.bill.totalAmount)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isLunas ? Colors.grey : Colors.black,
                          ),
                        ),
                        if (!isLunas)
                          Text(
                            "Terbayar: ${CurrencyFormatter.format(item.bill.paidAmount)}",
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                      ],
                    ),
                  ),
                  if (!isLunas)
                    ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                          builder: (context) => PaymentBottomSheet(billItem: item),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text("Bayar"),
                    )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, BillWithCategory item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Tagihan?"),
        content: Text("Hapus tagihan ${item.category.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await ref.read(paymentRepositoryProvider).deleteBill(item.bill.id);
              if (result != null) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result), backgroundColor: AppColors.error));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tagihan berhasil dihapus")));
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  final int studentId;
  const _HistoryTab({required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(studentTransactionsProvider(studentId));

    return historyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text("Error: $err")),
      data: (transactions) {
        if (transactions.isEmpty) {
          return const Center(child: Text("Belum ada riwayat pembayaran", style: TextStyle(color: Colors.grey)));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final item = transactions[index];
            final date = DateFormat('dd MMM yyyy • HH:mm').format(item.transaction.transactionDate);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.input, color: AppColors.success, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        if (item.transaction.note != null && item.transaction.note!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              "Catatan: ${item.transaction.note}",
                              style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    "+ ${CurrencyFormatter.format(item.transaction.amount)}",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success, fontSize: 15),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}