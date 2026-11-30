
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DashboardStats extends StatelessWidget {
  const DashboardStats({super.key});

  static const Color royalBlue = Color(0xFF123B7A);
  static const Color darkBlue = Color(0xFF082653);
  static const Color gold = Color(0xFFD4AF37);

  Stream<int> countStream(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<double> totalStream(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) {
      double total = 0;

      for (final doc in snapshot.docs) {
        total += _readAmount(doc.data()['amount']);
      }

      return total;
    });
  }

  double _readAmount(dynamic amount) {
    if (amount is num) {
      return amount.toDouble();
    }

    if (amount is String) {
      return double.tryParse(amount) ?? 0;
    }

    return 0;
  }

  Widget _statCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.09),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 27,
                ),
              ),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),

          const SizedBox(height: 19),

          Text(
            title,
            style: const TextStyle(
              color: Colors.blueGrey,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: darkBlue,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            subtitle,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingCard() {
    return Container(
      width: 230,
      height: 155,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const CircularProgressIndicator(
        color: royalBlue,
      ),
    );
  }

  Widget _streamCard({
    required String title,
    required Stream<dynamic> stream,
    required IconData icon,
    required Color color,
    required String subtitle,
    bool isCurrency = false,
  }) {
    return StreamBuilder<dynamic>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _statCard(
            context: context,
            title: title,
            value: 'Error',
            icon: icon,
            color: color,
            subtitle: 'Unable to load data',
          );
        }

        if (!snapshot.hasData) {
          return _loadingCard();
        }

        final dynamic rawValue = snapshot.data;
        final double number = rawValue is num
            ? rawValue.toDouble()
            : 0;

        final String value = isCurrency
            ? '₹${number.toStringAsFixed(2)}'
            : number.toInt().toString();

        return _statCard(
          context: context,
          title: title,
          value: value,
          icon: icon,
          color: color,
          subtitle: subtitle,
        );
      },
    );
  }

  Widget _netProfitCard() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('income')
          .snapshots(),
      builder: (context, incomeSnapshot) {
        if (incomeSnapshot.hasError) {
          return _statCard(
            context: context,
            title: 'Net Profit',
            value: 'Error',
            icon: Icons.trending_up,
            color: Colors.teal,
            subtitle: 'Unable to load data',
          );
        }

        if (!incomeSnapshot.hasData) {
          return _loadingCard();
        }

        double income = 0;

        for (final doc in incomeSnapshot.data!.docs) {
          income += _readAmount(doc.data()['amount']);
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('expenses')
              .snapshots(),
          builder: (context, expenseSnapshot) {
            if (expenseSnapshot.hasError) {
              return _statCard(
                context: context,
                title: 'Net Profit',
                value: 'Error',
                icon: Icons.trending_up,
                color: Colors.teal,
                subtitle: 'Unable to load expenses',
              );
            }

            if (!expenseSnapshot.hasData) {
              return _loadingCard();
            }

            double expenses = 0;

            for (final doc in expenseSnapshot.data!.docs) {
              expenses += _readAmount(doc.data()['amount']);
            }

            final double profit = income - expenses;

            return _statCard(
              context: context,
              title: 'Net Profit',
              value: '₹${profit.toStringAsFixed(2)}',
              icon: Icons.trending_up,
              color: profit >= 0 ? Colors.teal : Colors.red,
              subtitle: 'Income minus expenses',
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        final double cardWidth = width >= 1100
            ? (width - 60) / 4
            : width >= 650
                ? (width - 30) / 3
                : (width - 15) / 2;

        return Wrap(
          spacing: 15,
          runSpacing: 15,
          children: [
            SizedBox(
              width: cardWidth,
              child: _netProfitCard(),
            ),

            SizedBox(
              width: cardWidth,
              child: _streamCard(
                title: 'Total Vehicles',
                stream: countStream('vehicles'),
                icon: Icons.directions_car,
                color: Colors.blue,
                subtitle: 'Registered vehicles',
              ),
            ),

            SizedBox(
              width: cardWidth,
              child: _streamCard(
                title: 'Total Bookings',
                stream: countStream('bookings'),
                icon: Icons.book_online,
                color: Colors.green,
                subtitle: 'Total bookings',
              ),
            ),

            SizedBox(
              width: cardWidth,
              child: _streamCard(
                title: 'Total Drivers',
                stream: countStream('drivers'),
                icon: Icons.people,
                color: Colors.orange,
                subtitle: 'Registered drivers',
              ),
            ),

            SizedBox(
              width: cardWidth,
              child: _streamCard(
                title: 'Total Income',
                stream: totalStream('income'),
                icon: Icons.currency_rupee,
                color: Colors.purple,
                subtitle: 'Total business income',
                isCurrency: true,
              ),
            ),

            SizedBox(
              width: cardWidth,
              child: _streamCard(
                title: 'Total Expenses',
                stream: totalStream('expenses'),
                icon: Icons.money_off,
                color: Colors.red,
                subtitle: 'Total business expenses',
                isCurrency: true,
              ),
            ),
          ],
        );
      },
    );
  }
}
