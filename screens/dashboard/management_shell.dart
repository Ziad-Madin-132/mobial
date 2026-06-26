import 'package:flutter/material.dart';

import '../../models/app_section.dart';
import '../../services/auth_service.dart';
import '../../utils/app_helpers.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/global_search_delegate.dart';
import '../cars/cars_screen.dart';
import '../customers/customers_screen.dart';
import '../inventory/inventory_screen.dart';
import '../invoices/invoices_screen.dart';
import '../login/login_screen.dart';
import '../referrals/invite_screen.dart';
import '../reports/activity_log_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import 'dashboard_screen.dart';

class ManagementShell extends StatefulWidget {
  const ManagementShell({
    super.key,
    required this.role,
    required this.userName,
    required this.darkMode,
    required this.onThemeChanged,
  });

  final String role;
  final String userName;
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<ManagementShell> createState() => _ManagementShellState();
}

class _ManagementShellState extends State<ManagementShell> {
  int _index = 0;

  late final List<AppSection> _sections = [
    const AppSection('لوحة التحكم', Icons.dashboard, DashboardScreen()),
    AppSection(
      'العملاء',
      Icons.groups,
      CustomersScreen(employeeName: widget.userName),
    ),
    const AppSection('السيارات', Icons.directions_car, CarsScreen()),
    const AppSection('الفواتير', Icons.receipt_long, InvoicesScreen()),
    const AppSection('المخزون', Icons.inventory_2, InventoryScreen()),
    AppSection(
      'الدعوات',
      Icons.share,
      InviteScreen(employeeName: widget.userName),
    ),
    const AppSection('التقارير', Icons.bar_chart, ReportsScreen()),
    const AppSection('سجل النشاط', Icons.history, ActivityLogScreen()),
    AppSection(
      'الإعدادات',
      Icons.settings,
      SettingsScreen(role: widget.role, userName: widget.userName),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final section = _sections[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text(section.title),
        actions: [
          IconButton(
            tooltip: 'بحث سريع',
            onPressed: () => showSearch(
              context: context,
              delegate: GlobalSearchDelegate(_sections),
            ),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'تبديل الوضع',
            onPressed: () => widget.onThemeChanged(!widget.darkMode),
            icon: Icon(widget.darkMode ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: () async {
              await AuthService().signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => LoginScreen(
                    darkMode: widget.darkMode,
                    onThemeChanged: widget.onThemeChanged,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: NavigationDrawer(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() => _index = value);
          Navigator.pop(context);
        },
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
            child: Row(
              children: [
                const BrandMark(size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      Text(roleLabel(widget.role)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          for (final item in _sections)
            NavigationDrawerDestination(
              icon: Icon(item.icon),
              label: Text(item.title),
            ),
        ],
      ),
      body: section.view,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showAppSnack(context, 'افتح ${section.title} واستخدم أزرار الشاشة.'),
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
    );
  }
}
