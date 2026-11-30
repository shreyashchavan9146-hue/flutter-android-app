
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'customer_page.dart';

class CustomerListPage extends StatelessWidget {
  const CustomerListPage({super.key});

  Future<void> deleteCustomer(
    BuildContext context,
    String customerId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Customer?'),
        content: const Text(
          'Are you sure you want to delete this customer?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('customers')
            .doc(customerId)
            .delete();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Customer deleted successfully!'),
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
        title: const Text('Customer List'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('customers')
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final customers = snapshot.data!.docs;

          if (customers.isEmpty) {
            return const Center(
              child: Text('No customers found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: customers.length,

            itemBuilder: (context, index) {
              final doc = customers[index];
              final data =
                  doc.data() as Map<String, dynamic>;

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
                            child: Icon(Icons.person),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              data['customerName'] ?? 'Unknown',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Phone: ${data['phone'] ?? '-'}',
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Address: ${data['address'] ?? '-'}',
                      ),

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
                                      CustomerPage(
                                    customerId: doc.id,
                                    existingData: data,
                                  ),
                                ),
                              );
                            },

                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                            ),

                            label: const Text(
                              'Edit',
                              style: TextStyle(
                                color: Colors.blue,
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          TextButton.icon(
                            onPressed: () {
                              deleteCustomer(
                                context,
                                doc.id,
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

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const CustomerPage(),
            ),
          );
        },

        child: const Icon(Icons.add),
      ),
    );
  }
}
