
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class VehicleReportsPage extends StatelessWidget {
  const VehicleReportsPage({super.key});

  double toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle-wise Reports'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .snapshots(),
        builder: (context, bookingSnapshot) {
          if (bookingSnapshot.hasError) {
            return const Center(child: Text('Error loading bookings'));
          }

          if (!bookingSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final bookings = <String, String>{};

          for (var doc in bookingSnapshot.data!.docs) {
            final data = doc.data();
            final vehicleNumber =
                data['vehicleNumber']?.toString() ?? '';

            if (vehicleNumber.isNotEmpty) {
              bookings[doc.id] = vehicleNumber;
            }
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('trips')
                .snapshots(),
            builder: (context, tripSnapshot) {
              if (tripSnapshot.hasError) {
                return const Center(child: Text('Error loading trips'));
              }

              if (!tripSnapshot.hasData) {
                return const Center(
                    child: CircularProgressIndicator());
              }

              final Map<String, Map<String, dynamic>> reports = {};

              for (var doc in tripSnapshot.data!.docs) {
                final data = doc.data();

                final bookingId = data['bookingId']?.toString();
                final vehicleNumber = bookings[bookingId];

                if (vehicleNumber == null) continue;

                reports.putIfAbsent(vehicleNumber, () {
                  return {
                    'totalTrips': 0,
                    'totalKm': 0.0,
                    'dieselLitres': 0.0,
                    'dieselCost': 0.0,
                  };
                });

                reports[vehicleNumber]!['totalTrips'] =
                    (reports[vehicleNumber]!['totalTrips'] as int) + 1;

                reports[vehicleNumber]!['totalKm'] =
                    toDouble(reports[vehicleNumber]!['totalKm']) +
                    toDouble(data['totalKm']);

                reports[vehicleNumber]!['dieselLitres'] =
                    toDouble(reports[vehicleNumber]!['dieselLitres']) +
                    toDouble(data['dieselLitres']);

                reports[vehicleNumber]!['dieselCost'] =
                    toDouble(reports[vehicleNumber]!['dieselCost']) +
                    toDouble(data['dieselCost']);
              }

              if (reports.isEmpty) {
                return const Center(
                  child: Text('No vehicle trip records found.'),
                );
              }

              return ListView(
                padding: const EdgeInsets.all(12),
                children: reports.entries.map((entry) {
                  final vehicleNumber = entry.key;
                  final data = entry.value;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.directions_bus,
                                color: Colors.blue,
                                size: 30,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  vehicleNumber,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 25),
                          reportRow(
                            'Total Trips',
                            '${data['totalTrips']}',
                          ),
                          reportRow(
                            'Total Running KM',
                            '${toDouble(data['totalKm']).toStringAsFixed(0)} KM',
                          ),
                          reportRow(
                            'Total Diesel Used',
                            '${toDouble(data['dieselLitres']).toStringAsFixed(2)} L',
                          ),
                          reportRow(
                            'Total Diesel Cost',
                            '₹${toDouble(data['dieselCost']).toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          );
        },
      ),
    );
  }

  Widget reportRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
