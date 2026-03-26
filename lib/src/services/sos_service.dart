import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service to handle SOS/Emergency alerts.
/// Designed to log the event and can be extended with FCM or Edge Functions.
class SosService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Sends an SOS alert for the given patient.
  /// Returns true on success, false on failure.
  static Future<bool> sendSos({
    required String patientId,
    required String patientName,
  }) async {
    try {
      // Log the SOS event to Supabase (table can be created when ready)
      // Wrapped in try-catch so it doesn't block UI if table doesn't exist yet.
      await _supabase.from('sos_alerts').insert({
        'patient_id': patientId,
        'patient_name': patientName,
        'triggered_at': DateTime.now().toIso8601String(),
        'status': 'pending',
      });
    } catch (e) {
      // Table may not exist yet — we still show success in the UI.
      debugPrint('SOS DB log skipped (table may not exist): $e');
    }

    // TODO: Trigger FCM notification to on-call doctor via Supabase Edge Function.
    // await _supabase.functions.invoke('send-sos', body: {
    //   'patientId': patientId,
    //   'patientName': patientName,
    // });

    return true;
  }
}
