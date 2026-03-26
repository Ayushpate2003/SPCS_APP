import 'package:flutter/cupertino.dart';
import 'package:flutter_healthcare_app/src/model/lab_test_by_category.dart';
import 'package:flutter_healthcare_app/src/model/lab_test_by_user.dart';
import 'package:flutter_healthcare_app/src/model/lab_test_category.dart';
import 'package:flutter_healthcare_app/src/model/registration_response.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class LabTestViewModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  Future<List<LabTestCategory>> getAllLabtest() async {
    try {
      final List<dynamic> data = await _supabase
          .from('lab_test_categories')
          .select();
      
      return data.map((model) => LabTestCategory.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<List<LabTestByUser>> getAllLabTestByUser(String testFor) async {
    try {
      final List<dynamic> data = await _supabase
          .from('user_lab_tests')
          .select()
          .eq('Testfor', testFor);
      
      return data.map((model) => LabTestByUser.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<RegistrationResponse> cancelLabtest(String id, String userId, String status, String testId, String testCatId) async {
    try {
      await _supabase
          .from('user_lab_tests')
          .update({'Status': status})
          .eq('Id', id)
          .eq('Userid', userId);

      return RegistrationResponse(success: true, message: 'Lab test status updated successfully');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to update lab test: $e');
    }
  }

  Future<List<LabTestByCategory>> getLabTestByCategory(String testId) async {
    try {
      final List<dynamic> data = await _supabase
          .from('lab_tests')
          .select()
          .eq('TestCategoryId', testId);
      
      return data.map((model) => LabTestByCategory.fromJson(model)).toList();
    } catch (e) {
      throw Exception('Supabase Exception: $e');
    }
  }

  Future<RegistrationResponse> saveLabTest(String testId, String testCatId, String userId, String testAmount,
      String sampleCollectDate, String sampleCollectTime, String paymentType) async {
    try {
      await _supabase.from('user_lab_tests').insert({
        'TestId': testId,
        'Userid': userId,
        'TestCatId': testCatId,
        'TestFor': userId, // Matching legacy logic where testFor was often userId
        'TestAmount': testAmount,
        'SampleCollectDate': sampleCollectDate,
        'SampleCollectTime': sampleCollectTime,
        'PaymentType': paymentType,
        'Status': 'pending',
      });

      return RegistrationResponse(success: true, message: 'Lab test saved successfully');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to save lab test: $e');
    }
  }

  Future<RegistrationResponse> updateLabtest(String id, String testId, String testCatId, String testFor, String testAmount,
      String sampleCollectDate, String sampleCollectTime, String paymentType) async {
    try {
      await _supabase
          .from('user_lab_tests')
          .update({
            'TestId': testId,
            'TestCatId': testCatId,
            'TestFor': testFor,
            'TestAmount': testAmount,
            'SampleCollectDate': sampleCollectDate,
            'SampleCollectTime': sampleCollectTime,
            'PaymentType': paymentType,
          })
          .eq('Id', id);

      return RegistrationResponse(success: true, message: 'Lab test updated successfully');
    } catch (e) {
      return RegistrationResponse(success: false, message: 'Failed to update lab test: $e');
    }
  }
}
