import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Import screen yang sudah ada
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/student/presentation/student_list_screen.dart';
import '../../../core/database/database.dart';
import '../../features/payment/presentation/payment_category_screen.dart';
import '../../features/student/presentation/student_detail_screen.dart';
import '../../features/report/presentation/report_screen.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';

// Import screen Settings (Pastikan path-nya sesuai dengan file yang Anda buat sebelumnya)
import '../../features/settings/presentation/settings_screen.dart';

part 'app_router.g.dart';

@riverpod
GoRouter goRouter(GoRouterRef ref) {
  return GoRouter(
    // 1. Set halaman awal ke Login
    initialLocation: '/login', 
    
    routes: [
      // ====================================================
      // ROUTE AUTHENTICATION (Login & Register)
      // ====================================================
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ====================================================
      // ROUTE UTAMA (Dashboard & Fitur di dalamnya)
      // ====================================================
      GoRoute(
        // 2. Ubah path dari '/' menjadi '/dashboard' agar sesuai target dari LoginScreen
        path: '/dashboard', 
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
        routes: [
          // 1. Route Data Siswa
          GoRoute(
            path: 'students',
            name: 'students',
            builder: (context, state) => const StudentListScreen(),
            routes: [
              // Sub-route Detail Siswa
              GoRoute(
                path: 'detail',
                name: 'student_detail',
                builder: (context, state) {
                  final student = state.extra as Student; 
                  return StudentDetailScreen(student: student);
                },
              ),
            ],
          ),

          // 2. Route Master Tagihan
          GoRoute(
            path: 'categories',
            name: 'categories',
            builder: (context, state) => const PaymentCategoryScreen(),
          ),

          // 3. Route Pengaturan (BARU DITAMBAHKAN)
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),

        // Tambahkan di dalam list routes:
GoRoute(
  path: 'report',
  name: 'report',
  builder: (context, state) => const ReportScreen(),
),
        ],
      ),
    ],
  );
}