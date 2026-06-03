import 'package:supabase_flutter/supabase_flutter.dart';

class ReportRepository {
  final _supabase = Supabase.instance.client;

  Future<void> submitReport({
    required String type,
    required String message,
    String? email,
  }) async {
    await _supabase.from('reports').insert({
      'type': type,
      'message': message,
      'status': 'pending',
      'email': email,
    });
  }
}
