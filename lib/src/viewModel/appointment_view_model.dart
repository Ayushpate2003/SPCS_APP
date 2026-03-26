import 'package:flutter/cupertino.dart';
import 'package:flutter_healthcare_app/src/model/appointment.dart';
import 'package:flutter_healthcare_app/src/model/registration_response.dart';
import 'package:flutter_healthcare_app/src/model/view_appointment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppointmentViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  Future<RegistrationResponse> saveAppointment(Appointment appointment) async {
    try {
      final response = await _supabase.from('appointments').insert({
        'Patientuid': appointment.patientuid,
        'Doctorid': appointment.doctorid,
        'Dates': appointment.dates,
        'Timeid': appointment.timeid,
        'Reasons': appointment.reasons,
        'Paymen': appointment.paymen,
        'Status': 'pending',
      }).select().single();

      return RegistrationResponse(
        success: true,
        message: 'Appointment saved successfully',
        id: response['Id'],
      );
    } catch (e) {
      debugPrint('Error saving appointment: $e');
      return RegistrationResponse(
        success: false,
        message: 'Failed to save appointment: $e',
      );
    }
  }

  Future<RegistrationResponse> updateAppointment(
      Appointment appointment, String appointmentId) async {
    try {
      await _supabase.from('appointments').update({
        'Patientuid': appointment.patientuid,
        'Doctorid': appointment.doctorid,
        'Dates': appointment.dates,
        'Timeid': appointment.timeid,
        'Reasons': appointment.reasons,
        'Paymen': appointment.paymen,
      }).eq('Id', appointmentId);

      return RegistrationResponse(
        success: true,
        message: 'Appointment updated successfully',
      );
    } catch (e) {
      debugPrint('Error updating appointment: $e');
      return RegistrationResponse(
        success: false,
        message: 'Failed to update appointment: $e',
      );
    }
  }

  Future<List<ViewAppointment>> getAllAppointment(
      String id, String userType) async {
    try {
      var query = _supabase.from('appointments').select('''
            *,
            doctors:Doctorid (
              Name,
              Specialist,
              Department
            ),
            availability:Timeid (
              Times
            )
          ''');

      if (userType == 'Patient') {
        query = query.eq('Patientuid', id);
      } else if (userType == 'Doctor') {
        // Find doctor record for this user_id first if needed, 
        // but typically 'id' here might already be the Doctor UUID or User UUID depending on legacy code.
        // Assuming 'id' is User_id for doctors for now to be safe with RLS.
        query = query.eq('doctors.User_id', id);
      }

      final response = await query.order('Dates', ascending: false);

      return (response as List).map((data) {
        // Map joined data to the Flat ViewAppointment model
        final doctor = data['doctors'];
        final availability = data['availability'];
        
        return ViewAppointment.fromJson({
          ...data,
          'doctorName': doctor?['Name'],
          'speciality': doctor?['Specialist'],
          'doctorDept': doctor?['Department'],
          'appointmentTime': availability?['Times'],
        });
      }).toList();
    } catch (e) {
      debugPrint('Error fetching appointments: $e');
      throw Exception('Failed to fetch appointments: $e');
    }
  }

  Future<RegistrationResponse> cancelAppointment(String id) async {
    try {
      await _supabase
          .from('appointments')
          .update({'Status': 'cancelled'})
          .eq('Id', id);

      return RegistrationResponse(
        success: true,
        message: 'Appointment cancelled successfully',
      );
    } catch (e) {
      debugPrint('Error cancelling appointment: $e');
      return RegistrationResponse(
        success: false,
        message: 'Failed to cancel appointment: $e',
      );
    }
  }
}
