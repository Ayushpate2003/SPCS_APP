import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_healthcare_app/main.dart';
import 'package:flutter_healthcare_app/src/pages/bottomNavigation/dashboard_screen.dart';
import 'package:flutter_healthcare_app/src/pages/register_page.dart';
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
  User? get user => null; 

  @override
  Future<bool> signInWithEmailPassword(String email, String password) async {
    return false;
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
      child: MaterialApp(home: RegisterPage()), // Directly load RegisterPage
    );
  }

  testWidgets('Registration form routing test', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Verify we are on RegisterPage
    expect(find.text('Register'), findsWidgets);

    // Fill the registration form
    await tester.enterText(find.widgetWithText(TextField, 'First name'), 'John');
    await tester.enterText(find.widgetWithText(TextField, 'Last name'), 'Doe');
    await tester.enterText(find.widgetWithText(TextField, 'phone'), '012345678912');
    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'testuser@test.com');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'securepassword');
    // Note: The UI has a typo "Loacation" in the hint
    await tester.enterText(find.widgetWithText(TextField, 'Loacation'), 'Test City');
    await tester.enterText(find.widgetWithText(TextField, 'dd/mm/yyyy'), '25');

    // Close keyboard if blocking or scroll to find the button
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    // Tap REGISTER button
    var registerButton = find.widgetWithText(ElevatedButton, 'REGISTER');
    if (registerButton.evaluate().isEmpty) {
      registerButton = find.text('REGISTER');
    }
    
    // Scroll down to make button visible
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    
    // Ensure button is visible before tapping
    await tester.tap(registerButton);
    
    // Wait for the navigation to complete
    await tester.pumpAndSettle();
    
    // Confirm DashboardScreen is displayed
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
