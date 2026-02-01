import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/home_screen.dart';
import '../screens/citizens_list_screen.dart';
import '../screens/citizen_create_screen.dart';
import '../screens/citizens_trash_screen.dart';
import '../screens/users_list_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/roles_screen.dart';

class Sidebar extends StatelessWidget {
  final String? currentRoute;

  const Sidebar({super.key, this.currentRoute});

  IconData _getIcon(String? iconName) {
    switch (iconName) {
      case 'home':
        return Icons.home;
      case 'users':
        return Icons.people;
      case 'user-plus':
        return Icons.person_add;
      case 'bar-chart':
        return Icons.bar_chart;
      case 'settings':
      case 'user-cog':
        return Icons.settings;
      case 'shield':
        return Icons.shield;
      default:
        return Icons.home;
    }
  }

  void _navigateToRoute(BuildContext context, String? route) {
    if (route == null || route.isEmpty || route == '#') return;

    // Close drawer first
    Navigator.pop(context);

    // Map routes to screens
    switch (route) {
      case '/dashboard':
      case '/':
        // For dashboard, replace to avoid back stack issues
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case '/citizens':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CitizensListScreen()),
        );
        break;
      case '/citizens/create':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CitizenCreateScreen()),
        );
        break;
      case '/citizens/trash':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CitizensTrashScreen()),
        );
        break;
      case '/users':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const UsersListScreen()),
        );
        break;
      case '/reports':
      case '/reports/citizens':
      case '/reports/registrations':
      case '/reports/users':
      case '/reports/summary':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportsScreen()),
        );
        break;
      case '/roles':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RolesScreen()),
        );
        break;
      default:
        // Try to navigate by route name
        Navigator.pushNamed(context, route);
        break;
    }
  }

  Widget _buildMenuItem(BuildContext context, Map<String, dynamic> menu) {
    final isActive = currentRoute == menu['route'];
    final children = menu['children'];
    final hasChildren = children is List && children.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => _navigateToRoute(context, menu['route']),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.blue[800]?.withOpacity(0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _getIcon(menu['icon']),
                  size: 20,
                  color: isActive ? Colors.blue[800] : Colors.grey.shade700,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    menu['label'] ?? menu['name'] ?? '',
                    style: TextStyle(
                      color: isActive ? Colors.blue[800] : Colors.grey.shade700,
                      fontWeight: isActive
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasChildren)
          Padding(
            padding: const EdgeInsets.only(left: 32.0, top: 4),
            child: Column(
              children: List<Widget>.from(
                children.map<Widget>((child) => _buildMenuItem(context, child)),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final menus = authProvider.menus;

    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              height: 150,
              padding: const EdgeInsets.all(30.0),
              decoration: BoxDecoration(
                color: Colors.blue[800],
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NIRA System',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'National Identification Registration Authority',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Menu Title
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Menu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ),

            // Menu Items
            Expanded(
              child: authProvider.isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            'Loading menu...',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    )
                  : menus.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'No menu items available',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: menus.length,
                      itemBuilder: (context, index) {
                        return _buildMenuItem(context, menus[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
