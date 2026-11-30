
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class OwnerPaymentReportPage extends StatefulWidget {
  const OwnerPaymentReportPage({super.key});

  @override
  State<OwnerPaymentReportPage> createState() =>
      _OwnerPaymentReportPageState();
}

class _OwnerPaymentReportPageState
    extends State<OwnerPaymentReportPage> {
  String? selectedOwnerKey;
  String? selectedMonthKey;

  String monthLabel(String key) {
    if (key == 'Unknown') return 'Unknown Date';

    final parts = key.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);

    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return '${months[month - 1]} $year';
  }

  String getMonthKey(dynamic date) {
    if (date is Timestamp) {
      final d = date.toDate();
      return '${d.year}-${d.month.toString().padLeft(2, '0')}';
    }
    return 'Unknown';
  }

  Future<void> sendWhatsAppReport({
    required String phone,
    required String ownerName,
    required String vehicleNumber,
    required String month,
    required double total,
    required double paid,
    required double pending,
  }) async {
    String number = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (number.length == 10) {
      number = '91$number';
    }

    if (number.length != 12 || !number.startsWith('91')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Owner phone number is invalid!'),
        ),
      );
      return;
    }

    final message = '''
नमस्कार $ownerName जी 🙏

Chavan Tours & Travels कडून आपल्या वाहनाच्या पेमेंटचा $month महिन्याचा हिशोब.

🚘 वाहन क्रमांक: $vehicleNumber

💰 एकूण रक्कम: ₹${total.toStringAsFixed(2)}
✅ दिलेली रक्कम: ₹${paid.toStringAsFixed(2)}
⏳ बाकी रक्कम: ₹${pending.toStringAsFixed(2)}

आपल्या सहकार्याबद्दल मनःपूर्वक धन्यवाद.

आपले विश्वासू,
Chavan Tours & Travels 🚘
आपला प्रवास, आमची जबाबदारी!
''';

    final uri = Uri.parse(
      'https://wa.me/$number?text=${Uri.encodeComponent(message)}',
    );

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WhatsApp could not be opened.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Monthly Report'),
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
            return const Center(
              child: Text('Something went wrong!'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text('No owner payment records found.'),
            );
          }

          final Map<String, Map<String, dynamic>> owners = {};
          final Set<String> monthSet = {};

          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;

            final phone = (data['ownerPhone'] ?? '').toString();
            final vehicle = (data['vehicleNumber'] ?? '').toString();
            final ownerName = (data['ownerName'] ?? 'Owner').toString();

            final ownerKey = '$phone|$vehicle';

            owners[ownerKey] = {
              'phone': phone,
              'vehicleNumber': vehicle,
              'ownerName': ownerName,
            };

            monthSet.add(getMonthKey(data['paymentDate']));
          }

          final ownerKeys = owners.keys.toList()..sort();

          final monthKeys = monthSet.toList()
            ..sort((a, b) => b.compareTo(a));

          final currentOwnerKey =
              ownerKeys.contains(selectedOwnerKey)
                  ? selectedOwnerKey!
                  : ownerKeys.first;

          final currentMonthKey =
              monthKeys.contains(selectedMonthKey)
                  ? selectedMonthKey!
                  : monthKeys.first;

          final owner = owners[currentOwnerKey]!;

          final filteredDocs = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final phone = (data['ownerPhone'] ?? '').toString();
            final vehicle = (data['vehicleNumber'] ?? '').toString();
            final ownerKey = '$phone|$vehicle';

            return ownerKey == currentOwnerKey &&
                getMonthKey(data['paymentDate']) == currentMonthKey;
          }).toList();

          double total = 0;
          double paid = 0;
          double pending = 0;

          for (final doc in filteredDocs) {
            final data = doc.data() as Map<String, dynamic>;

            total +=
                (data['totalPayment'] as num?)?.toDouble() ?? 0;
            paid +=
                (data['paidAmount'] as num?)?.toDouble() ?? 0;
            pending +=
                (data['pendingAmount'] as num?)?.toDouble() ?? 0;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Select Vehicle Owner',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: currentOwnerKey,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Attached Owner',
                ),
                items: ownerKeys.map((key) {
                  final item = owners[key]!;
                  return DropdownMenuItem(
                    value: key,
                    child: Text(
                      '${item['ownerName']} - ${item['vehicleNumber']}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedOwnerKey = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Select Month',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: currentMonthKey,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Payment Month',
                ),
                items: monthKeys.map((key) {
                  return DropdownMenuItem(
                    value: key,
                    child: Text(monthLabel(key)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMonthKey = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        owner['ownerName'],
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text('Vehicle: ${owner['vehicleNumber']}'),
                      const Divider(height: 25),

                      Text('Month: ${monthLabel(currentMonthKey)}'),
                      const SizedBox(height: 15),

                      Text(
                        'Total Amount: ₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 10),

                      Text(
                        'Amount Paid: ₹${paid.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Text(
                        'Pending Amount: ₹${pending.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: filteredDocs.isEmpty
                              ? null
                              : () => sendWhatsAppReport(
                                    phone: owner['phone'],
                                    ownerName: owner['ownerName'],
                                    vehicleNumber: owner['vehicleNumber'],
                                    month: monthLabel(currentMonthKey),
                                    total: total,
                                    paid: paid,
                                    pending: pending,
                                  ),
                          icon: const Icon(Icons.message),
                          label: const Text('Send WhatsApp Report'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),
              Text(
                '${filteredDocs.length} payment records for this month',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          );
        },
      ),
    );
  }
}
