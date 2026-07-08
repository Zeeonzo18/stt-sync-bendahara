import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://hhvbdprixopkdpzbaguv.supabase.co',
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhodmJkcHJpeG9wa2RwemJhZ3V2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM0Mjc4MzAsImV4cCI6MjA5OTAwMzgzMH0.7jX5YrYaMm6kGhsmaOJaabaXEAWuyy9s6kYgeXvnocE',
  );

  try {
    final response = await supabase.from('dokumentasi').select().limit(1);
    print('Data: $response');
  } catch (e) {
    print('Error: $e');
  }
}
