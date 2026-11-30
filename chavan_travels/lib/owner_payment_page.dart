
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class OwnerPaymentPage extends StatefulWidget {
  const OwnerPaymentPage({super.key});

  @override
  State<OwnerPaymentPage> createState() =>
      _OwnerPaymentPageState();
}

class _OwnerPaymentPageState extends State<OwnerPaymentPage> {
  final _formKey = GlobalKey<FormState>();

  final tripDetailsController = TextEditingController();
  final totalPaymentController = TextEditingController();
  final paidAmountController = TextEditingController();

  String? selectedVehicleId;
  String paymentMode = 'Cash';

  DateTime paymentDate = DateTime.now();
  bool isSaving = false;

  double get totalPayment =>
      double.tryParse(totalPaymentController.text) ?? 0;

  double get paidAmount =>
      double.tryParse(paidAmountController.text) ?? 0;

  double get pendingAmount => totalPayment - paidAmount;

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        paymentDate = date;
      });
    }
  }

  String createWhatsAppMessage(
    Map<String, dynamic> vehicleData,
  ) {
    final ownerName = vehicleData['ownerName'] ?? 'Owner';
    final vehicleNumber =
        vehicleData['vehicleNumber'] ?? '-';

    final date =
        '${paymentDate.day}/${paymentDate.month}/${paymentDate.year}';

    if (pendingAmount == 0) {
      return '''
नमस्कार $ownerName जी 🙏

आपल्या $vehicleNumber वाहनाच्या ट्रिपचे संपूर्ण पेमेंट मिळाले आहे.

💰 एकूण रक्कम: ₹${totalPayment.toStringAsFixed(2)}
✅ जमा झालेली रक्कम: ₹${paidAmount.toStringAsFixed(2)}
🎉 बाकी रक्कम: ₹0

📅 दिनांक: $date
💳 पेमेंट पद्धत: $paymentMode

आपल्या सहकार्याबद्दल मनःपूर्वक धन्यवाद.

आपले विश्वासू,
Chavan Tours & Travels 🚘
आपला प्रवास, आमची जबाबदारी!
''';
    }

    return '''
नमस्कार $ownerName जी 🙏

आपल्या $vehicleNumber वाहनाच्या ट्रिपच्या पेमेंटबाबत नम्रपणे माहिती देत आहोत.

💰 एकूण रक्कम: ₹${totalPayment.toStringAsFixed(2)}
✅ आतापर्यंत दिलेली रक्कम: ₹${paidAmount.toStringAsFixed(2)}
⏳ अजून द्यायची बाकी रक्कम: ₹${pendingAmount.toStringAsFixed(2)}

📅 पेमेंट दिनांक: $date
💳 पेमेंट पद्धत: $paymentMode

आपल्या सहकार्याबद्दल मनःपूर्वक धन्यवाद. उर्वरित रक्कम लवकरच देण्याचा आमचा प्रयत्न राहील.

आपले विश्वासू,
Chavan Tours & Travels 🚘
आपला प्रवास, आमची जबाबदारी!
''';
  }

  Future<void> openWhatsApp(
    Map<String, dynamic> vehicleData,
  ) async {
    String phone =
        (vehicleData['ownerPhone'] ?? '').toString();

    phone = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (phone.length == 10) {
      phone = '91$phone';
    }

    if (phone.length != 12 || !phone.startsWith('91')) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please check Owner WhatsApp number.'),
        ),
      );
      return;
    }

    final message = createWhatsAppMessage(vehicleData);

    final uri = Uri.https(
      'wa.me',
      '/$phone',
      {'text': message},
    );

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('WhatsApp Error: $e')),
      );
    }
  }

  Future<void> saveOwnerPayment(
    Map<String, dynamic> vehicleData,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedVehicleId == null) return;

    setState(() => isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection('owner_payments')
          .add({
        'vehicleId': selectedVehicleId,
        'vehicleNumber': vehicleData['vehicleNumber'] ?? '',
        'ownerName': vehicleData['ownerName'] ?? '',
        'ownerPhone': vehicleData['ownerPhone'] ?? '',
        
        'totalPayment': totalPayment,
        'paidAmount': paidAmount,
        'pendingAmount': pendingAmount,
        'paymentMode': paymentMode,
        'paymentDate': Timestamp.fromDate(paymentDate),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Owner Payment Saved Successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Save successful झाल्यानंतर WhatsApp उघडेल.
      await openWhatsApp(vehicleData);

      if (!mounted) return;

      tripDetailsController.clear();
      totalPaymentController.clear();
      paidAmountController.clear();

      setState(() {
        selectedVehicleId = null;
        paymentMode = 'Cash';
        paymentDate = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    tripDetailsController.dispose();
    totalPaymentController.dispose();
    paidAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Payment'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vehicles')
            .where('ownership', isEqualTo: 'Attached')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final vehicles = snapshot.data!.docs;

          if (vehicles.isEmpty) {
            return const Center(
              child: Text(
                'No Attached Vehicles Found.',
                textAlign: TextAlign.center,
              ),
            );
          }

          final selectedVehicles = vehicles.where(
            (vehicle) => vehicle.id == selectedVehicleId,
          );

          final selectedVehicleData =
              selectedVehicles.isNotEmpty
                  ? selectedVehicles.first.data()
                      as Map<String, dynamic>
                  : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Vehicle Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: selectedVehicleId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Attached Vehicle',
                      border: OutlineInputBorder(),
                    ),
                    items: vehicles.map((vehicle) {
                      final data =
                          vehicle.data() as Map<String, dynamic>;

                      return DropdownMenuItem<String>(
                        value: vehicle.id,
                        child: Text(
                          data['vehicleNumber'] ?? 'Unknown',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedVehicleId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a vehicle';
                      }
                      return null;
                    },
                  ),

                  if (selectedVehicleData != null) ...[
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Owner: ${selectedVehicleData['ownerName'] ?? '-'}',
                            ),
                            Text(
                              'Mobile: ${selectedVehicleData['ownerPhone'] ?? '-'}',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  const Text(
                    'Trip Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: totalPaymentController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Total Owner Payment (₹)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() {}),
                    validator: (value) {
                      final amount =
                          double.tryParse(value ?? '');

                      if (amount == null || amount <= 0) {
                        return 'Enter a valid total payment';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: paidAmountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Paid Amount (₹)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() {}),
                    validator: (value) {
                      final amount =
                          double.tryParse(value ?? '');

                      if (amount == null || amount < 0) {
                        return 'Enter a valid paid amount';
                      }

                      if (amount > totalPayment) {
                        return 'Paid amount cannot exceed total payment';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pending Amount:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${pendingAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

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

                  const SizedBox(height: 20),

                  OutlinedButton.icon(
                    onPressed: selectDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      'Payment Date: ${paymentDate.day}/${paymentDate.month}/${paymentDate.year}',
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ||
                              selectedVehicleData == null
                          ? null
                          : () => saveOwnerPayment(
                                selectedVehicleData,
                              ),
                      icon: const Icon(Icons.save),
                      label: Text(
                        isSaving
                            ? 'Saving...'
                            : 'Save & WhatsApp Owner',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
