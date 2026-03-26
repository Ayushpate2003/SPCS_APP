import 'package:flutter/material.dart';
import 'package:flutter_healthcare_app/src/theme/light_color.dart';
import 'package:provider/provider.dart';
import '../../viewModel/supabase_auth_view_model.dart';
import '../login_page.dart';

class _MockDelivery {
  final String orderId;
  final String patientName;
  final String medicineItem;
  final String pickupAddress;
  final String deliveryAddress;

  const _MockDelivery({
    required this.orderId,
    required this.patientName,
    required this.medicineItem,
    required this.pickupAddress,
    required this.deliveryAddress,
  });
}

final List<_MockDelivery> _mockDeliveries = [
  _MockDelivery(
    orderId: '#ORD-7841',
    patientName: 'Ayush Patel',
    medicineItem: 'Amoxicillin 500mg x 10',
    pickupAddress: '12, MG Road, Nashik',
    deliveryAddress: '43, Johnson Heights, Nashik',
  ),
  _MockDelivery(
    orderId: '#ORD-7842',
    patientName: 'Priya Desai',
    medicineItem: 'Metformin 850mg x 30',
    pickupAddress: '7, Station Road, Pune',
    deliveryAddress: '92, Shastri Nagar, Pune',
  ),
  _MockDelivery(
    orderId: '#ORD-7843',
    patientName: 'Rahul Sharma',
    medicineItem: 'Vitamin D3 1000IU x 60',
    pickupAddress: '5, Tilak Marg, Mumbai',
    deliveryAddress: '18, Andheri West, Mumbai',
  ),
  _MockDelivery(
    orderId: '#ORD-7844',
    patientName: 'Sneha Joshi',
    medicineItem: 'Atorvastatin 40mg x 14',
    pickupAddress: '3, Civil Lines, Nagpur',
    deliveryAddress: '56, Dharampeth, Nagpur',
  ),
  _MockDelivery(
    orderId: '#ORD-7845',
    patientName: 'Vikram Nair',
    medicineItem: 'Aspirin 75mg x 30',
    pickupAddress: '22, Race Course Rd, Bangalore',
    deliveryAddress: '10, Indiranagar, Bangalore',
  ),
];

class DeliveryHomePage extends StatefulWidget {
  @override
  _DeliveryHomePageState createState() => _DeliveryHomePageState();
}

class _DeliveryHomePageState extends State<DeliveryHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        leading: Icon(
          Icons.menu,
          color: ColorResources.lightblack.withValues(alpha: 0.7),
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
        ],
        centerTitle: true,
        title: Text(
          'Deliveries',
          style: TextStyle(
              color: ColorResources.lightblack.withValues(alpha: 0.7), fontSize: 18),
        ),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15.0, top: 15),
              child: Text(
                'Hello',
                style: TextStyle(color: ColorResources.grey, fontSize: 14),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 15.0, top: 5),
              child: Text(
                'Delivery Agent',
                style: TextStyle(
                    color: ColorResources.lightblack,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            deliveryRequest(context)
          ],
        ),
      ),
    );
  }

  Widget deliveryRequest(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 15.0, top: 15, bottom: 10),
          child: Text(
            'Delivery Requests (${_mockDeliveries.length})',
            style: TextStyle(
                color: ColorResources.themered,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height - 200,
          child: ListView.builder(
              shrinkWrap: true,
              itemCount: _mockDeliveries.length,
              itemBuilder: (context, index) {
                final delivery = _mockDeliveries[index];
                return Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, bottom: 10),
                  child: Container(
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
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 10.0, bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: Text(
                                    delivery.medicineItem,
                                    style: TextStyle(
                                        color: ColorResources.lightblack,
                                        fontSize: 13),
                                  ),
                                ),
                              ),
                              Container(
                                height: 30,
                                width: 30,
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  color: ColorResources.white,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(100)),
                                  border: Border.all(
                                      color: ColorResources.themered),
                                  boxShadow: [
                                    BoxShadow(
                                      color: ColorResources.lightblack
                                          .withValues(alpha: 0.3),
                                      spreadRadius: 1,
                                      blurRadius: 15,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.local_pharmacy,
                                    color: ColorResources.themered,
                                    size: 18,
                                  ),
                                ),
                              ),
                              Text(
                                delivery.orderId,
                                style: TextStyle(
                                    color: ColorResources.lightblack,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 8),
                            ],
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(left: 15.0, bottom: 6),
                          child: Row(
                            children: [
                              Icon(Icons.person,
                                  size: 14, color: ColorResources.grey),
                              SizedBox(width: 4),
                              Text(
                                'Patient: ${delivery.patientName}',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: ColorResources.lightblack),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 15.0, right: 15, bottom: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      Icon(Icons.upload_rounded,
                                          size: 14,
                                          color: ColorResources.themered),
                                      SizedBox(width: 4),
                                      Text('Pickup',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: ColorResources.lightblack,
                                              fontWeight: FontWeight.w600)),
                                    ]),
                                    Text(
                                      delivery.pickupAddress,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: ColorResources.lightblack
                                              .withValues(alpha: 0.6)),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      Icon(Icons.download_rounded,
                                          size: 14, color: Colors.green),
                                      SizedBox(width: 4),
                                      Text('Delivery',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: ColorResources.lightblack,
                                              fontWeight: FontWeight.w600)),
                                    ]),
                                    Text(
                                      delivery.deliveryAddress,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: ColorResources.lightblack
                                              .withValues(alpha: 0.6)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: MediaQuery.of(context).size.width,
                          height: 44,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(10),
                                  bottomRight: Radius.circular(10)),
                              color: ColorResources.themered),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              TextButton(
                                onPressed: () {},
                                child: Text(
                                  'Decline',
                                  style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                  width: 1,
                                  height: 28,
                                  color: Colors.white30),
                              TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: Colors.green[700],
                                      content: Text(
                                          'Order ${delivery.orderId} accepted!'),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Accept',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
        )
      ],
    );
  }
}
