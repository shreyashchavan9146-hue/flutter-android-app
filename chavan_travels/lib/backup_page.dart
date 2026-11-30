
import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  bool isLoading = false;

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

  dynamic convertValue(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();}
   
    if (value is GeoPoint) {
      return {'latitude': value.latitude,'longitude': value.longitude,};}
    
    if (value is DocumentReference) {
      return value.path;}

    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), convertValue(value)),);}

    if (value is List) {
      return value.map(convertValue).toList();}
      
    return value;
  }

  Future<void> createBackup() async {
    setState(() => isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;
      final Map<String, dynamic> backupData = {};

      for (final collectionName in collections) {
        final snapshot =
            await firestore.collection(collectionName).get();

        backupData[collectionName] = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            'data': convertValue(doc.data()),
          };
        }).toList();

        // Booking मधील nested payment history सुद्धा Backup करणे.
        if (collectionName == 'bookings') {
          final Map<String, dynamic> paymentData = {};

          for (final booking in snapshot.docs) {
            final payments = await firestore
                .collection('bookings')
                .doc(booking.id)
                .collection('payments')
                .get();

            paymentData[booking.id] = payments.docs.map((payment) {
              return {
                'id': payment.id,
                'data': convertValue(payment.data()),
              };
            }).toList();
          }

          backupData['booking_payments'] = paymentData;
        }
      }

      backupData['backup_info'] = {
        'business': 'Chavan Tours & Travels',
        'backup_date': DateTime.now().toIso8601String(),
        'format_version': 1,
      };

      final jsonString = const JsonEncoder.withIndent('  ')
          .convert(backupData);

      final bytes = Uint8List.fromList(
        utf8.encode(jsonString),
      );

      final fileName =
          'Chavan_Travels_Backup_${DateTime.now().millisecondsSinceEpoch}';

      await FileSaver.instance.saveFile(
        name: fileName,
        bytes: bytes,
        fileExtension: 'json',
        mimeType: MimeType.json,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup file created successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Backup'),
      ),
      body: Center(
        child: Padding(padding: const EdgeInsets.all(24),
          child: Column( mainAxisAlignment: MainAxisAlignment.center,
            children: [const Icon(Icons.backup,size: 80, color: Colors.blue,),
              const SizedBox(height: 20),

              const Text( 'Chavan Tours & Travels',
                style: TextStyle( fontSize: 22, fontWeight: FontWeight.bold,),
              ),

              const SizedBox(height: 10),
              const Text('Save your business data in a JSON backup file.',textAlign: TextAlign.center,),
              
              const SizedBox(height: 25),
              SizedBox( width: 220,
                child: ElevatedButton.icon(onPressed: isLoading ? null : createBackup,icon: const Icon(Icons.download),
                  label: Text(isLoading ? 'Creating Backup...' : 'Backup Now',),
                ),
              ),
              if (isLoading) ...[
                const SizedBox(height: 20),
                const CircularProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
