import 'package:flutter/material.dart';

import '../../widgets/activity_list.dart';
import '../../widgets/module_view.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleView(
      title: 'Activity Log',
      subtitle: 'كل إجراء محفوظ بالتاريخ والوقت واسم الموظف',
      actions: ['فلترة', 'تصدير', 'طباعة'],
      children: [
        ActivityList(
          items: [
            '09:12 ص - سالم المطيري - تسجيل دخول',
            '09:44 ص - فهد الزهراني - إنشاء فاتورة #1024',
            '10:21 ص - المدير - تعديل أسعار غسيل VIP',
            '11:03 ص - سالم المطيري - استخدام خصم',
            '12:00 ص - النظام - تحديث اليوم تلقائياً',
          ],
        ),
      ],
    );
  }
}
