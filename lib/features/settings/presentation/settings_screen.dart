import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen state untuk menampilkan loading/error/sukses
    ref.listen(settingsControllerProvider, (previous, next) {
      next.when(
        data: (_) {
          // Hanya tampilkan snackbar jika sebelumnya loading (proses selesai)
          if (next.isLoading == false && previous?.isLoading == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Import Excel Berhasil!'), 
                backgroundColor: Colors.green
              ),
            );
          }
        },
        error: (e, s) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'), 
            backgroundColor: Colors.red
          ),
        ),
        loading: () {},
      );
    });

    final state = ref.watch(settingsControllerProvider);
    final isLoading = state.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle('Data Siswa'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.table_view, color: Colors.green),
                      title: const Text('Import Data Siswa (Excel)'),
                      subtitle: const Text('Format .xlsx: NIS, Nama, Kelas, Jurusan'),
                      onTap: isLoading ? null : () {
                        // Memanggil fungsi XLSX di controller
                        ref.read(settingsControllerProvider.notifier).pickAndImportXlsx();
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.school, color: Colors.orange),
                      title: const Text('Kenaikan Kelas'),
                      subtitle: const Text('Otomatis naikkan jenjang semua siswa'),
                      onTap: isLoading ? null : () {
                        _showPromoteDialog(context, ref);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Aplikasi'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Tentang Aplikasi'),
                  trailing: const Text('v1.0.0'),
                ),
              ),
            ],
          ),
          if (isLoading)
            const ContainerTheme(
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16, 
          fontWeight: FontWeight.bold, 
          color: Colors.grey
        ),
      ),
    );
  }

  void _showPromoteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Kenaikan Kelas'),
        content: const Text(
          'Apakah Anda yakin? \n\n'
          '• Kelas 12 akan menjadi Lulus (Alumni)\n'
          '• Kelas 11 akan naik ke 12\n'
          '• Kelas 10 akan naik ke 11\n\n'
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              ref.read(settingsControllerProvider.notifier).promoteStudents();
            },
            child: const Text('Ya, Lanjutkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// Widget Loading overlay sederhana
class ContainerTheme extends StatelessWidget {
  final Widget child;
  const ContainerTheme({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: child,
    );
  }
}