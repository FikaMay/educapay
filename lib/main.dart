import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/database/database.dart';

// Provider global untuk Database
final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: EducapayApp(),
    ),
  );
}