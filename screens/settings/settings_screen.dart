import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_helpers.dart';
import '../../widgets/module_view.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.role,
    required this.userName,
  });

  final String role;
  final String userName;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _auth = AuthService();
  final _firestore = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _cashierName = TextEditingController();
  final _cashierPhone = TextEditingController();
  final _cashierPassword = TextEditingController();

  bool _creating = false;

  @override
  void dispose() {
    _cashierName.dispose();
    _cashierPhone.dispose();
    _cashierPassword.dispose();
    super.dispose();
  }

  Future<void> _createCashier() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _creating = true);
    try {
      final credential = await _auth.createEmployeeAccount(
        phone: _cashierPhone.text,
        password: _cashierPassword.text,
      );
      final uid = credential.user?.uid;
      if (uid == null) throw StateError('Missing cashier uid');

      await _firestore.saveCashierProfile(
        uid: uid,
        phone: _cashierPhone.text,
        name: _cashierName.text.trim(),
        createdBy: widget.userName,
      );

      _cashierName.clear();
      _cashierPhone.clear();
      _cashierPassword.clear();
      if (mounted) showAppSnack(context, 'تم إنشاء حساب الكاشير.');
    } on FirebaseAuthException catch (error) {
      if (mounted) showAppSnack(context, _authMessage(error));
    } catch (_) {
      if (mounted) showAppSnack(context, 'تعذر إنشاء الكاشير في Firebase.');
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  String _authMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'رقم الكاشير متسجل بالفعل.',
      'weak-password' => 'كلمة المرور لازم تكون 6 حروف أو أرقام على الأقل.',
      _ => error.message ?? 'حصل خطأ في إنشاء الحساب.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.role == 'Admin';
    return ModuleView(
      title: 'الإعدادات',
      subtitle: canEdit
          ? 'إدارة حسابات الكاشير وإعدادات المكافآت.'
          : 'الإعدادات للعرض فقط. إنشاء الكاشير متاح للأدمن.',
      actions: const [
        'Firebase Auth',
        'Firestore users',
        'قاعدة الدعوات',
        'نسخة احتياطية',
      ],
      children: [
        _SettingsInfo(canEdit: canEdit),
        if (canEdit)
          _CashierForm(
            formKey: _formKey,
            name: _cashierName,
            phone: _cashierPhone,
            password: _cashierPassword,
            creating: _creating,
            onCreate: _createCashier,
          ),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _firestore.watchUsers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final users = snapshot.data?.docs ?? [];
            return Card(
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(Icons.manage_accounts),
                    title: Text('حسابات النظام'),
                    subtitle: Text('كل الحسابات مقروءة مباشرة من Firestore.'),
                  ),
                  const Divider(height: 1),
                  if (users.isEmpty)
                    const ListTile(title: Text('لا توجد حسابات محفوظة.')),
                  for (final user in users)
                    ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text((user.data()['name'] as String?) ?? user.id),
                      subtitle: Text((user.data()['phone'] as String?) ?? ''),
                      trailing: Chip(
                        label: Text(roleLabel((user.data()['role'] as String?) ?? 'Cashier')),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SettingsInfo extends StatelessWidget {
  const _SettingsInfo({required this.canEdit});

  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.cloud_done),
            title: const Text('Firebase جاهز'),
            subtitle: const Text('الحسابات في users/employees، العملاء في customers، والدعوات في referrals.'),
            trailing: Icon(canEdit ? Icons.lock_open : Icons.lock),
          ),
          const Divider(height: 1),
          const ListTile(
            leading: Icon(Icons.card_giftcard),
            title: Text('نظام الدعوات'),
            subtitle: Text('خصم 20% للصديق مرة واحدة، وغسلة مجانية لصاحب الدعوة بعد 5 أصدقاء.'),
          ),
        ],
      ),
    );
  }
}

class _CashierForm extends StatelessWidget {
  const _CashierForm({
    required this.formKey,
    required this.name,
    required this.phone,
    required this.password,
    required this.creating,
    required this.onCreate,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController password;
  final bool creating;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'إنشاء حساب كاشير',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _SizedField(
                    child: TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'اسم الكاشير',
                        prefixIcon: Icon(Icons.badge),
                      ),
                      validator: (value) =>
                          (value ?? '').trim().isEmpty ? 'اكتب الاسم' : null,
                    ),
                  ),
                  _SizedField(
                    child: TextFormField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'رقم الموبايل',
                        prefixIcon: Icon(Icons.phone_iphone),
                      ),
                      validator: (value) =>
                          (value ?? '').trim().length < 10 ? 'رقم صحيح مطلوب' : null,
                    ),
                  ),
                  _SizedField(
                    child: TextFormField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'كلمة المرور',
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) =>
                          (value ?? '').length < 6 ? '6 حروف أو أرقام على الأقل' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: creating ? null : onCreate,
                  icon: creating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.person_add),
                  label: const Text('إنشاء الكاشير'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SizedField extends StatelessWidget {
  const _SizedField({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 260, child: child);
  }
}
