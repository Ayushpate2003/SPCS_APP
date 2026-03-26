import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../model/contact_details.dart';
import '../model/emergency_contact.dart';

class SupabaseAuthViewModel with ChangeNotifier {
  final SupabaseClient _supabase = SupabaseService().client;
  User? _user;
  String? _userRole;
  String? _lastError;

  User? get user => _user;
  String? get userRole => _userRole;
  bool get isAuthenticated => _user != null;
  String? get lastError => _lastError;

  SupabaseAuthViewModel() {
    _initializeAuthListener();
    _checkCurrentSession();
  }

  Future<void> _checkCurrentSession() async {
    final session = _supabase.auth.currentSession;
    _user = session?.user;
    if (_user != null && _user!.userMetadata != null) {
      _userRole = _user!.userMetadata!['role'] as String?;
    } else {
      _userRole = null;
    }
    notifyListeners();
    _persistSession();
  }

  void _initializeAuthListener() {
    _supabase.auth.onAuthStateChange.listen((data) {
      final Session? session = data.session;
      final AuthChangeEvent event = data.event;
      
      _user = session?.user;
      if (_user != null && _user!.userMetadata != null) {
        _userRole = _user!.userMetadata!['role'] as String?;
      } else {
        _userRole = null;
      }
      
      notifyListeners();
      
      // Only clear session on explicit sign out, otherwise only update if user is present
      if (event == AuthChangeEvent.signedOut) {
        _clearPersistedSession();
      } else if (_user != null) {
        _persistSession();
      }
    });
  }

  Future<void> _clearPersistedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('id');
    await prefs.remove('user');
    await prefs.remove('role');
    await prefs.remove('userType');
    await prefs.remove('firstName');
    await prefs.remove('lastName');
  }

  // Backup sync to SharedPreferences for parts of the app that haven't been migrated
  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_user != null) {
      await prefs.setString('id', _user!.id);
      await prefs.setString('user', _user!.email ?? '');
      
      final metadata = _user!.userMetadata ?? {};
      final role = metadata['role'] as String? ?? 'Patient';
      final firstName = metadata['first_name'] as String? ?? '';
      final lastName = metadata['last_name'] as String? ?? '';

      await prefs.setString('role', role);
      await prefs.setString('userType', role);
      await prefs.setString('firstName', firstName);
      await prefs.setString('lastName', lastName);
    }
  }


  Future<bool> signInWithEmailPassword(String email, String password) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        _user = response.user;
        _userRole = _user!.userMetadata?['role'] as String?;
        notifyListeners();
        await _persistSession();
        return true;
      }
      return false;
    } catch (e) {
      print('Sign In Error: $e');
      return false;
    }
  }

  Future<bool> registerUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String location,
    required String gender,
    required String age,
    required String role,
  }) async {
    _lastError = null;
    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'role': role,
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
          'location': location,
          'gender': gender,
          'age': age,
        },
      );
      
      if (response.user != null) {
        _user = response.user;
        _userRole = role; // Use the role passed to registerUser
        notifyListeners();
        await _persistSession();
        return true;
      }
      _lastError = 'Registration failed: no user returned.';
      return false;
    } on AuthException catch (e) {
      print('Sign Up AuthException: ${e.message}');
      _lastError = e.message;
      return false;
    } catch (e) {
      print('Sign Up Error: $e');
      _lastError = e.toString();
      return false;
    }
  }


  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      print('Sign Out Error: $e');
    }
  }

  // Profile & Emergency Contact Methods (Phase 2)

  Future<ContactDetails> getContactDetails(String userId) async {
    try {
      // 1. Fetch Profile Data
      final profileResponse = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      // 2. Fetch Emergency Contacts
      final contactsResponse = await _supabase
          .from('emergency_contacts')
          .select()
          .eq('profile_id', userId);

      final List<EmergencyList> emergencyList = (contactsResponse as List)
          .map((e) => EmergencyList(
                id: e['id'],
                emergencycontactperson: e['person_name'],
                emergencycontactphone: e['phone_number'],
              ))
          .toList();

      return ContactDetails(
        userid: userId,
        address: profileResponse['address'],
        userphone: profileResponse['phone'],
        postcode: profileResponse['postcode'],
        emergencyList: emergencyList,
      );
    } catch (e) {
      print('Get Contact Details Error: $e');
      // Return empty details if none found yet
      return ContactDetails(userid: userId);
    }
  }

  Future<bool> saveEmergencyContact(Emergency emergency) async {
    try {
      final userId = emergency.userid ?? _user?.id;
      if (userId == null) return false;

      // 1. Update Profile (Address, Postcode, Phone)
      await _supabase.from('profiles').update({
        'address': emergency.address,
        'postcode': emergency.postcode,
        'phone': emergency.userphone,
      }).eq('id', userId);

      // 2. Manage Emergency Contacts
      // Simplest way: Delete existing and re-insert the new list
      // In a production app, you might want a more granular upsert
      await _supabase.from('emergency_contacts').delete().eq('profile_id', userId);

      if (emergency.emergencyList != null && emergency.emergencyList!.isNotEmpty) {
        final List<Map<String, dynamic>> toInsert = emergency.emergencyList!
            .map((e) => {
                  'profile_id': userId,
                  'person_name': e.emergencycontactperson,
                  'phone_number': e.emergencycontactphone,
                })
            .toList();

        await _supabase.from('emergency_contacts').insert(toInsert);
      }

      return true;
    } catch (e) {
      print('Save Emergency Contact Error: $e');
      return false;
    }
  }

  // Method to manually set the role for local testing until actual Supabase DB is populated
  Future<void> setLocalTestRole(String role) async {
     _userRole = role;
     await _persistSession();
     notifyListeners();
  }
}
