
import 'package:chavan_travels/booking_payment_history_page.dart'
    as payment_history;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'dashboard_analytics.dart';
import 'app_theme.dart';
import 'backup_page.dart';
import 'booking_list_page.dart';
import 'booking_page.dart';
import 'booking_payment_page.dart';
import 'customer_list_page.dart';
import 'dashboard_stats.dart';
import 'driver_list_page.dart';
import 'driver_page.dart';
import 'expense_list_page.dart';
import 'expense_page.dart';
import 'firebase_options.dart';
import 'income_list_page.dart';
import 'income_page.dart';
import 'login_page.dart';
import 'maintenance_list_page.dart';
import 'maintenance_page.dart';
import 'owner_payment_history_page.dart';
import 'owner_payment_page.dart';
import 'owner_payment_report_page.dart';
import 'reports_page.dart';
import 'restore_page.dart';
import 'trip_list_page.dart';
import 'trip_page.dart';
import 'vehicle_list_page.dart';
import 'vehicle_page.dart';
import 'vehicle_reports_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ChavanTravelsApp());
}

class ChavanTravelsApp extends StatelessWidget {
  const ChavanTravelsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chavan Tours & Travels',
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          return const DashboardPage();
        }

        return const LoginPage();
      },
    );
  }
}

// ======================================================
// PREMIUM DASHBOARD
// ======================================================

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const Color royalBlue = Color(0xFF123B7A);
  static const Color darkBlue = Color(0xFF082653);
  static const Color gold = Color(0xFFD4AF37);
  static const Color background = Color(0xFFF4F7FC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Chavan Tours & Travels',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(
              Icons.directions_car,
              color: gold,
              size: 27,
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1450),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeBanner(),

                const SizedBox(height: 30),

                const Text(
                  'Business Overview',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Your business performance at a glance',
                  style: TextStyle(
                    color: Colors.blueGrey,
                  ),
                ),

                const SizedBox(height: 18),
                const DashboardStats(),

                const SizedBox(height: 25),
                const DashboardAnalytics(),

                const SizedBox(height: 32),

                const Row(
                  children: [
                    Icon(
                      Icons.flash_on,
                      color: gold,
                      size: 27,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: darkBlue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                const Text(
                  'Manage your travel business easily',
                  style: TextStyle(
                    color: Colors.blueGrey,
                  ),
                ),

                const SizedBox(height: 18),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;

                    final cardWidth = width >= 1100
                        ? (width - 36) / 4
                        : width >= 650
                            ? (width - 24) / 3
                            : (width - 12) / 2;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _actionCard(
                          context,
                          Icons.directions_car,
                          'Add Vehicle',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.book_online,
                          'New Booking',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.person_add,
                          'Add Driver',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.route,
                          'Add Trip',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.build,
                          'Add Maintenance',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.money_off,
                          'Add Expense',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.currency_rupee,
                          'Add Income',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.payment,
                          'Add Payment',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.payments,
                          'Owner Payment',
                          cardWidth,
                        ),
                        _actionCard(
                          context,
                          Icons.analytics,
                          'Owner Monthly Report',
                          cardWidth,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 35),

                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ======================================================
  // WELCOME BANNER
  // ======================================================

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            royalBlue,
            darkBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: royalBlue.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        '✦  PREMIUM TRAVEL MANAGEMENT',
                        style: TextStyle(
                          color: gold,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Chavan Tours & Travels',
                      style: TextStyle(
                        color: gold,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Your Journey, Our Responsibility!',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              if (constraints.maxWidth > 430)
                const Padding(
                  padding: EdgeInsets.only(left: 15),
                  child: Icon(
                    Icons.directions_bus_filled_rounded,
                    color: gold,
                    size: 90,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // ======================================================
  // QUICK ACTION CARDS
  // ======================================================

  Widget _actionCard(
    BuildContext context,
    IconData icon,
    String title,
    double width,
  ) {
    return SizedBox(
      width: width,
      height: 105,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () {
            _openAction(context, title);
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: gold.withValues(alpha: 0.45),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 9,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: royalBlue,
                  size: 27,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: darkBlue,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 12,
                      color: gold,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ======================================================
  // FOOTER
  // ======================================================

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          const Icon(
            Icons.directions_car,
            color: gold,
            size: 30,
          ),

          const SizedBox(height: 8),

          const Text(
            'CHAVAN TOURS & TRAVELS',
            style: TextStyle(
              color: royalBlue,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Your Journey, Our Responsibility!',
            style: TextStyle(
              color: gold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // DRAWER
  // ======================================================

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  royalBlue,
                  darkBlue,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Icon(
                  Icons.directions_bus,
                  color: gold,
                  size: 40,
                ),

                SizedBox(height: 10),

                Text(
                  'Chavan Tours & Travels',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  'Your Journey, Our Responsibility',
                  style: TextStyle(
                    color: gold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          _menu(context, Icons.dashboard, 'Dashboard'),
          _menu(context, Icons.directions_car, 'Vehicles'),
          _menu(context, Icons.book_online, 'Bookings'),
          _menu(context, Icons.people, 'Drivers'),
          _menu(context, Icons.route, 'Trips'),
          _menu(context, Icons.build, 'Maintenance'),
          _menu(context, Icons.account_balance_wallet, 'Expenses'),
          _menu(context, Icons.account_balance, 'Income'),
          _menu(context, Icons.bar_chart, 'Reports'),
          _menu(context, Icons.directions_bus, 'Vehicle Reports'),
          _menu(context, Icons.payment, 'Booking Payments'),
          _menu(context, Icons.history, 'Payment History'),
          _menu(context, Icons.people_alt, 'Customers'),
          _menu(context, Icons.payments, 'Owner Payments'),
          _menu(context, Icons.history, 'Owner Payment History'),
          _menu(context, Icons.analytics, 'Owner Monthly Report'),
          _menu(context, Icons.backup, 'Data Backup'),
          _menu(context, Icons.settings_backup_restore, 'Data Restore'),
        ],
      ),
    );
  }

  Widget _menu(
    BuildContext context,
    IconData icon,
    String title,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: royalBlue,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        _openMenu(context, title);
      },
    );
  }

  // ======================================================
  // MENU NAVIGATION
  // ======================================================

  void _openMenu(
    BuildContext context,
    String title,
  ) {
    if (title == 'Dashboard') {
      return;
    }

    if (title == 'Vehicles') {
      _push(context, const VehicleListPage());
    } else if (title == 'Drivers') {
      _push(context, const DriverListPage());
    } else if (title == 'Customers') {
      _push(context, const CustomerListPage());
    } else if (title == 'Bookings') {
      _push(context, const BookingListPage());
    } else if (title == 'Booking Payments') {
      _push(context, const BookingPaymentPage());
    } else if (title == 'Payment History') {
      _push(
        context,
        payment_history.BookingPaymentHistoryPage(),
      );
    } else if (title == 'Owner Payments') {
      _push(context, const OwnerPaymentPage());
    } else if (title == 'Owner Payment History') {
      _push(context, const OwnerPaymentHistoryPage());
    } else if (title == 'Owner Monthly Report') {
      _push(context, const OwnerPaymentReportPage());
    } else if (title == 'Data Backup') {
      _push(context, const BackupPage());
    } else if (title == 'Data Restore') {
      _push(context, const RestorePage());
    } else if (title == 'Trips') {
      _push(context, const TripListPage());
    } else if (title == 'Maintenance') {
      _push(context, const MaintenanceListPage());
    } else if (title == 'Expenses') {
      _push(context, const ExpenseListPage());
    } else if (title == 'Income') {
      _push(context, const IncomeListPage());
    } else if (title == 'Reports') {
      _push(context, const ReportsPage());
    } else if (title == 'Vehicle Reports') {
      _push(context, const VehicleReportsPage());
    }
  }

  // ======================================================
  // QUICK ACTION NAVIGATION
  // ======================================================

  void _openAction(
    BuildContext context,
    String title,
  ) {
    if (title == 'Add Vehicle') {
      _push(context, const VehiclePage());
    } else if (title == 'Add Driver') {
      _push(context, const DriverPage());
    } else if (title == 'New Booking') {
      _push(context, const BookingPage());
    } else if (title == 'Add Trip') {
      _push(context, const TripPage());
    } else if (title == 'Add Maintenance') {
      _push(context, const MaintenancePage());
    } else if (title == 'Add Income') {
      _push(context, const IncomePage());
    } else if (title == 'Add Expense') {
      _push(context, const ExpensePage());
    } else if (title == 'Add Payment') {
      _push(context, const BookingPaymentPage());
    } else if (title == 'Owner Payment') {
      _push(context, const OwnerPaymentPage());
    } else if (title == 'Owner Monthly Report') {
      _push(context, const OwnerPaymentReportPage());
    }
  }

  // ======================================================
  // COMMON NAVIGATION
  // ======================================================

  void _push(
    BuildContext context,
    Widget page,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );
  }
}
