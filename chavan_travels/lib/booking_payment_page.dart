
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BookingPaymentPage extends StatefulWidget {
  const BookingPaymentPage({super.key});

  @override
  State<BookingPaymentPage> createState() =>
      _BookingPaymentPageState();
}

class _BookingPaymentPageState
    extends State<BookingPaymentPage> {
  String? selectedBookingId;
  String paymentMode = 'Cash';

  final amountController = TextEditingController();
  final noteController = TextEditingController();

  bool isSaving = false;

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> savePayment() async {
    if (selectedBookingId == null ||
        amountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select booking and enter amount'),
        ),
      );
      return;
    }

    final paymentAmount =
        double.tryParse(amountController.text.trim());

    if (paymentAmount == null || paymentAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid payment amount'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final bookingRef = FirebaseFirestore.instance
          .collection('bookings')
          .doc(selectedBookingId);

      await FirebaseFirestore.instance.runTransaction(
        (transaction) async {
          final bookingSnapshot =
              await transaction.get(bookingRef);

          if (!bookingSnapshot.exists) {
            throw Exception('Booking not found');
          }

          final data = bookingSnapshot.data()!;

          final totalFare =
              (data['totalFare'] as num?)?.toDouble() ?? 0;

          final currentPaid =
              (data['advance'] as num?)?.toDouble() ?? 0;

          final balance =
              (data['balance'] as num?)?.toDouble() ??
              (totalFare - currentPaid);

          if (paymentAmount > balance) {
            throw Exception(
              'Payment amount cannot exceed pending balance',
            );
          }

          final newPaid = currentPaid + paymentAmount;
          final newBalance = totalFare - newPaid;

          final paymentRef = bookingRef
              .collection('payments')
              .doc();

          transaction.set(paymentRef, {
            'amount': paymentAmount,
            'paymentMode': paymentMode,
            'note': noteController.text.trim(),
            'paymentDate': FieldValue.serverTimestamp(),
          });

          transaction.update(bookingRef, {
            'advance': newPaid,
            'balance': newBalance < 0 ? 0 : newBalance,
          });
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment saved successfully!'),
        ),
      );

      amountController.clear();
      noteController.clear();

      setState(() {
        selectedBookingId = null;
        paymentMode = 'Cash';
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Payment'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('bookings')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Error loading bookings');
                }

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

            const SizedBox(height: 16),

            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Payment Amount',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: paymentMode,
              decoration: const InputDecoration(
                labelText: 'Payment Mode',
                border: OutlineInputBorder(),
              ),
              items: [
                'Cash',
                'UPI',
                'Bank Transfer',
                'Card',
                'Other',
              ].map((mode) {
                return DropdownMenuItem(
                  value: mode,
                  child: Text(mode),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    paymentMode = value;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Payment Note (Optional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isSaving ? null : savePayment,
                icon: const Icon(Icons.save),
                label: Text(
                  isSaving ? 'Saving...' : 'Save Payment',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
