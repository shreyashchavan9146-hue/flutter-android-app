
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'trip_page.dart';
class TripListPage extends StatelessWidget {
  const TripListPage({super.key});

  Future<Map<String, dynamic>?> getBooking(String bookingId) async {
    final doc = await FirebaseFirestore.instance
        .collection('bookings')
        .doc(bookingId)
        .get();

    return doc.data();
  }

  Future<void> deleteTrip(
    BuildContext context,
    String tripId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip'),
        content: const Text('Are you sure you want to delete this trip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('trips')
          .doc(tripId)
          .delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip deleted successfully')),
        );
      }
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip List'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('trips')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final trips = snapshot.data?.docs ?? [];

          if (trips.isEmpty) {
            return const Center(
              child: Text(
                'No Trips Found',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: trips.length,
            itemBuilder: (context, index) {
              final trip = trips[index];
              final data = trip.data();

              final bookingId = data['bookingId'] as String? ?? '';
              final status = data['status'] as String? ?? 'Not Started';

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FutureBuilder<Map<String, dynamic>?>(
                        future: getBooking(bookingId),
                        builder: (context, bookingSnapshot) {
                          final booking = bookingSnapshot.data;

                          return Text(
                            bookingSnapshot.connectionState ==
                                    ConnectionState.waiting
                                ? 'Loading booking...'
                                : '${booking?['customerName'] ?? 'Booking not found'} - ${booking?['vehicleNumber'] ?? ''}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
                      const Divider(),

                      Text('Starting KM: ${data['startKm'] ?? 0}'),
                      Text('Ending KM: ${data['endKm'] ?? 0}'),

                      const SizedBox(height: 5),

                      Text(
                        'Total Running KM: ${data['totalKm'] ?? 0} KM',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text('Diesel: ${data['dieselLitres'] ?? 0} Litres'),
                      Text('Diesel Cost: ₹${data['dieselCost'] ?? 0}'),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          const Text(
                            'Status: ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Chip(
                            label: Text(
                              status,
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: statusColor(status),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Edit Trip',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TripPage(
          tripId: trip.id,
          existingData: data,
        ),
                                ),
                              );
                          },
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),
                      ),
                      IconButton(
                        tooltip: 'Delete Trip',
                        onPressed: () => deleteTrip(context, trip.id),
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                      ), 
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
