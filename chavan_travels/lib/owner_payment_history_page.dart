
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OwnerPaymentHistoryPage extends StatelessWidget {
  const OwnerPaymentHistoryPage({super.key});

  String monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  String formatDate(dynamic date) {
    if (date is Timestamp) {
      final d = date.toDate();
      return '${d.day}/${d.month}/${d.year}';
    }
    return 'N/A';
  }

  String getMonthKey(dynamic date) {
    if (date is Timestamp) {
      final d = date.toDate();
      return '${d.year}-${d.month.toString().padLeft(2, '0')}';
    }
    return 'Unknown';
  }

  String getMonthLabel(String key) {
    if (key == 'Unknown') return 'Unknown Date';

    final parts = key.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);

    return '${monthName(month)} $year';
  }

  Future<void> deletePayment(
    BuildContext context,
    String docId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Payment?'),
        content: const Text('Are you sure you want to delete this payment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('owner_payments')
          .doc(docId)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Month-wise Owner Payment History'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('owner_payments')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong!'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text('No Owner Payment History Found'),
            );
          }

          final Map<String, List<QueryDocumentSnapshot>> grouped = {};

          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final key = getMonthKey(data['paymentDate']);

            grouped.putIfAbsent(key, () => []);
            grouped[key]!.add(doc);
          }

          final monthKeys = grouped.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: monthKeys.length,
            itemBuilder: (context, index) {
              final key = monthKeys[index];
              final monthDocs = grouped[key]!;

              double totalPaid = 0;
              double totalPending = 0;
              double totalAmount = 0;

              for (final doc in monthDocs) {
                final data = doc.data() as Map<String, dynamic>;

                totalAmount +=
                    (data['totalPayment'] as num?)?.toDouble() ?? 0;
                totalPaid +=
                    (data['paidAmount'] as num?)?.toDouble() ?? 0;
                totalPending +=
                    (data['pendingAmount'] as num?)?.toDouble() ?? 0;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: ExpansionTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.calendar_month),
                  ),
                  title: Text(
                    getMonthLabel(key),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Text(
                    '${monthDocs.length} Payment Records',
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Amount: ₹${totalAmount.toStringAsFixed(2)}',
                          ),
                          Text(
                            'Total Paid: ₹${totalPaid.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Total Pending: ₹${totalPending.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(),
                          ...monthDocs.map((doc) {
                            final data =
                                doc.data() as Map<String, dynamic>;

                            final total =
                                (data['totalPayment'] as num?)?.toDouble() ?? 0;
                            final paid =
                                (data['paidAmount'] as num?)?.toDouble() ?? 0;
                            final pending =
                                (data['pendingAmount'] as num?)?.toDouble() ?? 0;

                            return Card(
                              color: Colors.grey.shade100,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['ownerName'] ?? 'Owner',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Vehicle: ${data['vehicleNumber'] ?? 'N/A'}',
                                    ),
                                    const Divider(),
                                    Text(
                                      'Total Amount: ₹${total.toStringAsFixed(2)}',
                                    ),
                                    Text(
                                      'Paid Amount: ₹${paid.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text(
                                      'Pending Amount: ₹${pending.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: Colors.red,
                                      ),
                                    ),
                                    Text(
                                      'Payment Mode: ${data['paymentMode'] ?? 'N/A'}',
                                    ),
                                    Text(
                                      'Payment Date: ${formatDate(data['paymentDate'])}',
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () =>
                                            deletePayment(context, doc.id),
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        label: const Text(
                                          'Delete',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
