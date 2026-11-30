
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DashboardAnalytics extends StatelessWidget {
  const DashboardAnalytics({super.key});

  static const royalBlue = Color(0xFF123B7A);
  static const gold = Color(0xFFD4AF37);

  double _amount(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  Stream<double> _totalStream(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) {
      double total = 0;
      for (final doc in snapshot.docs) {
        total += _amount(doc.data()['amount']);
      }
      return total;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<double>(
      stream: _totalStream('income'),
      builder: (context, incomeSnapshot) {
        if (incomeSnapshot.hasError) {
          return const Text('Unable to load income data');
        }
        if (!incomeSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<double>(
          stream: _totalStream('expenses'),
          builder: (context, expenseSnapshot) {
            if (expenseSnapshot.hasError) {
              return const Text('Unable to load expense data');
            }
            if (!expenseSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final income = incomeSnapshot.data!;
            final expenses = expenseSnapshot.data!;
            final profit = income - expenses;
            final maxValue = [
              income,
              expenses,
              1.0,
            ].reduce((a, b) => a > b ? a : b);

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: gold.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: royalBlue.withValues(alpha: 0.07),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Income vs Expenses',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: royalBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Live business financial overview',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 25),

                  _bar(
                    'Income',
                    income,
                    maxValue,
                    Colors.teal,
                  ),
                  const SizedBox(height: 22),
                  _bar(
                    'Expenses',
                    expenses,
                    maxValue,
                    Colors.redAccent,
                  ),

                  const SizedBox(height: 25),
                  const Divider(),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Net Profit',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        '₹${profit.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: profit >= 0 ? Colors.teal : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _bar(
    String title,
    double amount,
    double maxValue,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: (amount / maxValue).clamp(0.0, 1.0),
            minHeight: 15,
            backgroundColor: Colors.grey.shade200,
            color: color,
          ),
        ),
      ],
    );
  }
}
