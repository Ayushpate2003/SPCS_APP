import 'package:flutter/cupertino.dart';
import 'package:flutter_healthcare_app/src/model/available.dart';
import 'package:flutter_healthcare_app/src/model/patient_appointment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PatientAppointmentViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  Future<List<PatientAppointment>> getAllPatientAppointment(String userId) async {
    try {
      final List<dynamic> data = await _supabase
          .from('appointments')
          .select('*, doctors(*), availability(*)')
          .eq('Userid', userId)
          .order('Createdat', ascending: false);
      
      final List<PatientAppointment> appointments = data.map((model) {
        return PatientAppointment.fromJson(model);
      }).toList();

      // Return mock data if Supabase is empty
      if (appointments.isEmpty) return _mockAppointments();
      return appointments;
    } catch (e) {
      debugPrint('Error fetching patient appointments, using mock data: $e');
      return _mockAppointments();
    }
  }

  List<PatientAppointment> _mockAppointments() {
    return [
      PatientAppointment(
        id: 'APT001', patientName: 'Ayush Patel', dates: '28/03/2026',
        appointmentTime: '10:00 AM', reasons: 'Chest pain & shortness of breath',
        gender: 'Male', age: '28', status: 'Upcoming', doctorName: 'Dr. Sarah Johnson',
        speciality: 'Cardiologist',
      ),
      PatientAppointment(
        id: 'APT002', patientName: 'Priya Desai', dates: '28/03/2026',
        appointmentTime: '11:30 AM', reasons: 'Routine checkup',
        gender: 'Female', age: '35', status: 'Upcoming', doctorName: 'Dr. Raj Patel',
        speciality: 'Neurologist',
      ),
      PatientAppointment(
        id: 'APT003', patientName: 'Rahul Sharma', dates: '28/03/2026',
        appointmentTime: '02:00 PM', reasons: 'Knee joint pain',
        gender: 'Male', age: '45', status: 'Re-schedule', doctorName: 'Dr. Vikram Singh',
        speciality: 'Orthopedist',
      ),
    ];
  }

  Future<List<Available>> getAvailibility(String docID) async {
    try {
      final List<dynamic> data = await _supabase
          .from('availability')
          .select()
          .eq('DocId', docID);
      
      return data.map((model) => Available.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }
}
