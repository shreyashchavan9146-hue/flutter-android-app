```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class BookingPage extends StatefulWidget {
  final String? bookingId;
  final Map<String, dynamic>? existingData;

  const BookingPage({
    super.key,
    this.bookingId,
    this.existingData,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();

  final customerController = TextEditingController();
  final phoneController = TextEditingController();
  final pickupController = TextEditingController();
  final dropController = TextEditingController();
  final fareController = TextEditingController();
  final advanceController = TextEditingController();

  DateTime? journeyDate;
  String? selectedVehicleNumber;

  bool isSaving = false;

  // WhatsApp optional
  bool sendWhatsApp = false;

  late Future<List<String>> vehiclesFuture;

  bool get isEditing => widget.bookingId != null;

  @override
  void initState() {
    super.initState();

    vehiclesFuture = loadVehicles();

    final data = widget.existingData;

    if (data != null) {
      customerController.text =
          (data['customerName'] ?? '').toString();

      phoneController.text =
          (data['phone'] ?? '').toString();

      pickupController.text =
          (data['pickup'] ?? '').toString();

      dropController.text =
          (data['drop'] ?? '').toString();

      fareController.text =
          (data['totalFare'] ?? '').toString();

      advanceController.text =
          (data['advance'] ?? '').toString();

      selectedVehicleNumber =
          data['vehicleNumber']?.toString();

      if (data['journeyDate'] != null &&
          data['journeyDate'] is Timestamp) {
        journeyDate =
            (data['journeyDate'] as Timestamp).toDate();
      }
    }
  }

  // ----------------------------------------------------------
  // LOAD VEHICLES
  // ----------------------------------------------------------

  Future<List<String>> loadVehicles() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('vehicles')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) {
          final data = doc.data();

          return data['vehicleNumber']?.toString();
        })
        .where(
          (number) =>
              number != null && number.isNotEmpty,
        )
        .cast<String>()
        .toList();
  }

  // ----------------------------------------------------------
  // SELECT JOURNEY DATE
  // ----------------------------------------------------------

  Future<void> selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          journeyDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(
        const Duration(days: 730),
      ),
    );

    if (picked != null) {
      setState(() {
        journeyDate = picked;
      });
    }
  }

  // ----------------------------------------------------------
  // SEND WHATSAPP
  // ----------------------------------------------------------

  Future<void> sendBookingWhatsApp(
    Map<String, dynamic> booking,
  ) async {
    String phone = phoneController.text
        .trim()
        .replaceAll(RegExp(r'[^0-9]'), '');

    if (phone.length == 10) {
      phone = '91$phone';
    }

    if (phone.isEmpty || phone.length < 10) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid customer mobile number. Booking saved.',
          ),
        ),
      );

      return;
    }

    if (journeyDate == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Booking saved, but journey date is missing.',
          ),
        ),
      );

      return;
    }

    final date = journeyDate!;

    final formattedDate =
        '${date.day}/${date.month}/${date.year}';

    final message = '''
👑 *CHAVAN TOURS & TRAVELS* 👑
🚘 _Your Journey, Our Responsibility!_

━━━━━━━━━━━━━━━━━━
🎉 *BOOKING CONFIRMED!* 🎉

नमस्कार *${booking['customerName']} जी!* 🙏

आपली प्रवासाची Booking यशस्वीरीत्या Confirm झाली आहे. आम्हाला आपली सेवा करण्याची संधी दिल्याबद्दल मनःपूर्वक धन्यवाद! ❤️

📋 *YOUR BOOKING DETAILS*

👤 *Customer:* ${booking['customerName']}

🚘 *Vehicle:* ${booking['vehicleNumber']}

📅 *Journey Date:* $formattedDate

📍 *Pickup:* ${booking['pickup']}

🏁 *Destination:* ${booking['drop']}

━━━━━━━━━━━━━━━━━━
💰 *PAYMENT SUMMARY*

💵 Total Fare: ₹${booking['totalFare']}

✅ Advance Paid: ₹${booking['advance']}

⏳ Balance Amount: ₹${booking['balance']}

━━━━━━━━━━━━━━━━━━
✨ *TRAVEL WITH COMFORT & SAFETY!*

आपला प्रवास सुखकर, सुरक्षित आणि आनंददायी होवो, हीच आमची इच्छा! ❤️

📞 कोणत्याही माहितीसाठी आमच्याशी संपर्क साधा.
+91 9226121600

*Thank You for Choosing Us!* 🙏

👑 *CHAVAN TOURS & TRAVELS*
_आपला विश्वास, आमची जबाबदारी!_ 🚘
''';

    final url = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
    );

    try {
      final opened = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Booking saved, but WhatsApp could not be opened.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Booking saved. WhatsApp error: $e',
          ),
        ),
      );
    }
  }

  // ----------------------------------------------------------
  // SAVE BOOKING
  // ----------------------------------------------------------

  Future<void> saveBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (journeyDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select journey date',
          ),
        ),
      );

      return;
    }

    if (selectedVehicleNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a vehicle',
          ),
        ),
      );

      return;
    }

    final fare =
        double.tryParse(
          fareController.text.trim(),
        );

    // Empty advance = 0
    final advance =
        double.tryParse(
              advanceController.text.trim(),
            ) ??
            0;

    if (fare == null || fare <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a valid total fare',
          ),
        ),
      );

      return;
    }

    if (advance < 0 || advance > fare) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Advance cannot exceed total fare',
          ),
        ),
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final Map<String, dynamic> bookingData = {
        'customerName':
            customerController.text.trim(),

        'phone':
            phoneController.text.trim(),

        'pickup':
            pickupController.text.trim(),

        'drop':
            dropController.text.trim(),

        'vehicleNumber':
            selectedVehicleNumber,

        'journeyDate':
            Timestamp.fromDate(journeyDate!),

        'totalFare':
            fare,

        'advance':
            advance,

        'balance':
            fare - advance,
      };

      // ------------------------------------------------------
      // EDIT EXISTING BOOKING
      // ------------------------------------------------------

      if (isEditing) {
        await FirebaseFirestore.instance
            .collection('bookings')
            .doc(widget.bookingId)
            .update(bookingData);
      }

      // ------------------------------------------------------
      // CREATE NEW BOOKING
      // ------------------------------------------------------

      else {
        bookingData['status'] = 'Pending';

        bookingData['createdAt'] =
            FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection('bookings')
            .add(bookingData);
      }

      // ------------------------------------------------------
      // BOOKING SAVED SUCCESSFULLY
      // ------------------------------------------------------

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Booking updated successfully! ✅'
                : 'Booking saved successfully! ✅',
          ),
        ),
      );

      // ------------------------------------------------------
      // WHATSAPP ONLY IF USER SELECTED IT
      // ------------------------------------------------------

      if (!isEditing && sendWhatsApp) {
        await sendBookingWhatsApp(
          bookingData,
        );
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error while saving booking: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // ----------------------------------------------------------
  // TEXT FIELD
  // ----------------------------------------------------------

  Widget buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType =
        TextInputType.text,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 16,
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          // Required fields
          if (required &&
              (value == null ||
                  value.trim().isEmpty)) {
            return 'Please enter $label';
          }

          // Mobile validation
          if (label == 'Mobile Number') {
            final digits =
                value?.replaceAll(
                      RegExp(r'[^0-9]'),
                      '',
                    ) ??
                    '';

            if (digits.length != 10 &&
                digits.length != 12) {
              return 'Enter a valid mobile number';
            }
          }

          return null;
        },
      ),
    );
  }

  // ----------------------------------------------------------
  // VEHICLE DROPDOWN
  // ----------------------------------------------------------

  Widget buildVehicleDropdown() {
    return FutureBuilder<List<String>>(
      future: vehiclesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Text(
            'Vehicle loading error: ${snapshot.error}',
          );
        }

        final vehicles =
            snapshot.data ?? [];

        if (selectedVehicleNumber != null &&
            !vehicles.contains(
              selectedVehicleNumber,
            )) {
          vehicles.add(
            selectedVehicleNumber!,
          );
        }

        if (vehicles.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(
              bottom: 16,
            ),
            child: Text(
              'No vehicles found. Please add a vehicle first.',
              style: TextStyle(
                color: Colors.red,
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(
            bottom: 16,
          ),
          child: DropdownButtonFormField<String>(
            initialValue:
                selectedVehicleNumber,
            isExpanded: true,
            decoration:
                const InputDecoration(
              labelText:
                  'Select Vehicle Number',
              border:
                  OutlineInputBorder(),
            ),
            items: vehicles.map(
              (number) {
                return DropdownMenuItem<String>(
                  value: number,
                  child: Text(number),
                );
              },
            ).toList(),
            onChanged: (value) {
              setState(() {
                selectedVehicleNumber =
                    value;
              });
            },
            validator: (value) {
              if (value == null) {
                return 'Please select a vehicle';
              }

              return null;
            },
          ),
        );
      },
    );
  }

  // ----------------------------------------------------------
  // DISPOSE
  // ----------------------------------------------------------

  @override
  void dispose() {
    customerController.dispose();
    phoneController.dispose();
    pickupController.dispose();
    dropController.dispose();
    fareController.dispose();
    advanceController.dispose();

    super.dispose();
  }

  // ----------------------------------------------------------
  // BUILD UI
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? 'Edit Booking'
              : 'New Booking',
        ),
        backgroundColor:
            Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            children: [
              // CUSTOMER NAME
              buildField(
                'Customer Name',
                customerController,
              ),

              // MOBILE
              buildField(
                'Mobile Number',
                phoneController,
                keyboardType:
                    TextInputType.phone,
              ),

              // PICKUP
              buildField(
                'Pickup Location',
                pickupController,
              ),

              // DROP
              buildField(
                'Drop Location',
                dropController,
              ),

              // VEHICLE
              buildVehicleDropdown(),

              const SizedBox(height: 5),

              // JOURNEY DATE
              SizedBox(
                width: double.infinity,
                child:
                    OutlinedButton.icon(
                  onPressed: selectDate,
                  icon: const Icon(
                    Icons.calendar_month,
                  ),
                  label: Text(
                    journeyDate == null
                        ? 'Select Journey Date'
                        : '${journeyDate!.day}/${journeyDate!.month}/${journeyDate!.year}',
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // TOTAL FARE
              buildField(
                'Total Fare (₹)',
                fareController,
                keyboardType:
                    const TextInputType
                        .numberWithOptions(
                  decimal: true,
                ),
              ),

              // ADVANCE - OPTIONAL
              buildField(
                'Advance Payment (₹)',
                advanceController,
                keyboardType:
                    const TextInputType
                        .numberWithOptions(
                  decimal: true,
                ),
                required: false,
              ),

              const SizedBox(height: 5),

              // WHATSAPP OPTION
              CheckboxListTile(
                value: sendWhatsApp,
                onChanged: isSaving
                    ? null
                    : (value) {
                        setState(() {
                          sendWhatsApp =
                              value ?? false;
                        });
                      },
                title: const Text(
                  'Send WhatsApp message',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Turn off if you only want to save the booking.',
                ),
                secondary: const Icon(
                  Icons.chat,
                  color: Colors.green,
                ),
                contentPadding:
                    EdgeInsets.zero,
              ),

              const SizedBox(height: 15),

              // SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child:
                    ElevatedButton.icon(
                  onPressed:
                      isSaving
                          ? null
                          : saveBooking,

                  icon: Icon(
                    isSaving
                        ? Icons.hourglass_top
                        : Icons.save,
                  ),

                  label: Text(
                    isSaving
                        ? 'Saving...'
                        : isEditing
                            ? 'Update Booking'
                            : 'Save Booking',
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
