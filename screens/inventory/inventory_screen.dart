import 'package:flutter/material.dart';

import '../../models/stock_item.dart';
import '../../widgets/feature_cards.dart';
import '../../widgets/module_view.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleView(
      title: 'إدارة المخزون',
      subtitle: 'مشتريات وخصم منتجات وجرد وتنبيه نقص الكمية',
      actions: ['إضافة منتج', 'شراء منتجات', 'خصم منتجات', 'جرد المخزون'],
      children: [
        StockList(
          items: [
            StockItem('شامبو تلميع', 12, 30),
            StockItem('فوط مايكروفايبر', 46, 60),
            StockItem('ملمع إطارات', 7, 25),
          ],
        ),
      ],
    );
  }
}
