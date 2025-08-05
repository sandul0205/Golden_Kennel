import 'package:flutter/material.dart';
import 'package:golden_kennel/pages/login_page.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final List<_DashboardItem> _items = [
    _DashboardItem('Diet Plans', Icons.restaurant_menu, '/dietPlanPage'),
    _DashboardItem('Appointments', Icons.event, '/appointments'),
    _DashboardItem('Store Items', Icons.store, '/storeItems'),
    _DashboardItem('Sales Summery', Icons.description, '/manage_sales'),
    _DashboardItem('Orders', Icons.shopping_cart, '/manageOrders'),
    _DashboardItem('Vet Visits', Icons.local_hospital, '/vetVisits'),
  ];

  void _onLogout() {
    // TODO: Clear any stored auth tokens here if necessary
    // Then navigate to your login screen, replacing the entire stack:
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
      (route) => false, // This will remove all previous routes
      arguments: {'message': 'You have been logged out.'},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _onLogout,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final item = _items[index];
            return GestureDetector(
              onTap: () => Navigator.pushNamed(context, item.route),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, size: 48, color: Colors.blueAccent),
                    const SizedBox(height: 12),
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardItem {
  final String title;
  final IconData icon;
  final String route;

  _DashboardItem(this.title, this.icon, this.route);
}
