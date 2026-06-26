import 'package:flutter/material.dart';

import '../../utils/app_helpers.dart';
import '../../widgets/module_view.dart';
import '../../widgets/responsive_grid.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = [
      'Daily Report',
      'Weekly Report',
      'Monthly Report',
      'Yearly Report',
      'Sales Report',
      'Customer Report',
      'Employee Report',
      'Vehicle Report',
      'Oil Report',
      'Inventory Report',
      'Expense Report',
      'Profit Report',
      'Referral Report',
      'Reward Report',
      'Activity Log Report',
    ];

    return ModuleView(
      title: 'التقارير',
      subtitle: 'عرض داخل التطبيق مع تصدير PDF وExcel وطباعة',
      actions: const ['تصدير PDF', 'تصدير Excel', 'طباعة'],
      children: [
        ResponsiveGrid(
          minItemWidth: 170,
          children: [
            for (final report in reports)
              ActionChip(
                avatar: const Icon(Icons.description, size: 18),
                label: Text(report),
                onPressed: () => showAppSnack(context, 'تم فتح $report'),
              ),
          ],
        ),
      ],
    );
  }
}
