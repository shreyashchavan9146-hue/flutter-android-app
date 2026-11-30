
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TripPage extends StatefulWidget {
  final String? tripId;
  final Map<String, dynamic>? existingData;

  const TripPage({
    super.key,
    this.tripId,
    this.existingData,
  });

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  final _formKey = GlobalKey<FormState>();

  final startKmController = TextEditingController();
  final endKmController = TextEditingController();
  final dieselLitresController = TextEditingController();
  final dieselCostController = TextEditingController();

  String? selectedBookingId;
  String tripStatus = 'Not Started';

  bool isSaving = false;

  bool get isEditing => widget.tripId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.existingData;

    if (data != null) {
      selectedBookingId = data['bookingId'] as String?;
      startKmController.text = '${data['startKm'] ?? ''}';
      endKmController.text = '${data['endKm'] ?? ''}';
      dieselLitresController.text =
          '${data['dieselLitres'] ?? ''}';
      dieselCostController.text = '${data['dieselCost'] ?? ''}';
      tripStatus = data['status'] ?? 'Not Started';
    }
  }

  int get totalKm {
    final start = int.tryParse(startKmController.text) ?? 0;
    final end = int.tryParse(endKmController.text) ?? 0;

    return end >= start ? end - start : 0;
  }

  Future<void> sendGoogleReviewWhatsApp(
    Map<String, dynamic> booking,
  ) async {
    final customerName =
        booking['customerName'] ?? 'Customer';

    final rawPhone =
        booking['customerPhone'] ??
        booking['phone'] ??
        booking['mobile'] ??
        booking['customerMobile'] ??
        '';

    String phone = rawPhone
        .toString()
        .replaceAll(RegExp(r'[^0-9]'), '');

    if (phone.length == 10) {
      phone = '91$phone';
    }

    if (phone.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Customer phone number not found in booking!',
          ),
        ),
      );
      return;
    }

    final message = '''
नमस्कार $customerName! 🙏

Chavan Tours & Travels सोबत प्रवास केल्याबद्दल धन्यवाद! 🚘

आमची सेवा आवडली असल्यास कृपया Google वर तुमचा अनुभव आणि Review शेअर करा.

⭐ तुमचा Review आमच्यासाठी खूप महत्त्वाचा आहे.

Review Link:
https://g.page/r/CXrRdDFkqa0sEBI/review

धन्यवाद!
Chavan Tours & Travels
''';

    final url = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
    );

    final opened = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open WhatsApp'),
        ),
      );
    }
  }

  Future<void> saveTrip() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedBookingId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a booking'),
        ),
      );
      return;
    }

    final startKm = int.tryParse(startKmController.text);
    final endKm = int.tryParse(endKmController.text);
    final dieselLitres =
        double.tryParse(dieselLitresController.text);
    final dieselCost =
        double.tryParse(dieselCostController.text);

    if (startKm == null || endKm == null) return;

    if (endKm < startKm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ending KM cannot be less than Starting KM',
          ),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final bookingDoc = await FirebaseFirestore.instance
          .collection('bookings')
          .doc(selectedBookingId)
          .get();

      final bookingData = bookingDoc.data() ?? {};

      final previousStatus =
          widget.existingData?['status'] ?? 'Not Started';

      final Map<String, dynamic> tripData = {
        'bookingId': selectedBookingId,
        'startKm': startKm,
        'endKm': endKm,
        'totalKm': endKm - startKm,
        'dieselLitres': dieselLitres,
        'dieselCost': dieselCost,
        'status': tripStatus,
      };

      if (isEditing) {
        await FirebaseFirestore.instance
            .collection('trips')
            .doc(widget.tripId)
            .update(tripData);
      } else {
        tripData['createdAt'] =
            FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection('trips')
            .add(tripData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Trip updated successfully!'
                : 'Trip saved successfully!',
          ),
        ),
      );

      // Send review request only when trip becomes Completed.
      final newlyCompleted =
          tripStatus == 'Completed' &&
          previousStatus != 'Completed';

      if (newlyCompleted && bookingData.isNotEmpty) {
        await sendGoogleReviewWhatsApp(bookingData);
      }

      if (!mounted) return;

      Navigator.pop(context);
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
    startKmController.dispose();
    endKmController.dispose();
    dieselLitresController.dispose();
    dieselCostController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Trip' : 'Add Trip'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('bookings')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text(
                      'Error loading bookings',
                    );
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
                      final data = doc.data();

                      return DropdownMenuItem<String>(
                        value: doc.id,
                        child: Text(
                          '${data['customerName'] ?? 'Customer'} - '
                          '${data['vehicleNumber'] ?? ''}',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedBookingId = value;
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Select a booking' : null,
                  );
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: startKmController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Starting KM',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null ||
                            int.tryParse(value) == null
                        ? 'Enter valid Starting KM'
                        : null,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: endKmController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Ending KM',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null ||
                            int.tryParse(value) == null
                        ? 'Enter valid Ending KM'
                        : null,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 8),

              Text(
                'Total Running KM: $totalKm KM',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: dieselLitresController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Diesel Litres',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null ||
                            double.tryParse(value) == null
                        ? 'Enter valid Diesel Litres'
                        : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: dieselCostController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Diesel Cost (₹)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null ||
                            double.tryParse(value) == null
                        ? 'Enter valid Diesel Cost'
                        : null,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: tripStatus,
                decoration: const InputDecoration(
                  labelText: 'Trip Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Not Started',
                    child: Text('Not Started'),
                  ),
                  DropdownMenuItem(
                    value: 'In Progress',
                    child: Text('In Progress'),
                  ),
                  DropdownMenuItem(
                    value: 'Completed',
                    child: Text('Completed'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      tripStatus = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveTrip,
                  child: Text(
                    isSaving
                        ? 'Saving...'
                        : isEditing
                            ? 'Update Trip'
                            : 'Save Trip',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
