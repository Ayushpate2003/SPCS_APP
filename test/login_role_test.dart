import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_healthcare_app/main.dart';
import 'package:flutter_healthcare_app/src/pages/bottomNavigation/dashboard_screen.dart';
import 'package:flutter_healthcare_app/src/pages/bottomNavigation/doctor_dashboard_screen.dart';
import 'package:flutter_healthcare_app/src/pages/delivery/delivery_page.dart';
import 'package:flutter_healthcare_app/src/model/contact_details.dart';
import 'package:flutter_healthcare_app/src/model/emergency_contact.dart';
import 'package:flutter_healthcare_app/src/viewModel/appointment_view_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/supabase_auth_view_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/doctor_view_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/eshop_view_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/lab_test_view_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/patient_appointment_View_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/service_view_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseAuthViewModel extends ChangeNotifier implements SupabaseAuthViewModel {
  bool _isAuthenticated = false;
  String? _userRole;
  
  @override
  bool get isAuthenticated => _isAuthenticated;
  
  @override
  String? get userRole => _userRole;

  @override
  User? get user => null; // We don't use this directly in LoginPage navigation yet, only userRole

  @override
  Future<bool> signInWithEmailPassword(String email, String password) async {
    if (email == 'user@test.com') _userRole = 'Patient';
    else if (email == 'doc@test.com') _userRole = 'Doctor';
    else if (email == 'delivery@test.com') _userRole = 'Delivery';
    else return false;
    
    _isAuthenticated = true;
    notifyListeners();
    return true;
  }

  @override
  Future<void> signOut() async {
    _isAuthenticated = false;
    _userRole = null;
    notifyListeners();
  }
  
  @override
  Future<void> setLocalTestRole(String role) async {
    _userRole = role;
    notifyListeners();
  }

  @override
  Future<bool> registerPatient({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String location,
    required String gender,
    required String age,
  }) async {
    _isAuthenticated = true;
    _userRole = 'Patient';
    notifyListeners();
    return true;
  }

  @override
  Future<ContactDetails> getContactDetails(String userId) async {
    return ContactDetails(userid: userId);
  }

  @override
  Future<bool> saveEmergencyContact(Emergency emergency) async {
    return true;
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://mock.supabase.co',
      anonKey: 'mock',
    );
  });

  Widget createTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SupabaseAuthViewModel>(create: (_) => MockSupabaseAuthViewModel()),
        ChangeNotifierProvider(create: (_) => DoctorViewModel()),
        ChangeNotifierProvider(create: (_) => ServiceViewModel()),
        ChangeNotifierProvider(create: (_) => AppointmentViewModel()),
        ChangeNotifierProvider(create: (_) => LabTestViewModel()),
        ChangeNotifierProvider(create: (_) => EShopViewModel()),
        ChangeNotifierProvider(create: (_) => PatientAppointmentViewModel()),
      ],
      child: MyApp(), // MyApp creates its own MaterialApp
    );
  }

  testWidgets('Patient login redirection test', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    
    // Wait for SplashPage delay (2 seconds)
    await tester.pump(Duration(seconds: 4));
    await tester.pumpAndSettle();

    // Verify we are on LoginPage
    expect(find.text('Welcome,'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'User name or email'), 'user@test.com');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'user123');
    
    var loginButton = find.widgetWithText(ElevatedButton, 'LOGIN');
    if (loginButton.evaluate().isEmpty) {
      loginButton = find.text('LOGIN');
    }
    
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('Doctor login redirection test', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump(Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Welcome,'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'User name or email'), 'doc@test.com');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'doc123');
    
    var loginButton = find.widgetWithText(ElevatedButton, 'LOGIN');
    if (loginButton.evaluate().isEmpty) {
      loginButton = find.text('LOGIN');
    }
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    
    expect(find.byType(DoctorDashboardScreen), findsOneWidget);
  });

  testWidgets('Delivery login redirection test', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump(Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Welcome,'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'User name or email'), 'delivery@test.com');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'delivery123');
    
    var loginButton = find.widgetWithText(ElevatedButton, 'LOGIN');
    if (loginButton.evaluate().isEmpty) {
      loginButton = find.text('LOGIN');
    }
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    
    expect(find.byType(DeliveryHomePage), findsOneWidget);
  });
}
