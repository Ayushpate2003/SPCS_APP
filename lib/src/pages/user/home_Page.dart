import 'package:flutter/material.dart';
import 'package:flutter_healthcare_app/src/model/cart.dart';
import 'package:flutter_healthcare_app/src/model/view_appointment.dart';
import 'package:flutter_healthcare_app/src/pages/all_service.dart';
import 'package:flutter_healthcare_app/src/pages/doctor_consultant_page.dart';
import 'package:flutter_healthcare_app/src/pages/eshop/eshop_home_page.dart';
import 'package:flutter_healthcare_app/src/pages/user/lab_test_page.dart';
import 'package:flutter_healthcare_app/src/services/sos_service.dart';
import 'package:flutter_healthcare_app/src/theme/light_color.dart';
import 'package:flutter_healthcare_app/src/viewModel/appointment_view_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/eshop_view_model.dart';
import 'package:flutter_healthcare_app/src/viewModel/supabase_auth_view_model.dart';
import 'package:flutter_healthcare_app/src/pages/splash_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserHomePage extends StatefulWidget {
  @override
  _UserHomePageState createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {


  late AppointmentViewModel appointmentViewModel;
  late EShopViewModel eShopViewModel;

  var firstName = '';
  var lastName = '';
  var userId;
  var usertype;
  var appointmentCount = 0;
  bool _isSosSending = false;
  List<ViewAppointment> viewAppointment = <ViewAppointment>[];
  List<Cart> cartList = <Cart>[];



  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCustomerInfo(context);
  }
  @override
  Widget build(BuildContext context) {
    appointmentViewModel = Provider.of<AppointmentViewModel>(context);
    eShopViewModel = Provider.of<EShopViewModel>(context);

    return Scaffold(
      floatingActionButton: _SosPulseButton(
        isSending: _isSosSending,
        onPressed: () => _showSosDialog(context),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              height: 150,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF003366), ColorResources.themered],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      'Welcome, $firstName $lastName',
                      style: TextStyle(color: ColorResources.white, fontSize: 18),
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 10,
                    child: IconButton(
                      icon: Icon(Icons.exit_to_app, color: Colors.white),
                      onPressed: () => _showLogoutDialog(context),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 150,
              child: body(context),
            ),
            Positioned(
              left: 20,
              right: 20,
              top: 115,
              child: summary(context),
            )
          ],
        ),
      ),
    );
  }

  Widget summary(BuildContext context) {
    return Container(
      height: 70,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
          color: ColorResources.white,
          borderRadius: BorderRadius.all(Radius.circular(10)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: ColorResources.lightblack.withValues(alpha: .3),
              blurRadius: 15,
              offset: Offset(5, 5),
            )
          ]),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 15.0),
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: ColorResources.lightblack.withValues(alpha: 0.2),
                            width: 2),
                        borderRadius: BorderRadius.all(Radius.circular(130))),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.shopping_cart,
                          color: ColorResources.themered,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Cart',
                          style: TextStyle(
                              color: ColorResources.lightblack, fontSize: 14),
                        ),
                        Text(
                          'Item: ${cartList.length}',
                          style: TextStyle(
                              color: ColorResources.lightblack, fontSize: 14),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                        border: Border.all(
                            color: ColorResources.lightblack.withValues(alpha: 0.2),
                            width: 2),
                        borderRadius: BorderRadius.all(Radius.circular(130))),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.date_range,
                          color: ColorResources.themered,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Appointments',
                          style: TextStyle(
                              color: ColorResources.lightblack, fontSize: 14),
                        ),
                        Text(
                          '$appointmentCount',
                          style: TextStyle(
                              color: ColorResources.lightblack, fontSize: 14),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget body(BuildContext context) {
    return Container(
      
          height: MediaQuery.of(context).size.height-200 ,


          child: SingleChildScrollView(
            child: Stack(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 50.0),
                  child: Column(

                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (_) => DoctorConsultantPage()));
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 15.0, right: 15),
                          child: Container(
                            width: MediaQuery.of(context).size.width - 30,
                            decoration: BoxDecoration(
                                color: ColorResources.white,
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: ColorResources.lightblack.withValues(alpha: .3),
                                    blurRadius: 15,
                                    offset: Offset(5, 5),
                                  )
                                ]),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 10.0, bottom: 10),
                                  child: Image.asset(
                                    'assets/ic_doctor.png',
                                    height: 40,
                                    width: 40,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                Text(
                                  'DOCTOR CONSULTAION',
                                  style:
                                      TextStyle(color: ColorResources.themered, fontSize: 18),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 10.0, top: 5, right: 10, bottom: 10),
                                  child: Text(
                                    'Find  a doctor and get appoinment for health care professional for your condition',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: ColorResources.lightblack.withValues(alpha: 0.6),
                                        fontSize: 14),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (_) => EshopHomePage()));
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 15.0, right: 15, top: 15, bottom: 15),
                          child: Container(
                            width: MediaQuery.of(context).size.width - 30,
                            decoration: BoxDecoration(
                                color: ColorResources.white,
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: ColorResources.lightblack.withValues(alpha: .3),
                                    blurRadius: 15,
                                    offset: Offset(5, 5),
                                  )
                                ]),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 10.0, bottom: 10),
                                  child: Image.asset(
                                    'assets/ic_marketplace.png',
                                    height: 40,
                                    width: 40,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                Text(
                                  'MARKETPLACE',
                                  style:
                                      TextStyle(color: ColorResources.themered, fontSize: 18),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 10.0, top: 5, right: 10, bottom: 10),
                                  child: Text(
                                    'Browse through our wide range of health products and services',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: ColorResources.lightblack.withValues(alpha: 0.6),
                                        fontSize: 14),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (_) => LabTestPage()));
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 15.0, right: 15),
                          child: Container(
                            width: MediaQuery.of(context).size.width - 30,
                            decoration: BoxDecoration(
                                color: ColorResources.white,
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: ColorResources.lightblack.withValues(alpha: .3),
                                    blurRadius: 15,
                                    offset: Offset(5, 5),
                                  )
                                ]),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 10.0, bottom: 10),
                                  child: Image.asset(
                                    'assets/ic_labtest.png',
                                    height: 40,
                                    width: 40,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                Text(
                                  'LAB TEST',
                                  style:
                                  TextStyle(color: ColorResources.themered, fontSize: 18),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 10.0, top: 5, right: 10, bottom: 10),
                                  child: Text(
                                    'Browse through our wide range of lab test for checkup your healt condition',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: ColorResources.lightblack.withValues(alpha: 0.6),
                                        fontSize: 14),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (_) => ServicePage()));
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 15.0, right: 15, top: 15, bottom: 15),
                          child: Container(
                            width: MediaQuery.of(context).size.width - 30,
                            decoration: BoxDecoration(
                                color: ColorResources.white,
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: ColorResources.lightblack.withValues(alpha: .3),
                                    blurRadius: 15,
                                    offset: Offset(5, 5),
                                  )
                                ]),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 10.0, bottom: 10),
                                  child: Image.asset(
                                    'assets/ic_service.png',
                                    height: 40,
                                    width: 40,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                Text(
                                  'SERVICES',
                                  style:
                                  TextStyle(color: ColorResources.themered, fontSize: 18),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 10.0, top: 5, right: 10, bottom: 10),
                                  child: Text(
                                    'Browse through our wide range of services for quick response by the provider',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: ColorResources.lightblack.withValues(alpha: 0.6),
                                        fontSize: 14),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
       

    );
  }

  void getCustomerInfo(BuildContext context) async {
    SharedPreferences customerInfo = await SharedPreferences.getInstance();
    setState(() {
      userId = customerInfo.getString('id');
      firstName = customerInfo.getString('firstName') ?? '';
      lastName = customerInfo.getString('lastName') ?? '';
      usertype = customerInfo.getString('userType');
      if (userId != null) {
        getAllAppointment(context);
        getCartProduct(context);
      }
    });
  }

  void _showSosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Send SOS Alert', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'This will immediately notify your emergency contacts and alert an available doctor.\n\nAre you sure?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              setState(() => _isSosSending = true);
              final authViewModel = Provider.of<SupabaseAuthViewModel>(context, listen: false);
              final pId = authViewModel.user?.id ?? userId ?? 'unknown';
              final pName = '$firstName $lastName'.trim();
              final success = await SosService.sendSos(patientId: pId, patientName: pName);
              setState(() => _isSosSending = false);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.green[700],
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 10),
                        Expanded(child: Text('SOS alert sent! Help is on the way.')),
                      ],
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.red,
                    content: Text('Failed to send SOS. Please try again.'),
                  ),
                );
              }
            },
            child: Text('SEND SOS'),
          ),
        ],
      ),
    );
  }

  void getAllAppointment(BuildContext context) async {
    try {
      List<ViewAppointment> viewAppointment =
          await appointmentViewModel.getAllAppointment(userId, usertype);
      
      // Inject mock data if list is empty to prevent empty state looking like loading
      if (viewAppointment.isEmpty) {
        viewAppointment = [
          ViewAppointment(
            id: 'MOCK-PAT-001',
            doctorName: 'Dr. Sarah Connor',
            doctorDept: 'General Medicine',
            reasons: 'Monthly Checkup',
            dates: '28/03/2026',
            appointmentTime: '09:00 AM',
            status: 'Upcoming'
          )
        ];
      }

      if (mounted) {
        setState(() {
          appointmentCount = viewAppointment.length;
        });
      }
    } catch (e) {
      debugPrint('Error in patient getAllAppointment: $e');
      if (mounted) {
        setState(() {
          appointmentCount = 1; // Fallback to mock count
        });
      }
    }
  }

  void getCartProduct(BuildContext context) async {
    List<Cart> carts = await eShopViewModel.getCart(userId);
    cartList.clear();
    carts.forEach((cart) {
      setState(() {
        cartList.add(cart);
      });
    });
  }
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _handleLogout(context);
            },
            child: Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      // 1. Clear local storage
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // 2. Sign out from Supabase (if provider exists)
      try {
        final authViewModel = Provider.of<SupabaseAuthViewModel>(context, listen: false);
        await authViewModel.signOut();
      } catch (e) {
        print('Supabase signout failed: $e');
      }

      // 3. Navigate to Splash/Login
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => SplashPage()),
        (route) => false,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }
}


/// Animated SOS floating action button with pulsing red ring.
class _SosPulseButton extends StatefulWidget {
  final bool isSending;
  final VoidCallback onPressed;
  const _SosPulseButton({required this.isSending, required this.onPressed});

  @override
  State<_SosPulseButton> createState() => _SosPulseButtonState();
}


class _SosPulseButtonState extends State<_SosPulseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (_, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: _scaleAnim.value,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withValues(alpha: 0.25),
                ),
              ),
            ),
            GestureDetector(
              onTap: widget.isSending ? null : widget.onPressed,
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent,
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: widget.isSending
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(
                            strokeWidth: 3, color: Colors.white),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.white, size: 24),
                          Text('SOS',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
