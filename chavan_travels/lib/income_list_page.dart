
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'income_page.dart';

class IncomeListPage extends StatelessWidget {
  const IncomeListPage({super.key});

  Future<void> deleteIncome(
    BuildContext context,
    String incomeId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Income?'),
        content: const Text(
          'Are you sure you want to delete this income record?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('income')
            .doc(incomeId)
            .delete();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Income deleted successfully!'),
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
        title: const Text('Income History'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('income')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final incomes = snapshot.data!.docs;

          if (incomes.isEmpty) {
            return const Center(
              child: Text('No income records found.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: incomes.length,
            itemBuilder: (context, index) {
              final doc = incomes[index];
              final data = doc.data() as Map<String, dynamic>;

              final amount =
                  (data['amount'] as num?)?.toDouble() ?? 0;

              final timestamp = data['incomeDate'] as Timestamp?;
              final date = timestamp?.toDate();

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(
                      Icons.currency_rupee,
                      color: Colors.green,
                    ),
                  ),
                  title: Text(
                    data['incomeType'] ?? 'Income',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Received From: ${data['receivedFrom'] ?? '-'}',
                      ),
                      Text(
                        'Description: ${data['description'] ?? '-'}',
                      ),
                      Text(
                        'Payment Mode: ${data['paymentMode'] ?? '-'}',
                      ),
                      Text(
                        'Date: ${date == null ? '-' : '${date.day}/${date.month}/${date.year}'}',
                      ),
                      Text(
                        'Amount: ₹${amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),             
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                      icon: const Icon(
                      Icons.edit,
                      color: Colors.blue,
                    ),
                    onPressed: () {
                    Navigator.push(
                      context,
                        MaterialPageRoute(
                          builder: (context) => IncomePage(
                          incomeId: doc.id,
                          existingData: data,
                        ),
                      ),
                    );
                  },
                ),
              IconButton(
            icon: const Icon(
              Icons.delete,
              color: Colors.red,
            ),
            onPressed: () {
              deleteIncome(context, doc.id);
              },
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
              builder: (context) => const IncomePage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
