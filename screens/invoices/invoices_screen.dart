import 'package:flutter/material.dart';

import '../../widgets/feature_cards.dart';
import '../../widgets/module_view.dart';

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleView(
      title: 'الفواتير',
      subtitle: 'إنشاء الفواتير وطباعتها ومشاركتها PDF',
      actions: [
        'إنشاء فاتورة',
        'تعديل فاتورة',
        'حذف فاتورة',
        'طباعة',
        'مشاركة PDF',
      ],
      children: [InvoicePreview()],
    );
  }
}
