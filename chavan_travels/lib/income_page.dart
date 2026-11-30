
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class IncomePage extends StatefulWidget {
  final String? incomeId;
  final Map<String, dynamic>? existingData;

  const IncomePage({
    super.key,
    this.incomeId,
    this.existingData,
  });

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {
  final _formKey = GlobalKey<FormState>();

  final amountController = TextEditingController();
  final descriptionController = TextEditingController();
  final receivedFromController = TextEditingController();

  String incomeType = 'Booking Payment';
  String paymentMode = 'Cash';

  DateTime incomeDate = DateTime.now();
  bool isSaving = false;

  bool get isEditing => widget.incomeId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.existingData;

    if (data != null) {
      incomeType = data['incomeType'] ?? 'Booking Payment';
      paymentMode = data['paymentMode'] ?? 'Cash';

      amountController.text =
          (data['amount'] ?? '').toString();

      descriptionController.text =
          data['description'] ?? '';

      receivedFromController.text =
          data['receivedFrom'] ?? '';

      final timestamp = data['incomeDate'] as Timestamp?;

      if (timestamp != null) {
        incomeDate = timestamp.toDate();
      }
    }
  }

  Future<void> saveIncome() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final incomeData = {
        'incomeType': incomeType,
        'amount': double.parse(amountController.text.trim()),
        'description': descriptionController.text.trim(),
        'receivedFrom': receivedFromController.text.trim(),
        'paymentMode': paymentMode,
        'incomeDate': Timestamp.fromDate(incomeDate),
      };

      if (isEditing) {
        await FirebaseFirestore.instance
            .collection('income')
            .doc(widget.incomeId)
            .update(incomeData);
      } else {
        incomeData['createdAt'] =
            FieldValue.serverTimestamp();

        await FirebaseFirestore.instance
            .collection('income')
            .add(incomeData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Income updated successfully!'
                : 'Income saved successfully!',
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

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    receivedFromController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Income' : 'Add Income',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: incomeType,
                decoration: const InputDecoration(
                  labelText: 'Income Type',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Booking Payment',
                  'Advance Payment',
                  'Remaining Payment',
                  'Other Income',
                ].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => incomeType = value);
                  }
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final amount = double.tryParse(value ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: receivedFromController,
                decoration: const InputDecoration(
                  labelText: 'Received From',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter customer name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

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
                    setState(() => paymentMode = value);
                  }
                },
              ),
              const SizedBox(height: 15),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Income Date'),
                subtitle: Text(
                  '${incomeDate.day}/${incomeDate.month}/${incomeDate.year}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: incomeDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null) {
                    setState(() => incomeDate = picked);
                  }
                },
              ),
              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveIncome,
                  child: Text(
                    isSaving
                        ? 'Saving...'
                        : isEditing
                            ? 'Update Income'
                            : 'Save Income',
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
