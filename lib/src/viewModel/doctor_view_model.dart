import 'package:flutter/cupertino.dart';
import 'package:flutter_healthcare_app/src/model/available.dart';
import 'package:flutter_healthcare_app/src/model/doctor.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  Future<List<Doctor>> getAllDoctor({
    String? docName,
    String? latitude,
    String? longitude,
    String? gender,
    String? rating,
    String? exp,
  }) async {
    try {
      var query = _supabase.from('doctors').select();

      if (docName != null && docName.isNotEmpty) {
        query = query.ilike('Name', '%$docName%');
      }
      if (gender != null && gender.isNotEmpty && gender != 'All') {
        query = query.eq('Gender', gender);
      }

      final response = await query.order('Name');
      final List<Doctor> doctors = (response as List).map((data) => Doctor.fromJson(data)).toList();

      // Return mock data if Supabase is empty
      if (doctors.isEmpty) return _mockDoctors();
      return doctors;
    } catch (e) {
      debugPrint('Error fetching doctors, using mock data: $e');
      return _mockDoctors();
    }
  }

  List<Doctor> _mockDoctors() {
    return [
      Doctor(id: 'mock-1', name: 'Dr. Sarah Johnson', specialist: 'Cardiologist', department: 'Cardiology', fees: '\$80', experience: '12', gender: 'Female', doctroRating: '4.8', about: 'Expert in heart diseases and cardiovascular treatments.', location: 'Nashik'),
      Doctor(id: 'mock-2', name: 'Dr. Raj Patel', specialist: 'Neurologist', department: 'Neurology', fees: '\$90', experience: '9', gender: 'Male', doctroRating: '4.7', about: 'Specialized in brain and nervous system disorders.', location: 'Mumbai'),
      Doctor(id: 'mock-3', name: 'Dr. Priya Sharma', specialist: 'Pediatrician', department: 'Pediatrics', fees: '\$60', experience: '7', gender: 'Female', doctroRating: '4.9', about: 'Dedicated to child health and wellness.', location: 'Pune'),
      Doctor(id: 'mock-4', name: 'Dr. Vikram Singh', specialist: 'Orthopedist', department: 'Orthopedics', fees: '\$100', experience: '15', gender: 'Male', doctroRating: '4.6', about: 'Expert in bone and joint treatments.', location: 'Delhi'),
      Doctor(id: 'mock-5', name: 'Dr. Anjali Mehta', specialist: 'Dermatologist', department: 'Dermatology', fees: '\$70', experience: '8', gender: 'Female', doctroRating: '4.8', about: 'Skin, hair and nail specialist.', location: 'Bangalore'),
    ];
  }


  Future<List<Available>> getAvailibility(String docID) async {
    try {
      final response = await _supabase
          .from('availability')
          .select()
          .eq('Doctorid', docID)
          .eq('Isactive', true);

      return (response as List).map((data) => Available.fromJson(data)).toList();
    } catch (e) {
      debugPrint('Error fetching availability: $e');
      throw Exception('Failed to fetch availability: $e');
    }
  }
}
