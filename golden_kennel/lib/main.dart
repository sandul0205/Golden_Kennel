import 'package:flutter/material.dart';
import 'package:golden_kennel/admin/adminDashboard.dart';
import 'package:golden_kennel/admin/dietPlanPage.dart';
import 'package:golden_kennel/admin/manageAppointments.dart';
import 'package:golden_kennel/admin/manageOrders.dart';
import 'package:golden_kennel/admin/manage_sales.dart';
import 'package:golden_kennel/admin/store_items_page.dart';
import 'package:golden_kennel/admin/vetVisit.dart';
import 'package:golden_kennel/pages/onboarding_pages.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:golden_kennel/pages/login_page.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Golden Kennel',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
      ),
      initialRoute: '/',
      routes: {
        '/':      (_) =>  OnboardingScreen(),
        '/login':                (_) => const LoginPage(),
        '/admin':           (_) => const AdminDashboard(),
        '/dietPlanPage':    (_) => const DietPlanPage(),
         '/appointments':    (_) => const ManageAppointmentsPage(),
         '/storeItems':      (_) => const StoreItemsPage(),
        '/manage_sales':  (_) =>  ManageSalesPage(),
         '/manageOrders':          (_) =>  ManageOrdersPage(),
         '/vetVisits':       (_) =>  VetVisitPage(),
        // '/vaccinations':    (_) => const VaccinationsPage(),
      },
    );
  }
}
