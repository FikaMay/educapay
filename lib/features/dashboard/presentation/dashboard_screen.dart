import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../payment/data/payment_repository.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  // --- LOGIC: Dialog Konfirmasi Logout ---
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Tutup dialog
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Tutup dialog dulu
              // Pindah ke login & hapus history navigasi (agar tidak bisa back)
              context.go('/login'); 
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mengambil data pemasukan hari ini dari provider
    final incomeAsync = ref.watch(todayIncomeProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5), // Background abu muda
      body: SingleChildScrollView(
        child: Column(
          children: [
            // =========================================
            // 1. HEADER BESAR (CURVED)
            // =========================================
            Container(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
              decoration: const BoxDecoration(
                color: AppColors.primary, // Pastikan warna ini ada di constants/colors.dart
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- BARIS ATAS: SAPAAN & LOGOUT ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Halo, Admin TU 👋",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Semoga harimu menyenangkan!",
                            style: TextStyle(color: Colors.white.withOpacity(0.9)),
                          ),
                        ],
                      ),
                      
                      // TOMBOL LOGOUT (Glass Effect)
                      Material(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => _showLogoutDialog(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: const Icon(
                              Icons.logout_rounded, // Icon diganti Logout
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 30),

                  // --- KARTU SALDO (Glass Effect) ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.account_balance_wallet, color: Color(0xFFFFD700), size: 20), // Icon emas
                            const SizedBox(width: 8),
                            Text(
                              "Pemasukan Hari Ini",
                              style: TextStyle(color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // Menampilkan Data Income dengan Loading/Error state
                        incomeAsync.when(
                          loading: () => const SizedBox(
                            height: 30, 
                            width: 30, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                          error: (_, __) => const Text("Rp 0", style: TextStyle(color: Colors.white, fontSize: 24)),
                          data: (total) => Text(
                            CurrencyFormatter.format(total),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // =========================================
            // 2. MENU GRID (TOMBOL BESAR)
            // =========================================
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Menu Utama",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1, // Rasio lebar:tinggi kotak
                    children: [
                      _BigMenuCard(
                        title: "Data Siswa",
                        icon: Icons.people_alt_rounded,
                        color: Colors.blue,
                        onTap: () => context.goNamed('students'),
                      ),
                      _BigMenuCard(
                        title: "Jenis Tagihan",
                        icon: Icons.receipt_long_rounded,
                        color: Colors.orange,
                        onTap: () => context.goNamed('categories'),
                      ),
                      _BigMenuCard(
                        title: "Laporan",
                        icon: Icons.bar_chart_rounded,
                        color: Colors.purple,
                        onTap: () => context.goNamed('report'),
                      ),
                      _BigMenuCard(
                        title: "Pengaturan",
                        icon: Icons.settings_rounded,
                        color: Colors.teal,
                        onTap: () => context.goNamed('settings'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================
// Widget Custom: Tombol Menu
// =========================================
class _BigMenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _BigMenuCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 2, // Bayangan halus
      shadowColor: Colors.black.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: color.withOpacity(0.1), // Efek tekan sesuai warna menu
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            // Gradient sangat tipis supaya tidak terlihat flat
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, color.withOpacity(0.05)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Lingkaran Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              // Judul Menu
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}