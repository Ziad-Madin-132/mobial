import 'package:flutter/material.dart';

import '../models/metric.dart';
import '../models/stock_item.dart';
import '../utils/app_helpers.dart';
import 'info_row.dart';
import 'metric_card.dart';
import 'responsive_grid.dart';

class HeroSummary extends StatelessWidget {
  const HeroSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [Color(0xFF0B3B5B), Color(0xFF008C8C)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تشغيل اليوم',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 6),
          const Text(
            'الوضع ممتاز، الإيرادات أعلى من متوسط الأسبوع بـ 18%',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              MiniPill('عداد مباشر: 18 سيارة'),
              MiniPill('PDF يومي تلقائي'),
              MiniPill('مزامنة أجهزة جاهزة'),
            ],
          ),
        ],
      ),
    );
  }
}

class MiniPill extends StatelessWidget {
  const MiniPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x44FFFFFF)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}

class RewardsStrip extends StatelessWidget {
  const RewardsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveGrid(
      minItemWidth: 160,
      children: const [
        MetricCard(
          metric: Metric('عدد الزيارات', '24', Icons.repeat, Color(0xFF0B3B5B)),
        ),
        MetricCard(
          metric: Metric(
            'إجمالي المدفوعات',
            '3,240 ر.س',
            Icons.payments,
            Color(0xFF188A5B),
          ),
        ),
        MetricCard(
          metric: Metric('غسلات مجانية', '2', Icons.redeem, Color(0xFFDB2777)),
        ),
        MetricCard(
          metric: Metric('الدعوات', '9', Icons.share, Color(0xFF0891B2)),
        ),
      ],
    );
  }
}

class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = ['استلام', 'غسيل', 'تلميع', 'فحص', 'تسليم'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            for (final step in steps) ...[
              Expanded(
                child: Column(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF00A6A6)),
                    const SizedBox(height: 6),
                    Text(step, textAlign: TextAlign.center),
                  ],
                ),
              ),
              if (step != steps.last)
                const Expanded(child: Divider(thickness: 2)),
            ],
          ],
        ),
      ),
    );
  }
}

class InvoicePreview extends StatelessWidget {
  const InvoicePreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'فاتورة #1024',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                const Chip(label: Text('مدفوعة')),
              ],
            ),
            const Divider(),
            const InfoRow('العميل', 'عبدالله العتيبي'),
            const InfoRow('السيارة', 'تويوتا كامري - ل ك د 7124'),
            const InfoRow('الموظف', 'سالم المطيري'),
            const InfoRow('الخدمات', 'غسيل VIP + تلميع + تنظيف داخلي'),
            const InfoRow('الخصم', '15%'),
            const InfoRow('طريقة الدفع', 'مدى'),
            const Divider(),
            const InfoRow('الإجمالي', '180 ر.س', bold: true),
          ],
        ),
      ),
    );
  }
}

class StockList extends StatelessWidget {
  const StockList({super.key, required this.items});

  final List<StockItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in items)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text('${item.current}/${item.max}'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: item.current / item.max,
                    minHeight: 8,
                    color: item.current < 15
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF00A6A6),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class ReferralCard extends StatelessWidget {
  const ReferralCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: const Icon(Icons.qr_code_2, size: 68, color: Colors.black),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'washpro.sa/r/AB-7124',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 6),
                  Text('بعد 3 دعوات ناجحة يحصل العميل على غسلة مجانية.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PermissionBanner extends StatelessWidget {
  const PermissionBanner({super.key, required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.verified_user),
        title: Text('الصلاحية الحالية: ${roleLabel(role)}'),
        subtitle: Text(permissionText(role)),
      ),
    );
  }
}

class FirebaseSetupCard extends StatelessWidget {
  const FirebaseSetupCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.cloud_sync),
        title: Text('Firebase'),
        subtitle: Text(
          'مجهز للربط بحساب ziadmasin768@gmail.com بعد إنشاء مشروع Firebase وإضافة ملفات google-services.',
        ),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
        trailing: const Icon(Icons.chevron_left),
      ),
    );
  }
}
