import 'package:flutter/material.dart';

import '../../models/metric.dart';
import '../../widgets/activity_list.dart';
import '../../widgets/app_page.dart';
import '../../widgets/feature_cards.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/responsive_grid.dart';
import '../../widgets/section_title.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = [
      Metric(
        'السيارات داخل المغسلة',
        '18',
        Icons.local_car_wash,
        const Color(0xFF0B3B5B),
      ),
      Metric(
        'السيارات المنتهية',
        '42',
        Icons.check_circle,
        const Color(0xFF188A5B),
      ),
      Metric(
        'عملاء اليوم',
        '57',
        Icons.person_add_alt,
        const Color(0xFF00A6A6),
      ),
      Metric('عملاء جدد', '11', Icons.group_add, const Color(0xFF6B5DD3)),
      Metric('عملاء متكررون', '31', Icons.repeat, const Color(0xFF7A4E1D)),
      Metric('الإيرادات', '8,940 ر.س', Icons.payments, const Color(0xFF188A5B)),
      Metric(
        'الأرباح',
        '4,620 ر.س',
        Icons.trending_up,
        const Color(0xFF0B7A75),
      ),
      Metric(
        'المصروفات',
        '2,180 ر.س',
        Icons.account_balance_wallet,
        const Color(0xFFC2410C),
      ),
      Metric('عمليات الغسيل', '73', Icons.water_drop, const Color(0xFF2563EB)),
      Metric('تغيير زيت', '9', Icons.oil_barrel, const Color(0xFF9333EA)),
      Metric('خصومات', '14', Icons.percent, const Color(0xFFB45309)),
      Metric('غسلات مجانية', '6', Icons.redeem, const Color(0xFFDB2777)),
      Metric('الدعوات', '28', Icons.share, const Color(0xFF0891B2)),
      Metric(
        'تنبيه المخزون',
        '3 أصناف',
        Icons.warning_amber,
        const Color(0xFFDC2626),
      ),
    ];

    return AppPage(
      children: [
        const HeroSummary(),
        ResponsiveGrid(
          minItemWidth: 170,
          children: [for (final stat in stats) MetricCard(metric: stat)],
        ),
        const SectionTitle('آخر العمليات'),
        const ActivityList(
          items: [
            'فاتورة #1024 - غسيل VIP - 180 ر.س',
            'تم تسجيل سيارة جديدة: أ ب ج 2451',
            'خصم 15% للعميل خالد العتيبي',
            'تنبيه: شامبو تلميع أقل من الحد المطلوب',
          ],
        ),
      ],
    );
  }
}
