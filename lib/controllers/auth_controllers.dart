import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/auth_repository.dart';

// Provider untuk instance AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

// StreamProvider untuk memantau status login secara real-time
final authStateProvider = StreamProvider<AuthState>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return repository.authStateChanges;
});