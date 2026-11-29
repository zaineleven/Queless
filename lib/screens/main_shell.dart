import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'customer/customer_home_screen.dart';
import 'profile_screen.dart';
import 'provider/provider_dashboard_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isProviderMode = context.watch<AuthProvider>().isProviderMode;

    final primaryScreen = isProviderMode
        ? const ProviderDashboardScreen()
        : const CustomerHomeScreen();

    final screens = <Widget>[
      primaryScreen,
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: Icon(
              isProviderMode
                  ? Icons.storefront_outlined
                  : Icons.home_outlined,
            ),
            selectedIcon: Icon(
              isProviderMode ? Icons.storefront : Icons.home,
            ),
            label: isProviderMode ? 'Dashboard' : 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
