import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
class MaintenancePage extends StatefulWidget {
  final String? maintenanceId;
  final Map<String, dynamic>? existingData;

  const MaintenancePage({
    super.key,
    this.maintenanceId,
    this.existingData,
  });

  @override
  State<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends State<MaintenancePage> {
  final _formKey = GlobalKey<FormState>();

  final garageController = TextEditingController();
  final workController = TextEditingController();
  final partsCostController = TextEditingController();
  final labourCostController = TextEditingController();
  final odometerController = TextEditingController();
  final nextServiceController = TextEditingController();

  String? selectedVehicle;
  DateTime? serviceDate;
  bool isSaving = false;

  bool get isEditing => widget.maintenanceId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.existingData;

    if (data != null) {
      selectedVehicle = data['vehicleNumber']?.toString();

      final date = data['serviceDate'];
      if (date is Timestamp) {
        serviceDate = date.toDate();
      }

      garageController.text = '${data['garageName'] ?? ''}';
      workController.text = '${data['workDetails'] ?? ''}';
      partsCostController.text = '${data['partsCost'] ?? ''}';
      labourCostController.text = '${data['labourCost'] ?? ''}';
      odometerController.text = '${data['odometer'] ?? ''}';
      nextServiceController.text = '${data['nextServiceDue'] ?? ''}';
    }
  }

  Future<void> pickServiceDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: serviceDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() => serviceDate = picked);
    }
  }

  Future<void> saveMaintenance() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedVehicle == null || serviceDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select vehicle and service date'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final partsCost = double.parse(partsCostController.text);
      final labourCost = double.parse(labourCostController.text);

      final Map<String, dynamic> maintenanceData = {
        'vehicleNumber': selectedVehicle,
        'serviceDate': Timestamp.fromDate(serviceDate!),
        'garageName': garageController.text.trim(),
        'workDetails': workController.text.trim(),
        'partsCost': partsCost,
        'labourCost': labourCost,
        'totalCost': partsCost + labourCost,
        'odometer': int.parse(odometerController.text),
        'nextServiceDue': nextServiceController.text.trim(),
      };

      if (isEditing) {
        await FirebaseFirestore.instance
            .collection('maintenance')
            .doc(widget.maintenanceId)
            .update(maintenanceData);
      } else {
        maintenanceData['createdAt'] =
            FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection('maintenance')
            .add(maintenanceData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Maintenance updated successfully!'
                : 'Maintenance saved successfully!',
          ),
        ),
      );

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

  Widget buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (keyboardType == TextInputType.number) {
            final number = double.tryParse(value.trim());

            if (number == null || number < 0) {
              return 'Please enter a valid number';
            }

            if (label.contains('Odometer') &&
                number != number.toInt()) {
              return 'Please enter a whole number';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    garageController.dispose();
    workController.dispose();
    partsCostController.dispose();
    labourCostController.dispose();
    odometerController.dispose();
    nextServiceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Maintenance' : 'Add Vehicle Maintenance',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('vehicles')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Error loading vehicles');
                  }

                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final vehicles = snapshot.data!.docs;

                  final vehicleNumbers = vehicles.map((vehicle) {
                    final data =
                        vehicle.data() as Map<String, dynamic>;
                    return data['vehicleNumber']?.toString() ?? '';
                  }).where((number) => number.isNotEmpty).toSet();

                  final dropdownValue =
                      vehicleNumbers.contains(selectedVehicle)
                          ? selectedVehicle
                          : null;

                  return DropdownButtonFormField<String>(
                    initialValue: dropdownValue,
                    decoration: const InputDecoration(
                      labelText: 'Vehicle Number',
                      border: OutlineInputBorder(),
                    ),
                    items: vehicleNumbers.map((number) {
                      return DropdownMenuItem<String>(
                        value: number,
                        child: Text(number),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedVehicle = value);
                    },
                    validator: (value) =>
                        value == null ? 'Please select vehicle' : null,
                  );
                },
              ),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: pickServiceDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  serviceDate == null
                      ? 'Select Service Date'
                      : '${serviceDate!.day}/${serviceDate!.month}/${serviceDate!.year}',
                ),
              ),

              const SizedBox(height: 15),

              buildField('Garage Name', garageController),
              buildField('Work Details', workController),

              buildField(
                'Parts Cost (₹)',
                partsCostController,
                keyboardType: TextInputType.number,
              ),

              buildField(
                'Labour Cost (₹)',
                labourCostController,
                keyboardType: TextInputType.number,
              ),

              buildField(
                'Odometer Reading (KM)',
                odometerController,
                keyboardType: TextInputType.number,
              ),

              buildField(
                'Next Service Due (e.g. 30000 KM)',
                nextServiceController,
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveMaintenance,
                  child: Text(
                    isSaving
                        ? 'Saving...'
                        : isEditing
                            ? 'Update Maintenance'
                            : 'Save Maintenance',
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
