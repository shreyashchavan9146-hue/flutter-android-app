
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DriverPage extends StatefulWidget {
  final String? driverId;
  final Map<String, dynamic>? existingData;

  const DriverPage({
    super.key,
    this.driverId,
    this.existingData,
  });

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final licenseController = TextEditingController();
  final addressController = TextEditingController();

  bool isSaving = false;

  bool get isEditing => widget.driverId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.existingData;

    if (data != null) {
      nameController.text = data['name'] ?? '';
      phoneController.text = data['phone'] ?? '';
      licenseController.text = data['licenseNumber'] ?? '';
      addressController.text = data['address'] ?? '';
    }
  }

  Future<void> saveDriver() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

  final Map<String, dynamic> driverData = {
    'name': nameController.text.trim(),
    'phone': phoneController.text.trim(),
    'licenseNumber': licenseController.text.trim(),
    'address': addressController.text.trim(),
    };

    try {
      if (isEditing) {
        await FirebaseFirestore.instance
            .collection('drivers')
            .doc(widget.driverId)
            .update(driverData);
      } else {
        driverData['createdAt'] = FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection('drivers')
            .add(driverData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Driver updated successfully!'
                : 'Driver saved successfully!',
          ),
        ),
      );

      if (isEditing) {
        Navigator.pop(context);
      } else {
        nameController.clear();
        phoneController.clear();
        licenseController.clear();
        addressController.clear();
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
    nameController.dispose();
    phoneController.dispose();
    licenseController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Driver' : 'Add Driver'),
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
                'Driver Name',
                nameController,
              ),

              buildField(
                'Mobile Number',
                phoneController,
                keyboardType: TextInputType.phone,
              ),

              buildField(
                'Licence Number',
                licenseController,
              ),

              buildField(
                'Address',
                addressController,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveDriver,
                  icon: const Icon(Icons.save),

                  label: Text(
                    isSaving
                        ? 'Saving...'
                        : isEditing
                            ? 'Update Driver'
                            : 'Save Driver',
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
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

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

          return null;
        },
      ),
    );
  }
}
