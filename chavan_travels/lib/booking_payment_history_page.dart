
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BookingPaymentHistoryPage extends StatefulWidget {
  const BookingPaymentHistoryPage({super.key});

  @override
  State<BookingPaymentHistoryPage> createState() =>
      _BookingPaymentHistoryPageState();
}

class _BookingPaymentHistoryPageState
    extends State<BookingPaymentHistoryPage> {
  String? selectedBookingId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment History'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('bookings')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final bookings = snapshot.data!.docs;

                return DropdownButtonFormField<String>(
                  initialValue: selectedBookingId,
                  decoration: const InputDecoration(
                    labelText: 'Select Booking',
                    border: OutlineInputBorder(),
                  ),
                  items: bookings.map((doc) {
                    final data =
                        doc.data() as Map<String, dynamic>;

                    return DropdownMenuItem<String>(
                      value: doc.id,
                      child: Text(
                        '${data['customerName'] ?? 'Customer'} - '
                        '${data['vehicleNumber'] ?? 'Vehicle'}',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedBookingId = value;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            Expanded(
              child: selectedBookingId == null
                  ? const Center(
                      child: Text('Please select a booking'),
                    )
                  : StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('bookings')
                          .doc(selectedBookingId)
                          .collection('payments')
                          .orderBy(
                            'paymentDate',
                            descending: true,
                          )
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Text('Error: ${snapshot.error}');
                        }

                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final payments = snapshot.data!.docs;

                        if (payments.isEmpty) {
                          return const Center(
                            child: Text('No payment history found'),
                          );
                        }

                        return ListView.builder(
                          itemCount: payments.length,
                          itemBuilder: (context, index) {
                            final data = payments[index].data()
                                as Map<String, dynamic>;

                            final amount = data['amount'] ?? 0;
                            final date = data['paymentDate'];

                            String dateText = 'Date unavailable';

                            if (date is Timestamp) {
                              dateText =
                                  '${date.toDate().day}/'
                                  '${date.toDate().month}/'
                                  '${date.toDate().year}';
                            }

                            return Card(
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.payment),
                                ),
                                title: Text(
                                  '₹${amount.toString()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Mode: ${data['paymentMode'] ?? 'N/A'}\n'
                                  'Date: $dateText\n'
                                  'Note: ${data['note'] ?? '-'}',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
