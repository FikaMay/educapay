import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/payment_repository.dart';

class GlobalHistoryScreen extends ConsumerWidget {
  const GlobalHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(allTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Transaksi Sekolah")),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
        data: (data) {
          if (data.isEmpty) return const Center(child: Text("Belum ada transaksi"));

          return ListView.separated(
            itemCount: data.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = data[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: const Icon(Icons.payment, color: AppColors.primary, size: 20),
                ),
                title: Text(item.student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("${item.category.name} • ${DateFormat('dd MMM HH:mm').format(item.transaction.transactionDate)}"),
                trailing: Text(
                  "+ ${CurrencyFormatter.format(item.transaction.amount)}",
                  style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold),
                ),
              );
            },
          );
        },
      ),
    );
  }
}