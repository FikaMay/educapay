import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/colors.dart';
import '../data/student_repository.dart';
import '../../../core/database/database.dart';
import 'dart:math';

class StudentListScreen extends ConsumerWidget {
  const StudentListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Data Siswa"),
          bottom: const TabBar(
            indicatorColor: AppColors.accent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "Kelas 10"),
              Tab(text: "Kelas 11"),
              Tab(text: "Kelas 12"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _StudentListContent(grade: 10),
            _StudentListContent(grade: 11),
            _StudentListContent(grade: 12),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text("Tambah (Tes)", style: TextStyle(color: Colors.white)),
          onPressed: () {
            _showAddDummyDialog(context, ref);
          },
        ),
      ),
    );
  }

  void _showAddDummyDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final gradeController = TextEditingController(text: "10");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Tambah Siswa Cepat"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama")),
            TextField(controller: gradeController, decoration: const InputDecoration(labelText: "Kelas (10/11/12)")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              final grade = int.tryParse(gradeController.text) ?? 10;
              final randomNis = "NIS${Random().nextInt(9999)}";

              ref.read(studentRepositoryProvider).addStudent(
                name: nameController.text,
                nis: randomNis,
                grade: grade,
                major: "Reguler",
              ).then((result) {
                result.fold(
                  (error) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error))),
                  (success) => Navigator.pop(ctx),
                );
              });
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}

class _StudentListContent extends ConsumerWidget {
  final int grade;
  const _StudentListContent({required this.grade});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentsByGradeProvider(grade));

    return studentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text("Error: $err")),
      data: (students) {
        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text("Belum ada siswa kelas $grade",
                    style: TextStyle(color: Colors.grey.shade500)),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: students.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final student = students[index];

            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    student.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("NIS: ${student.nis} • ${student.major ?? '-'}"),
                trailing: const Icon(Icons.chevron_right),

                // ✅ INI BAGIAN PENTING NAVIGASI
                onTap: () {
                  context.goNamed('student_detail', extra: student);
                },
              ),
            );
          },
        );
      },
    );
  }
}
