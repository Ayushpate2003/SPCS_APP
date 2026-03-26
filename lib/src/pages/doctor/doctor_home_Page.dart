import 'package:flutter/material.dart';
import 'package:flutter_healthcare_app/src/model/data.dart';
import 'package:flutter_healthcare_app/src/model/patient_appointment.dart';
import 'package:flutter_healthcare_app/src/pages/doctor/all_patient_details.dart';
import 'package:intl/intl.dart';
import 'package:flutter_healthcare_app/src/theme/light_color.dart';
import 'package:flutter_healthcare_app/src/viewModel/patient_appointment_View_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../viewModel/supabase_auth_view_model.dart';
import '../login_page.dart';

class DoctorHomePage extends StatefulWidget {
  @override
  _DoctorHomePageState createState() => _DoctorHomePageState();
}

class _DoctorHomePageState extends State<DoctorHomePage> {
  var selected = 'Upcoming';
  var isLoading = true;
  var isNotFound = false;
  String? id;
  String? userType;
  String firstName = '';
  String lastName = '';

  List<PatientAppointment> patientAppointmentList = [];

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure Provider is accessible via context if needed,
    // although getCustomerInfo uses SharedPreferences first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getCustomerInfo();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: Icon(
          Icons.menu,
          color: ColorResources.lightblack,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15.0, top: 12, bottom: 12),
            child: GestureDetector(
              onTap: () async {
                final authViewModel = Provider.of<SupabaseAuthViewModel>(context, listen: false);
                await authViewModel.signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                  (route) => false,
                );
              },
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: ColorResources.white,
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                  boxShadow: [
                    BoxShadow(
                      color: ColorResources.lightblack.withValues(alpha: 0.3),
                      spreadRadius: 1,
                      blurRadius: 15,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.logout,
                    color: ColorResources.themered,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 15.0, top: 12, bottom: 12),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: ColorResources.white,
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                  boxShadow: [
                    BoxShadow(
                      color: ColorResources.lightblack.withValues(alpha: 0.3),
                      spreadRadius: 1,
                      blurRadius: 15,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.notifications_none,
                    color: ColorResources.themered,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: <Widget>[
              SliverList(
                delegate: SliverChildListDelegate(
                  [
                    headerText(context),
                    categoryAndFilter(context),
                    appointMentStaus(context),
                  ],
                ),
              ),
              getAppointmentList(context)
            ],
          ),
          if (isLoading) loading(context),
          if (isNotFound) notFound(context),
        ],
      ),
    );
  }

  Widget headerText(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello',
            style: TextStyle(fontSize: 20, color: ColorResources.grey),
          ),
          Text(
            '$firstName $lastName',
            style: TextStyle(
              fontSize: 20,
              color: ColorResources.black,
            ),
          )
        ],
      ),
    );
  }

  Widget categoryAndFilter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0, bottom: 10),
      child: Container(
        width: MediaQuery.of(context).size.width,
        color: ColorResources.lightblack.withValues(alpha: 0.1),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Wrap(
            direction: Axis.horizontal,
            alignment: WrapAlignment.center,
            spacing: 20.0,
            children: <Widget>[
              _categoryItem('Upcoming'),
              _categoryItem('Re-schedule'),
              _categoryItem('Canceld'),
              _categoryItem('Completed'),
              searchField(context)
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryItem(String category) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selected = category;
        });
      },
      child: Text(category,
          style: TextStyle(
            decoration: TextDecoration.none,
            color: selected == category ? ColorResources.themered : Colors.black54,
            fontSize: 14,
          )),
    );
  }

  Widget searchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0, bottom: 10),
      child: Container(
        height: 55,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(13)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: ColorResources.lightblack.withValues(alpha: .3),
              blurRadius: 15,
              offset: Offset(5, 5),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width - 130,
              child: TextField(
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  border: InputBorder.none,
                  hintText: "Search by appointment id",
                  hintStyle: TextStyle(color: ColorResources.grey),
                ),
              ),
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                      onTap: () {},
                      child: Icon(Icons.filter_list, color: ColorResources.themered)),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Icon(Icons.search, color: ColorResources.themered),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget appointMentStaus(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 5),
          child: Text(
            'Today\'s appointment',
            style: TextStyle(color: ColorResources.lightblack, fontSize: 18),
          ),
        ),
        Container(
          height: 3,
          width: MediaQuery.of(context).size.width,
          color: ColorResources.lightblack.withValues(alpha: 0.1),
        )
      ],
    );
  }

  Widget getAppointmentList(BuildContext context) {
    return SliverList(
        delegate: SliverChildBuilderDelegate(
      (context, index) {
        final appointment = patientAppointmentList[index];
        
        // Safe date parsing
        String formattedDate = 'N/A';
        try {
          if (appointment.dates != null) {
            formattedDate = DateFormat('dd MMM yyyy').format(
              DateFormat("dd/MM/yyyy").parse(appointment.dates!)
            );
          }
        } catch (e) {
          formattedDate = appointment.dates ?? 'N/A';
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => ALlPatientDetails(patientAppointmentList, index)));
          },
          child: Container(
            decoration: BoxDecoration(
              color: ColorResources.white,
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
                                child: Text(
                                  formattedDate,
                                  style: TextStyle(
                                      color: ColorResources.themered,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Text(
                                appointment.appointmentTime ?? '',
                                style: TextStyle(
                                  color: ColorResources.black,
                                  fontSize: 12,
                                ),
                              )
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 60,
                          color: ColorResources.lightblack.withValues(alpha: 0.2),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appointment.patientName ?? '',
                                  style: TextStyle(
                                    color: ColorResources.black,
                                    fontSize: 18,
                                  ),
                                ),
                                Text(
                                  '#${appointment.id}',
                                  style: TextStyle(
                                    color: ColorResources.themered,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${appointment.gender}. ${appointment.age} years',
                                  style: TextStyle(
                                    color: ColorResources.grey,
                                    fontSize: 14,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10.0),
                                  child: Text(
                                    '${appointment.reasons}',
                                    style: TextStyle(
                                      color: ColorResources.black,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                    Divider(
                      height: 5,
                      color: ColorResources.lightblack.withValues(alpha: 0.1),
                    ),
                  ],
                ),
                Positioned(
                  right: 5,
                  top: 5,
                  child: Text(
                    'New',
                    style: TextStyle(color: ColorResources.themered, fontSize: 14),
                  ),
                ),
                Positioned(
                  bottom: 5,
                  right: 5,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: 10.0,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'CANCEL',
                          style: TextStyle(color: ColorResources.themered, fontSize: 12),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Text(
                            'RE-SCHEDULE',
                            style: TextStyle(color: ColorResources.lightblack, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
      childCount: patientAppointmentList.length,
    ));
  }

  Widget loading(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      color: ColorResources.white.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
              color: ColorResources.white,
              borderRadius: BorderRadius.all(Radius.circular(15)),
              boxShadow: [
                BoxShadow(
                  color: ColorResources.lightblack.withValues(alpha: 0.2),
                  spreadRadius: 1,
                  blurRadius: 15,
                  offset: Offset(0, 1),
                ),
              ]),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              child: Image.asset(
                'assets/loading.gif',
                height: 300,
                width: 300,
                fit: BoxFit.fill,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget notFound(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      color: ColorResources.white.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
              color: ColorResources.white,
              borderRadius: BorderRadius.all(Radius.circular(15)),
              boxShadow: [
                BoxShadow(
                  color: ColorResources.lightblack.withValues(alpha: 0.2),
                  spreadRadius: 1,
                  blurRadius: 15,
                  offset: Offset(0, 1),
                ),
              ]),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              child: Image.asset(
                'assets/no_item.png',
                height: 80,
                width: 80,
                fit: BoxFit.fill,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> getCustomerInfo() async {
    SharedPreferences customerInfo = await SharedPreferences.getInstance();
    setState(() {
      id = customerInfo.getString('id');
      userType = customerInfo.getString('userType');
      firstName = customerInfo.getString('firstName') ?? '';
      lastName = customerInfo.getString('lastName') ?? '';
    });

    if (id != null) {
      getAllPatientAppointment();
    } else {
      setState(() {
        isLoading = false;
        isNotFound = true;
      });
    }
  }

  Future<void> getAllPatientAppointment() async {
    try {
      final viewModel = Provider.of<PatientAppointmentViewModel>(context, listen: false);
      List<PatientAppointment> viewAppointment = await viewModel.getAllPatientAppointment(id.toString());

      if (mounted) {
        setState(() {
          patientAppointmentList.clear();
          
          // Add Mock Data for testing/verification as requested
          if (viewAppointment.isEmpty) {
            patientAppointmentList.add(PatientAppointment(
              id: 'MOCK-001',
              patientName: 'John Doe',
              dates: '27/03/2026',
              appointmentTime: '10:00 AM',
              gender: 'Male',
              age: '34',
              reasons: 'General Checkup',
              status: 'Upcoming'
            ));
            patientAppointmentList.add(PatientAppointment(
              id: 'MOCK-002',
              patientName: 'Jane Smith',
              dates: '27/03/2026',
              appointmentTime: '11:30 AM',
              gender: 'Female',
              age: '28',
              reasons: 'Follow-up Consultation',
              status: 'Upcoming'
            ));
          } else {
            patientAppointmentList.addAll(viewAppointment);
          }
          
          isNotFound = patientAppointmentList.isEmpty;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          isNotFound = true;
        });
      }
      print('Error fetching appointments: $e');
    }
  }
}
