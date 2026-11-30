
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class VehiclePage extends StatefulWidget {
  final String? vehicleId;
  final Map<String, dynamic>? existingData;

  const VehiclePage({
    super.key,
    this.vehicleId,
    this.existingData,
  });

  @override
  State<VehiclePage> createState() => _VehiclePageState();
}

class _VehiclePageState extends State<VehiclePage> {
  final _formKey = GlobalKey<FormState>();

  final vehicleNumberController = TextEditingController();
  final modelController = TextEditingController();
  final seatsController = TextEditingController();
  final driverController = TextEditingController();
  final ownerNameController = TextEditingController();
  final ownerPhoneController = TextEditingController();

  String vehicleType = 'Traveller';
  String ownership = 'Owned';
  bool isSaving = false;

  bool get isEditing => widget.vehicleId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.existingData;

    if (data != null) {
      vehicleNumberController.text = data['vehicleNumber'] ?? '';
      modelController.text = data['model'] ?? '';
      seatsController.text = (data['seats'] ?? '').toString();
      driverController.text = data['driverName'] ?? '';

      ownerNameController.text = data['ownerName'] ?? '';
      ownerPhoneController.text = data['ownerPhone'] ?? '';

      vehicleType = data['vehicleType'] ?? 'Traveller';
      ownership = data['ownership'] ?? 'Owned';
    }
  }

  Future<void> saveVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    final vehicleData = <String, dynamic>{
      'vehicleNumber':
          vehicleNumberController.text.trim().toUpperCase(),
      'model': modelController.text.trim(),
      'vehicleType': vehicleType,
      'ownership': ownership,
      'seats': int.parse(seatsController.text.trim()),
      'driverName': driverController.text.trim(),
      'ownerName': ownership == 'Attached'
          ? ownerNameController.text.trim()
          : '',
      'ownerPhone': ownership == 'Attached'
          ? ownerPhoneController.text.trim()
          : '',
    };

    try {
      if (isEditing) {
        await FirebaseFirestore.instance
            .collection('vehicles')
            .doc(widget.vehicleId)
            .update(vehicleData);
      } else {
        vehicleData['createdAt'] =
            FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection('vehicles')
            .add(vehicleData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Vehicle updated successfully!'
                : 'Vehicle saved successfully!',
          ),
        ),
      );

      if (isEditing) {
        Navigator.pop(context);
      } else {
        vehicleNumberController.clear();
        modelController.clear();
        seatsController.clear();
        driverController.clear();
        ownerNameController.clear();
        ownerPhoneController.clear();

        setState(() {
          vehicleType = 'Traveller';
          ownership = 'Owned';
        });
      }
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
    vehicleNumberController.dispose();
    modelController.dispose();
    seatsController.dispose();
    driverController.dispose();
    ownerNameController.dispose();
    ownerPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Vehicle' : 'Add Vehicle'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              buildField(
                'Vehicle Number',
                vehicleNumberController,
                hint: 'MH09 AB 1234',
              ),
              buildField(
                'Vehicle Model',
                modelController,
                hint: 'Force Traveller',
              ),
              DropdownButtonFormField<String>(
                initialValue: vehicleType,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Type',
                  border: OutlineInputBorder(),
                ),
                items: ['Car', 'Traveller', 'Bus', 'Other']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => vehicleType = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: ownership,
                decoration: const InputDecoration(
                  labelText: 'Ownership',
                  border: OutlineInputBorder(),
                ),
                items: ['Owned', 'Attached']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => ownership = value);
                  }
                },
              ),

              if (ownership == 'Attached') ...[
                const SizedBox(height: 16),
                buildField(
                  'Owner Name',
                  ownerNameController,
                  hint: 'Enter vehicle owner name',
                ),
                buildField(
                  'Owner Mobile Number',
                  ownerPhoneController,
                  hint: 'Enter mobile number',
                  keyboardType: TextInputType.phone,
                ),
              ],

              const SizedBox(height: 16),
              buildField(
                'Seating Capacity',
                seatsController,
                hint: '17',
                keyboardType: TextInputType.number,
              ),
              buildField(
                'Driver Name',
                driverController,
                hint: 'Enter driver name',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveVehicle,
                  icon: const Icon(Icons.save),
                  label: Text(
                    isSaving
                        ? 'Saving...'
                        : isEditing
                            ? 'Update Vehicle'
                            : 'Save Vehicle',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (label == 'Seating Capacity') {
            final seats = int.tryParse(value.trim());

            if (seats == null || seats <= 0) {
              return 'Enter a valid seating capacity';
            }
          }

          if (label == 'Owner Mobile Number' &&
              !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
            return 'Enter a valid 10-digit mobile number';
          }

          return null;
        },
      ),
    );
  }
}
