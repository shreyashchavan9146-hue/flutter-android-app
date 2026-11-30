
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  // Total Booking and Trip Count
  Future<int> getCount(String collection) async {
    final snapshot =
        await FirebaseFirestore.instance.collection(collection).get();

    return snapshot.docs.length;
  }

  // Read amount safely
  double readAmount(dynamic amount) {
    if (amount is num) return amount.toDouble();
    if (amount is String) return double.tryParse(amount) ?? 0;
    return 0;
  }

  // Total Income and Expenses
  Future<double> getTotal(String collection) async {
    final snapshot =
        await FirebaseFirestore.instance.collection(collection).get();

    double total = 0;

    for (var doc in snapshot.docs) {
      total += readAmount(doc.data()['amount']);
    }

    return total;
  }

  // Monthly Income and Expenses
  Future<double> getMonthlyTotal(
    String collection,
    int year,
    int month,
  ) async {
    final snapshot =
        await FirebaseFirestore.instance.collection(collection).get();

    double total = 0;

    final dateKey =
        collection == 'income' ? 'incomeDate' : 'expenseDate';

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final date = data[dateKey];

      if (date is Timestamp) {
        final dateValue = date.toDate();

        if (dateValue.year == year && dateValue.month == month) {
          total += readAmount(data['amount']);
        }
      }
    }

    return total;
  }

  // Report Card Design
  Widget reportCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Count Card
  Widget countCard(
    String title,
    Future<int> future,
    IconData icon,
    Color color,
  ) {
    return FutureBuilder<int>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return reportCard(title, 'Loading...', icon, color);
        }

        if (snapshot.hasError) {
          return reportCard(title, 'Error', icon, color);
        }

        return reportCard(
          title,
          '${snapshot.data ?? 0}',
          icon,
          color,
        );
      },
    );
  }

  // Amount Card
  Widget amountCard(
    String title,
    Future<double> future,
    IconData icon,
    Color color,
  ) {
    return FutureBuilder<double>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return reportCard(title, 'Loading...', icon, color);
        }

        if (snapshot.hasError) {
          return reportCard(title, 'Error', icon, color);
        }

        final amount = snapshot.data ?? 0;

        return reportCard(
          title,
          '₹${amount.toStringAsFixed(2)}',
          icon,
          color,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final year = now.year;
    final month = now.month;

    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final monthName = monthNames[month - 1];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Reports'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Booking and Trip Reports
          const Text(
            'Booking & Trip Reports',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          countCard(
            'Total Bookings',
            getCount('bookings'),
            Icons.book_online,
            Colors.blue,
          ),

          countCard(
            'Total Trips',
            getCount('trips'),
            Icons.directions_bus,
            Colors.green,
          ),

          const SizedBox(height: 20),

          // Financial Reports
          const Text(
            'Financial Reports',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          amountCard(
            'Total Income',
            getTotal('income'),
            Icons.trending_up,
            Colors.green,
          ),

          amountCard(
            'Total Expenses',
            getTotal('expenses'),
            Icons.trending_down,
            Colors.red,
          ),

          // Total Net Profit
          FutureBuilder<double>(
            future: Future.wait([
              getTotal('income'),
              getTotal('expenses'),
            ]).then((values) => values[0] - values[1]),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return reportCard(
                  'Net Profit',
                  'Loading...',
                  Icons.account_balance,
                  Colors.blue,
                );
              }

              if (snapshot.hasError) {
                return reportCard(
                  'Net Profit',
                  'Error',
                  Icons.account_balance,
                  Colors.red,
                );
              }

              final profit = snapshot.data ?? 0;

              return reportCard(
                'Net Profit',
                '₹${profit.toStringAsFixed(2)}',
                Icons.account_balance,
                profit >= 0 ? Colors.green : Colors.red,
              );
            },
          ),

          const SizedBox(height: 25),

          // Monthly Analytics Chart
          const MonthlyProfitChart(),

          const SizedBox(height: 25),

          // Monthly Reports
          const Text(
            'Monthly Reports',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          reportCard(
            'Selected Month',
            '$monthName $year',
            Icons.calendar_month,
            Colors.blue,
          ),

          amountCard(
            'Monthly Income',
            getMonthlyTotal('income', year, month),
            Icons.trending_up,
            Colors.green,
          ),

          amountCard(
            'Monthly Expenses',
            getMonthlyTotal('expenses', year, month),
            Icons.trending_down,
            Colors.red,
          ),

          // Monthly Profit
          FutureBuilder<double>(
            future: Future.wait([
              getMonthlyTotal('income', year, month),
              getMonthlyTotal('expenses', year, month),
            ]).then((values) => values[0] - values[1]),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return reportCard(
                  'Monthly Profit',
                  'Loading...',
                  Icons.account_balance,
                  Colors.blue,
                );
              }

              if (snapshot.hasError) {
                return reportCard(
                  'Monthly Profit',
                  'Error',
                  Icons.account_balance,
                  Colors.red,
                );
              }

              final profit = snapshot.data ?? 0;

              return reportCard(
                'Monthly Profit',
                '₹${profit.toStringAsFixed(2)}',
                Icons.account_balance,
                profit >= 0 ? Colors.green : Colors.red,
              );
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ==========================================
// MONTHLY PROFIT ANALYTICS CHART
// ==========================================

class MonthlyProfitChart extends StatelessWidget {
  const MonthlyProfitChart({super.key});

  static const Color royalBlue = Color(0xFF123B7A);

  double readAmount(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  Future<double> getMonthlyData(
    String collection,
    String dateField,
    DateTime month,
  ) async {
    final snapshot =
        await FirebaseFirestore.instance.collection(collection).get();

    double total = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final date = data[dateField];

      if (date is Timestamp) {
        final dateValue = date.toDate();

        if (dateValue.year == month.year &&
            dateValue.month == month.month) {
          total += readAmount(data['amount']);
        }
      }
    }

    return total;
  }

  Future<List<Map<String, dynamic>>> loadLastSixMonths() async {
    final now = DateTime.now();
    final result = <Map<String, dynamic>>[];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);

      final values = await Future.wait([
        getMonthlyData('income', 'incomeDate', month),
        getMonthlyData('expenses', 'expenseDate', month),
      ]);

      final income = values[0];
      final expenses = values[1];

      result.add({
        'month': month,
        'income': income,
        'expenses': expenses,
        'profit': income - expenses,
      });
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: loadLastSixMonths(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Unable to load monthly analytics'),
            ),
          );
        }

        final data = snapshot.data ?? [];

        final maxValue = data.fold<double>(
          1,
          (max, item) {
            final income = item['income'] as double;
            final expenses = item['expenses'] as double;
            final current = income > expenses ? income : expenses;

            return current > max ? current : max;
          },
        );

        return Card(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Monthly Profit Analytics',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: royalBlue,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Income vs Expenses - Last 6 Months',
                  style: TextStyle(
                    color: Colors.blueGrey,
                  ),
                ),

                const SizedBox(height: 20),

                // Chart Legend
                Row(
                  children: [
                    _legend(Colors.teal, 'Income'),
                    const SizedBox(width: 18),
                    _legend(Colors.redAccent, 'Expenses'),
                  ],
                ),

                const SizedBox(height: 20),

                // Bar Chart
                SizedBox(
                  height: 210,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: data.map((item) {
                      final income = item['income'] as double;
                      final expenses = item['expenses'] as double;
                      final month = item['month'] as DateTime;

                      final incomeHeight =
                          (income / maxValue * 150).clamp(0.0, 150.0);

                      final expenseHeight =
                          (expenses / maxValue * 150).clamp(0.0, 150.0);

                      const monthNames = [
                        'Jan',
                        'Feb',
                        'Mar',
                        'Apr',
                        'May',
                        'Jun',
                        'Jul',
                        'Aug',
                        'Sep',
                        'Oct',
                        'Nov',
                        'Dec',
                      ];

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 10,
                                    height: incomeHeight,
                                    decoration: BoxDecoration(
                                      color: Colors.teal,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),

                                  const SizedBox(width: 4),

                                  Container(
                                    width: 10,
                                    height: expenseHeight,
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              monthNames[month.month - 1],
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const Divider(height: 30),

                const Text(
                  'Monthly Net Profit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Monthly Profit List
                ...data.map((item) {
                  final month = item['month'] as DateTime;
                  final profit = item['profit'] as double;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${month.month}/${month.year}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '₹${profit.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: profit >= 0
                                ? Colors.teal
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _legend(Color color, String title) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(title),
      ],
    );
  }
}
