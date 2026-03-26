import 'package:flutter/cupertino.dart';
import 'package:flutter_healthcare_app/src/model/service.dart';
import 'package:flutter_healthcare_app/src/model/sub_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ServiceViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  Future<List<Service>> getAllService() async {
    try {
      final response = await _supabase
          .from('services')
          .select()
          .order('name');

      return (response as List).map((data) => Service.fromJson(data)).toList();
    } catch (e) {
      debugPrint('Error fetching services: $e');
      throw Exception('Failed to fetch services: $e');
    }
  }

  Future<List<SubService>> getSubService(String serviceId) async {
    try {
      final response = await _supabase
          .from('sub_services')
          .select()
          .eq('service_id', serviceId)
          .order('name');

      return (response as List).map((data) => SubService.fromJson(data)).toList();
    } catch (e) {
      debugPrint('Error fetching sub-services: $e');
      throw Exception('Failed to fetch sub-services: $e');
    }
  }
}
