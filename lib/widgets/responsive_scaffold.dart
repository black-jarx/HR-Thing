import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/hr_provider.dart';
import '../screens/attendance_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/employees_screen.dart';
import '../screens/leaves_screen.dart';
import '../screens/payroll_screen.dart';
import '../screens/settings_screen.dart';

class _NavItem {
  final String labelKey;
  final IconData icon;
  final IconData selectedIcon;

  const _NavItem({
    required this.labelKey,
    required this.icon,
    required this.selectedIcon,
  });
}

class ResponsiveScaffold extends StatefulWidget {
  const ResponsiveScaffold({super.key});

  @override
  State<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends State<ResponsiveScaffold> {
  int _selectedIndex = 0;

  static const _items = [
    _NavItem(
      labelKey: 'nav_dashboard',
      icon: Symbols.dashboard,
      selectedIcon: Symbols.dashboard,
    ),
    _NavItem(
      labelKey: 'nav_employees',
      icon: Symbols.group,
      selectedIcon: Symbols.group,
    ),
    _NavItem(
      labelKey: 'nav_attendance',
      icon: Symbols.event_available,
      selectedIcon: Symbols.event_available,
    ),
    _NavItem(
      labelKey: 'nav_payroll',
      icon: Symbols.payments,
      selectedIcon: Symbols.payments,
    ),
    _NavItem(
      labelKey: 'nav_leaves',
      icon: Symbols.beach_access,
      selectedIcon: Symbols.beach_access,
    ),
    _NavItem(
      labelKey: 'nav_settings',
      icon: Symbols.settings,
      selectedIcon: Symbols.settings,
    ),
  ];

  void _navigateTo(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final hr = context.watch<HrProvider>();
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final isTablet = width >= 650 && width < 900;

    if (hr.isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(s.t('loading_db')),
            ],
          ),
        ),
      );
    }

    if (hr.errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Symbols.warning, size: 48, color: theme.colorScheme.error),
                const SizedBox(height: 12),
                Text(s.t('db_init_failed'), style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(hr.errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: hr.init,
                  icon: const Icon(Symbols.refresh),
                  label: Text(s.t('retry')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final screens = [
      DashboardScreen(onNavigate: _navigateTo),
      const EmployeesScreen(),
      const AttendanceScreen(),
      const PayrollScreen(),
      const LeavesScreen(),
      const SettingsScreen(),
    ];

    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(
        key: ValueKey('$_selectedIndex-${hr.languageCode}'),
        child: screens[_selectedIndex],
      ),
    );

    if (isDesktop || isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: isDesktop,
              minExtendedWidth: 232,
              backgroundColor: theme.colorScheme.surface,
              selectedIndex: _selectedIndex,
              onDestinationSelected: _navigateTo,
              indicatorColor: theme.colorScheme.primary.withValues(alpha: 0.12),
              leading: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 16 : 8,
                  vertical: 20,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hr.companyName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              s.t('hr_dashboard'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: IconButton(
                      tooltip: hr.themeMode == ThemeMode.dark
                          ? s.t('switch_to_light')
                          : s.t('switch_to_dark'),
                      onPressed: hr.toggleTheme,
                      icon: Icon(
                        hr.themeMode == ThemeMode.dark
                            ? Symbols.light_mode
                            : Symbols.dark_mode,
                      ),
                    ),
                  ),
                ),
              ),
              destinations: _items
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon, fill: 1),
                      label: Text(s.t(item.labelKey)),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: SafeArea(
                child: content,
              ),
            ),
          ],
        ),
      );
    }

    // Smartphone layout
    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.t(_items[_selectedIndex].labelKey),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: s.t('nav_settings'),
            onPressed: () => _navigateTo(5),
            icon: Icon(
              Symbols.settings,
              fill: _selectedIndex == 5 ? 1 : 0,
            ),
          ),
          IconButton(
            tooltip: s.t('toggle_theme'),
            onPressed: hr.toggleTheme,
            icon: Icon(
              hr.themeMode == ThemeMode.dark
                  ? Symbols.light_mode
                  : Symbols.dark_mode,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(child: content),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex < 5 ? _selectedIndex : 0,
        onDestinationSelected: _navigateTo,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: _items
            .take(5)
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon, fill: 1),
                label: s.t(item.labelKey),
              ),
            )
            .toList(),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: theme.colorScheme.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hr.companyName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    s.t('local_sqlite_suite'),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < _items.length; i++)
              ListTile(
                leading: Icon(_items[i].icon),
                title: Text(s.t(_items[i].labelKey)),
                selected: _selectedIndex == i,
                onTap: () {
                  Navigator.pop(context);
                  _navigateTo(i);
                },
              ),
          ],
        ),
      ),
    );
  }
}
