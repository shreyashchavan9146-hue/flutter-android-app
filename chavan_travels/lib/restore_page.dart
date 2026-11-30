
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class RestorePage extends StatefulWidget {
  const RestorePage({super.key});

  @override
  State<RestorePage> createState() => _RestorePageState();
}

class _RestorePageState extends State<RestorePage> {
  bool isLoading = false;
  String status = 'Select your JSON backup file to restore data.';

  final List<String> collections = [
    'vehicles',
    'drivers',
    'customers',
    'bookings',
    'trips',
    'maintenance',
    'expenses',
    'income',
    'owner_payments',
  ];

  final List<String> dateFields = [
    'createdAt',
    'journeyDate',
    'serviceDate',
    'nextServiceDue',
    'expenseDate',
    'incomeDate',
    'paymentDate',
  ];

  dynamic restoreValue(dynamic value, [String key = '']) {
    if (value is List) {
      return value.map((item) => restoreValue(item)).toList();
    }

    if (value is Map) {
      if (value.containsKey('latitude') &&
          value.containsKey('longitude')) {
        return GeoPoint(
          (value['latitude'] as num).toDouble(),
          (value['longitude'] as num).toDouble(),
        );
      }

      final Map<String, dynamic> restoredMap = {};

      value.forEach((mapKey, mapValue) {
        restoredMap[mapKey.toString()] =
            restoreValue(mapValue, mapKey.toString());
      });

      return restoredMap;
    }

    if (value is String && dateFields.contains(key)) {
      final parsedDate = DateTime.tryParse(value);

      if (parsedDate != null) {
        return Timestamp.fromDate(parsedDate);
      }
    }

    return value;
  }

  Future<void> restoreBackup() async {
    try {
      setState(() {
        isLoading = true;
        status = 'Selecting backup file...';
      });

      // New file_picker API (version 12 and above)
      final selectedFile = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (selectedFile == null) {
        setState(() {
          status = 'No backup file selected.';
          isLoading = false;
        });
        return;
      }

      final fileBytes = await selectedFile.readAsBytes();
      final jsonString = utf8.decode(fileBytes);
      final decodedData = jsonDecode(jsonString);

      if (decodedData is! Map<String, dynamic>) {
        throw Exception('Invalid backup file format.');
      }

      if (!decodedData.containsKey('backup_info')) {
        throw Exception('This is not a valid Chavan Tours backup file.');
      }

      final backupInfo = decodedData['backup_info'];

      if (backupInfo is! Map) {
        throw Exception('Backup information is missing or invalid.');
      }

      final backupDate = backupInfo['backup_date'] ?? 'Unknown';

      if (!mounted) return;

      final confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Confirm Data Restore'),
            content: Text(
              'Backup Date: $backupDate\n\n'
              'This process will add or update records in Firestore.\n\n'
              'Existing records with matching IDs may be updated. '
              'Records not present in this backup will NOT be deleted.\n\n'
              'Do you want to continue?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Restore Data'),
              ),
            ],
          );
        },
      );

      if (confirm != true) {
        setState(() {
          status = 'Restore cancelled.';
          isLoading = false;
        });
        return;
      }

      setState(() {
        status = 'Restoring data. Please wait...';
      });

      final firestore = FirebaseFirestore.instance;
      int restoredCount = 0;

      // Restore main collections
      for (final collectionName in collections) {
        final collectionData = decodedData[collectionName];

        if (collectionData is! List) {
          continue;
        }

        for (int i = 0; i < collectionData.length; i += 450) {
          final batch = firestore.batch();

          final end = (i + 450 < collectionData.length)
              ? i + 450
              : collectionData.length;

          for (int j = i; j < end; j++) {
            final item = collectionData[j];

            if (item is! Map) continue;

            final documentId = item['id'];
            final documentData = item['data'];

            if (documentId == null || documentData is! Map) {
              continue;
            }

            final restoredData = restoreValue(documentData);

            final docRef = firestore
                .collection(collectionName)
                .doc(documentId.toString());

            batch.set(
              docRef,
              Map<String, dynamic>.from(restoredData as Map),
              SetOptions(merge: true),
            );

            restoredCount++;
          }

          await batch.commit();
        }
      }

      // Restore nested booking payments
      final bookingPayments = decodedData['booking_payments'];

      if (bookingPayments is Map) {
        for (final bookingId in bookingPayments.keys) {
          final payments = bookingPayments[bookingId];

          if (payments is! List) continue;

          for (int i = 0; i < payments.length; i += 450) {
            final batch = firestore.batch();

            final end = (i + 450 < payments.length)
                ? i + 450
                : payments.length;

            for (int j = i; j < end; j++) {
              final payment = payments[j];

              if (payment is! Map) continue;

              final paymentId = payment['id'];
              final paymentData = payment['data'];

              if (paymentId == null || paymentData is! Map) {
                continue;
              }

              final restoredPaymentData = restoreValue(paymentData);

              final paymentRef = firestore
                  .collection('bookings')
                  .doc(bookingId.toString())
                  .collection('payments')
                  .doc(paymentId.toString());

              batch.set(
                paymentRef,
                Map<String, dynamic>.from(
                  restoredPaymentData as Map,
                ),
                SetOptions(merge: true),
              );

              restoredCount++;
            }

            await batch.commit();
          }
        }
      }

      if (!mounted) return;

      setState(() {
        isLoading = false;
        status = 'Restore completed successfully!\n'
            'Total records restored: $restoredCount';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restore completed! $restoredCount records restored.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        status = 'Restore failed: $e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Restore failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Restore'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.settings_backup_restore,
                      size: 75,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Restore Chavan Tours & Travels Data',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Select your previously downloaded JSON backup file.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : restoreBackup,
                        icon: const Icon(Icons.upload_file),
                        label: Text(
                          isLoading ? 'Please wait...' : 'Select & Restore Backup',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    if (isLoading) ...[
                      const SizedBox(height: 20),
                      const CircularProgressIndicator(),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      status,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Important: Keep a separate copy of your backup file. '
                      'Restore can add or update Firestore records.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
