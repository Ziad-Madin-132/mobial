import 'package:flutter/material.dart';

import '../../models/record_item.dart';
import '../../widgets/data_cards.dart';
import '../../widgets/feature_cards.dart';
import '../../widgets/module_view.dart';

class CarsScreen extends StatelessWidget {
  const CarsScreen({super.key});

  static const _cars = [
    RecordItem('تويوتا كامري 2023', 'أبيض', 'داخل المغسلة', 'تسليم 05:40 م'),
    RecordItem('GMC يوكن 2021', 'أسود', 'تنظيف داخلي', 'دخلت 04:15 م'),
    RecordItem('هيونداي سوناتا', 'فضي', 'جاهزة', 'ملاحظات: خدش بسيط'),
  ];

  @override
  Widget build(BuildContext context) {
    return const ModuleView(
      title: 'إدارة السيارات',
      subtitle: 'تسجيل حالة السيارة ووقت الدخول والتسليم والملاحظات',
      actions: ['تسجيل سيارة', 'تعديل بيانات', 'حذف سيارة', 'تحديث الحالة'],
      children: [
        StatusTimeline(),
        DataCards(items: _cars),
      ],
    );
  }
}
