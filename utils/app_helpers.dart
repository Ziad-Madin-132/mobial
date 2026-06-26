import 'package:flutter/material.dart';

String roleLabel(String role) {
  return switch (role) {
    'Admin' => 'الأدمن',
    'Cashier' => 'الكاشير',
    'Manager' => 'المدير',
    _ => 'الموظف',
  };
}

String permissionText(String role) {
  return switch (role) {
    'Admin' => 'كل صلاحيات النظام: إنشاء كاشير، متابعة العملاء، الخصومات، والمكافآت.',
    'Cashier' => 'تسجيل العملاء والغسلات والدعوات والفواتير اليومية.',
    'Manager' => 'إدارة التشغيل والمخزون والتقارير دون تعديل إعدادات النظام.',
    _ => 'تسجيل العملاء والفواتير والخدمات وتحديث حالة السيارة فقط.',
  };
}

void showAppSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
