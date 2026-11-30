
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CustomerPage extends StatefulWidget {
  final String? customerId;
  final Map<String, dynamic>? existingData;

  const CustomerPage({
    super.key,
    this.customerId,
    this.existingData,
  });

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool isSaving = false;

  bool get isEditing => widget.customerId != null;

  @override
  void initState() {
    super.initState();

    if (widget.existingData != null) {
      nameController.text =
          widget.existingData!['customerName'] ?? '';
      phoneController.text =
          widget.existingData!['phone'] ?? '';
      addressController.text =
          widget.existingData!['address'] ?? '';
    }
  }

  Future<void> saveCustomer() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name and Phone are required'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final customerData = {
        'customerName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
      };

      if (isEditing) {
        await FirebaseFirestore.instance
            .collection('customers')
            .doc(widget.customerId)
            .update(customerData);
      } else {
        await FirebaseFirestore.instance
            .collection('customers')
            .add({
          ...customerData,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Customer updated successfully!'
                : 'Customer saved successfully!',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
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
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Customer' : 'Add Customer',
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Customer Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isSaving ? null : saveCustomer,
                icon: const Icon(Icons.save),
                label: Text(
                  isSaving
                      ? 'Saving...'
                      : isEditing
                          ? 'Update Customer'
                          : 'Save Customer',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
