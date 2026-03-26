import 'package:flutter/material.dart';
import 'package:flutter_healthcare_app/src/theme/light_color.dart';

class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, String>> mockHistory = [
    {
      'type': 'Appointment',
      'title': 'Consultation with Dr. Sarah Connor',
      'subtitle': 'Cardiologist - City Medical Center',
      'date': '20/03/2026',
      'status': 'Completed',
      'icon': 'calendar_today'
    },
    {
      'type': 'Lab Test',
      'title': 'Complete Blood Count (CBC)',
      'subtitle': 'Lab ID: LAB-9821',
      'date': '15/03/2026',
      'status': 'Result Ready',
      'icon': 'biotech'
    },
    {
      'type': 'Pharmacy',
      'title': 'Order #ORD-4421',
      'subtitle': 'Medicine: Amoxicillin, Paracetamol',
      'date': '10/03/2026',
      'status': 'Delivered',
      'icon': 'local_pharmacy'
    },
    {
      'type': 'Emergency',
      'title': 'SOS Alert Triggered',
      'subtitle': 'Location: 12.9716, 77.5946',
      'date': '05/03/2026',
      'status': 'Resolved',
      'icon': 'error'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorResources.themered,
        title: Text('History',
        style: TextStyle(
          color: ColorResources.white,
          fontSize: 18
        ),),
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: body(context),
    );
  }

  Widget body(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: mockHistory.isEmpty
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Image.asset(
                    'assets/icon-sad.png',
                    width: 40,
                    height: 40,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Text(
                    'No history found',
                    style: TextStyle(
                        color: ColorResources.lightblack.withValues(alpha: 0.7),
                        fontSize: 18),
                  ),
                ),
              ],
            )
          : ListView.builder(
              itemCount: mockHistory.length,
              padding: EdgeInsets.symmetric(vertical: 10),
              itemBuilder: (context, index) {
                final item = mockHistory[index];
                return _historyItem(item);
              },
            ),
    );
  }

  Widget _historyItem(Map<String, String> item) {
    IconData getIcon(String? iconName) {
      switch (iconName) {
        case 'calendar_today': return Icons.calendar_today;
        case 'biotech': return Icons.biotech;
        case 'local_pharmacy': return Icons.local_pharmacy;
        case 'error': return Icons.error;
        default: return Icons.history;
      }
    }

    Color getStatusColor(String? status) {
      switch (status) {
        case 'Completed': return Colors.green;
        case 'Result Ready': return Colors.blue;
        case 'Delivered': return Colors.orange;
        case 'Resolved': return Colors.green;
        default: return Colors.grey;
      }
    }

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: EdgeInsets.all(12),
        leading: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: ColorResources.themered.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(getIcon(item['icon']), color: ColorResources.themered),
        ),
        title: Text(
          item['title'] ?? '',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(item['subtitle'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item['date'] ?? '', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: getStatusColor(item['status']).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    item['status'] ?? '',
                    style: TextStyle(
                      color: getStatusColor(item['status']),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
