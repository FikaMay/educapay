import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'report_controller.dart';
import '../../../core/utils/currency_formatter.dart';

class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  // --- LOGIC FILTER TANGGAL ---
  Future<void> _selectDateRange(BuildContext context, WidgetRef ref) async {
    final currentFilter = ref.read(reportFilterStateProvider);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: currentFilter.startDate, end: currentFilter.endDate),
    );

    if (picked != null) {
      ref.read(reportFilterStateProvider.notifier).setRange(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Ambil data dari Provider
    final reportAsync = ref.watch(reportDataProvider);
    final totalAsync = ref.watch(reportTotalProvider);
    final filter = ref.watch(reportFilterStateProvider);
    
    // 2. Cek Status Langganan (True = Aktif, False = Belum)
    final isPremiumUnlocked = ref.watch(reportPaymentControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () => _selectDateRange(context, ref),
            tooltip: "Pilih Tanggal",
          ),
        ],
      ),
      body: Column(
        children: [
          // ==============================
          // HEADER: TOTAL & TOMBOL IAP
          // ==============================
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              border: Border(bottom: BorderSide(color: Colors.blue.shade100)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // BAGIAN KIRI: Info Total
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Periode: ${DateFormat('dd MMM').format(filter.startDate)} - ${DateFormat('dd MMM yyyy').format(filter.endDate)}",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    const Text("Total Pemasukan:", style: TextStyle(fontWeight: FontWeight.bold)),
                    totalAsync.when(
                      data: (total) => Text(
                        CurrencyFormatter.format(total),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                      loading: () => const Text("..."),
                      error: (_, __) => const Text("Rp 0"),
                    ),
                  ],
                ),
                
                // BAGIAN KANAN: Tombol Dinamis
                reportAsync.when(
                  data: (data) => ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      // Merah jika sudah Premium (PDF), Biru Tua jika Belum (Langganan)
                      backgroundColor: isPremiumUnlocked ? Colors.red.shade700 : const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    // Ganti Icon
                    icon: Icon(isPremiumUnlocked ? Icons.picture_as_pdf : Icons.subscriptions_rounded), 
                    // Ganti Teks
                    label: Text(
                      isPremiumUnlocked ? "Unduh PDF" : "Langganan",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    
                    onPressed: data.isEmpty 
                      ? null // Matikan jika data kosong
                      : () {
                          if (!isPremiumUnlocked) {
                            // --- KONDISI BELUM LANGGANAN ---
                            // Panggil Controller IAP
                            ref.read(reportPaymentControllerProvider.notifier).buyPremiumFeature();
                            
                            // Info visual ke user
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Menghubungkan ke Google Play Store..."),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else {
                            // --- KONDISI SUDAH LANGGANAN ---
                            // Generate & Download PDF
                            ref.read(pdfControllerProvider.notifier).generateAndDownloadPdf(
                              data, 
                              filter.startDate, 
                              filter.endDate, 
                              totalAsync.value ?? 0,
                            );
                          }
                        },
                  ),
                  loading: () => const SizedBox(),
                  error: (_,__) => const SizedBox(),
                )
              ],
            ),
          ),
          
          // ==============================
          // LIST TRANSAKSI
          // ==============================
          Expanded(
            child: reportAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const Center(child: Text("Tidak ada transaksi pada periode ini."));
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 20),
                  itemCount: transactions.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = transactions[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: const Icon(Icons.receipt, color: Colors.blue),
                      ),
                      title: Text(item.studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${DateFormat('dd MMM').format(item.date)} • ${item.categoryName}"),
                      trailing: Text(
                        CurrencyFormatter.format(item.amount),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      )
    );
  }
}