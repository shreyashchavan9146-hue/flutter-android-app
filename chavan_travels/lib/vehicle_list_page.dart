
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'vehicle_page.dart';

class VehicleListPage extends StatelessWidget {
  const VehicleListPage({super.key});

  Future<void> deleteVehicle(
    BuildContext context,
    String documentId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle?'),
        content: const Text(
          'Are you sure you want to delete this vehicle?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('vehicles')
            .doc(documentId)
            .delete();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vehicle deleted successfully!'),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle List'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vehicles')
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final vehicles = snapshot.data!.docs;

          if (vehicles.isEmpty) {
            return const Center(
              child: Text(
                'No Vehicles Added Yet!',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: vehicles.length,

            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              final data =
                  vehicle.data() as Map<String, dynamic>;

              final ownership = data['ownership'] ?? 'Owned';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),

                child: Padding(
                  padding: const EdgeInsets.all(12),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            child: Icon(Icons.directions_car),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              data['vehicleNumber'] ?? 'No Number',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),

                          Text(
                            ownership,
                            style: TextStyle(
                              color: ownership == 'Attached'
                                  ? Colors.orange.shade800
                                  : Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text('Model: ${data['model'] ?? '-'}'),
                      Text('Type: ${data['vehicleType'] ?? '-'}'),
                      Text('Seats: ${data['seats'] ?? '-'}'),
                      Text('Driver: ${data['driverName'] ?? '-'}'),

                      if (ownership == 'Attached') ...[
                        const Divider(),
                        const Text(
                          'Vehicle Owner Details',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Owner Name: ${data['ownerName'] ?? '-'}',
                        ),
                        Text(
                          'Owner Mobile: ${data['ownerPhone'] ?? '-'}',
                        ),
                      ],

                      const Divider(),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VehiclePage(
                                    vehicleId: vehicle.id,
                                    existingData: data,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                          ),

                          TextButton.icon(
                            onPressed: () {
                              deleteVehicle(
                                context,
                                vehicle.id,
                              );
                            },
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            label: const Text(
                              'Delete',
                              style: TextStyle(
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
