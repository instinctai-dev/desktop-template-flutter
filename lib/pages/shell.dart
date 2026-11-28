import 'package:flutter/material.dart';
import '../l10n.dart';
import 'customers_page.dart';
import 'dashboard_page.dart';
import 'settings_page.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;
  int refresh = 0; // bump to rebuild pages after restore

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final pages = [
      DashboardPage(key: ValueKey('d$refresh')),
      CustomersPage(key: ValueKey('c$refresh')),
      SettingsPage(onRestored: () => setState(() => refresh++)),
    ];
    return Scaffold(
      body: Row(children: [
        NavigationRail(
          extended: MediaQuery.of(context).size.width > 900,
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() {
            index = i;
            refresh++; // reload data when switching
          }),
          leading: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Icon(Icons.business_center, size: 32, color: Theme.of(context).colorScheme.primary),
          ),
          destinations: [
            NavigationRailDestination(icon: const Icon(Icons.dashboard_outlined), selectedIcon: const Icon(Icons.dashboard), label: Text(s.t('dashboard'))),
            NavigationRailDestination(icon: const Icon(Icons.people_outline), selectedIcon: const Icon(Icons.people), label: Text(s.t('customers'))),
            NavigationRailDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: Text(s.t('settings'))),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: pages[index]),
      ]),
    );
  }
}
