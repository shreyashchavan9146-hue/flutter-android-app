
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'booking_page.dart';

class BookingListPage extends StatelessWidget {
  const BookingListPage({super.key});

  Future<void> deleteBooking(
    BuildContext context,
    String bookingId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Booking?'),
        content: const Text(
          'Are you sure you want to delete this booking?',
        ),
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
      try {
        await FirebaseFirestore.instance
            .collection('bookings')
            .doc(bookingId)
            .delete();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking deleted successfully'),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Bookings'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final bookings = snapshot.data!.docs;

          if (bookings.isEmpty) {
            return const Center(
              child: Text(
                'No bookings found',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,

            itemBuilder: (context, index) {
              final doc = bookings[index];
              final data =
                  doc.data() as Map<String, dynamic>;

              final journeyDate =
                  (data['journeyDate'] as Timestamp).toDate();

              final totalFare =
                  (data['totalFare'] as num).toDouble();

              final advance =
                  (data['advance'] as num).toDouble();

              final balance =
                  (data['balance'] as num).toDouble();

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 14),

                child: Padding(
                  padding: const EdgeInsets.all(14),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        data['customerName'] ??
                            'Unknown Customer',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Mobile: ${data['phone'] ?? '-'}',
                      ),

                      Text(
                        'Pickup: ${data['pickup'] ?? '-'}',
                      ),

                      Text(
                        'Drop: ${data['drop'] ?? '-'}',
                      ),

                      Text(
                        'Vehicle: ${data['vehicleNumber'] ?? '-'}',
                      ),

                      Text(
                        'Journey Date: ${journeyDate.day}/${journeyDate.month}/${journeyDate.year}',
                      ),

                      const Divider(),

                      Text(
                        'Total Fare: ₹${totalFare.toStringAsFixed(2)}',
                      ),

                      Text(
                        'Advance: ₹${advance.toStringAsFixed(2)}',
                      ),

                      Text(
                        'Balance: ₹${balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),

                      Text(
                        'Status: ${data['status'] ?? 'Pending'}',
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.end,

                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                            ),
                            label: const Text('Edit'),

                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      BookingPage(
                                    bookingId: doc.id,
                                    existingData: data,
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(width: 10),

                          OutlinedButton.icon(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            label: const Text('Delete'),

                            onPressed: () {
                              deleteBooking(
                                context,
                                doc.id,
                              );
                            },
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
