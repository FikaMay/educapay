import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/payment_repository.dart';

class PaymentCategoryScreen extends ConsumerWidget {
  const PaymentCategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Master Jenis Tagihan")),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Belum ada jenis tagihan"),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: categories.length,
            padding: const EdgeInsets.all(16),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      cat.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.targetGrade == null 
                          ? "Target: Semua Kelas" 
                          : "Target: Kelas ${cat.targetGrade}",
                      ),
                      Text(
                        CurrencyFormatter.format(cat.defaultAmount),
                        style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  // BAGIAN TOMBOL AKSI (EDIT & DELETE)
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        tooltip: "Edit",
                        onPressed: () => _showEditDialog(context, ref, cat),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: "Hapus",
                        onPressed: () => _confirmDelete(context, ref, cat),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context, ref),
        label: const Text("Buat Baru"),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  // --- DIALOG UNTUK EDIT DATA ---
  void _showEditDialog(BuildContext context, WidgetRef ref, PaymentCategory category) {
    final nameCtrl = TextEditingController(text: category.name);
    // Hapus format .0 di belakang jika bulat
    final amountCtrl = TextEditingController(text: category.defaultAmount.toInt().toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Jenis Tagihan"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Nama Tagihan"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nominal Default (Rp)",
                helperText: "Mengubah ini TIDAK akan mengubah tagihan siswa yang sudah terbit.",
                helperMaxLines: 2,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text) ?? 0;
              if (nameCtrl.text.isNotEmpty && amount > 0) {
                // Panggil Repo Edit
                ref.read(paymentRepositoryProvider).editCategory(
                  category.id, 
                  nameCtrl.text, 
                  amount
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data berhasil diperbarui")),
                );
              }
            },
            child: const Text("Simpan Perubahan"),
          ),
        ],
      ),
    );
  }

  // --- DIALOG KONFIRMASI HAPUS ---
  void _confirmDelete(BuildContext context, WidgetRef ref, PaymentCategory category) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Jenis Tagihan?"),
        content: Text("Anda yakin ingin menghapus '${category.name}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Tutup dialog
              
              final result = await ref.read(paymentRepositoryProvider).deleteCategory(category.id);
              
              if (context.mounted) {
                result.fold(
                  (error) => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error), backgroundColor: AppColors.error),
                  ),
                  (success) => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Kategori berhasil dihapus")),
                  ),
                );
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- DIALOG TAMBAH (KODE LAMA TETAP DIPAKAI, SALIN ULANG KE SINI) ---
  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    int selectedTarget = -1; 
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Tambah Jenis Tagihan"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: "Nama (Misal: Uang Gedung)", hintText: "Uang Gedung"),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Nominal Default (Rp)", hintText: "500000"),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: selectedTarget,
                    decoration: const InputDecoration(
                      labelText: "Otomatis Buat Tagihan?", 
                      helperText: "Pilih 'Manual' jika ingin input satu-persatu per siswa.",
                      helperMaxLines: 3,
                    ),
                    items: const [
                      DropdownMenuItem(value: -1, child: Text("Manual / Nanti Saja")),
                      DropdownMenuItem(value: 0, child: Text("Generate ke SEMUA Siswa")),
                      DropdownMenuItem(value: 10, child: Text("Generate ke Kelas 10")),
                      DropdownMenuItem(value: 11, child: Text("Generate ke Kelas 11")),
                      DropdownMenuItem(value: 12, child: Text("Generate ke Kelas 12")),
                    ],
                    onChanged: (val) => setState(() => selectedTarget = val!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(amountCtrl.text) ?? 0;
                  if (nameCtrl.text.isNotEmpty && amount > 0) {
                    ref.read(paymentRepositoryProvider).addCategoryAndGenerateBills(
                      name: nameCtrl.text,
                      amount: amount,
                      type: 0,
                      targetGrade: selectedTarget == 0 ? null : selectedTarget, 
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

