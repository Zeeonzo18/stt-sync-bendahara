import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/login_screen.dart';
import 'controllers/auth_controllers.dart';
import 'screens/main_dashboard.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hhvbdprixopkdpzbaguv.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhodmJkcHJpeG9wa2RwemJhZ3V2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM0Mjc4MzAsImV4cCI6MjA5OTAwMzgzMH0.7jX5YrYaMm6kGhsmaOJaabaXEAWuyy9s6kYgeXvnocE',
  );

  runApp(
    const ProviderScope(
      child: STTSyncApp(),
    ),
  );
}

class STTSyncApp extends StatelessWidget {
  const STTSyncApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STT Sync Bendahara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF003366), // Biru Navy
          primary: const Color(0xFF003366),
          secondary: const Color(0xFF00BCD4),
        ),
        useMaterial3: true,
      ),
      home: const AuthGuard(),
    );
  }
}

class AuthGuard extends ConsumerWidget {
  const AuthGuard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Memantau Stream token dari provider yang ada di auth_controllers.dart
    final authStateAsync = ref.watch(authStateProvider);

    return authStateAsync.when(
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Scaffold(
        body: Center(
          child: Text('Terjadi kesalahan sistem: $error'),
        ),
      ),
      data: (authState) {
        // Mengecek apakah terdapat sesi (token JWT) yang valid
        final session = authState.session;
        
        if (session != null) {
          return const MainDashboard();
        }
        
        return const LoginScreen();
      },
    );
  }
}