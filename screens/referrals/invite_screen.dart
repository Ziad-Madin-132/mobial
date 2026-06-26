import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/whatsapp_service.dart';
import '../../utils/app_helpers.dart';
import '../../widgets/app_page.dart';
import '../../widgets/header_panel.dart';
import '../../widgets/responsive_grid.dart';

class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key, required this.employeeName});

  final String employeeName;

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final _firestore = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _inviterName = TextEditingController();
  final _inviterPhone = TextEditingController();
  final _friendPhones = List.generate(5, (_) => TextEditingController());

  bool _saving = false;

  @override
  void dispose() {
    _inviterName.dispose();
    _inviterPhone.dispose();
    for (final controller in _friendPhones) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveAndSend() async {
    if (!_formKey.currentState!.validate()) return;

    final friends = _friendPhones
        .map((controller) => controller.text)
        .where((phone) => phone.trim().isNotEmpty)
        .toList();
    if (friends.isEmpty) {
      showAppSnack(context, 'ضيف رقم صديق واحد على الأقل.');
      return;
    }

    setState(() => _saving = true);
    try {
      await _firestore.addReferralInvites(
        inviterName: _inviterName.text,
        inviterPhone: _inviterPhone.text,
        friendPhones: friends,
        employeeName: widget.employeeName,
      );

      final inviterPhone = AuthService.normalizePhone(_inviterPhone.text);
      final inviterName = _inviterName.text.trim().isEmpty
          ? inviterPhone
          : _inviterName.text.trim();
      for (final friend in friends) {
        await WhatsAppService.sendInvite(
          phone: friend,
          inviterName: inviterName,
          inviteLink: 'https://hit-carwash.web.app/r/$inviterPhone',
        );
      }

      if (mounted) {
        showAppSnack(context, 'تم حفظ الدعوات وفتح رسائل واتساب.');
      }
    } catch (_) {
      if (mounted) {
        showAppSnack(
          context,
          'تم الحفظ لو Firebase متاح، لكن واتساب قد يحتاج جهاز مثبت عليه التطبيق.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      children: [
        const HeaderPanel(
          title: 'الدعوات والمكافآت',
          subtitle:
              'ضيف خمسة أرقام لأصدقاء العميل. كل صديق عند التسجيل يأخذ خصم 20% مرة واحدة، وبعد خمسة ناجحين صاحب الدعوة يأخذ غسلة مجانية.',
        ),
        _InviteForm(
          formKey: _formKey,
          inviterName: _inviterName,
          inviterPhone: _inviterPhone,
          friendPhones: _friendPhones,
          saving: _saving,
          onSave: _saveAndSend,
        ),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _firestore.watchReferrals(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final referrals = snapshot.data?.docs ?? [];
            if (referrals.isEmpty) {
              return const Card(
                child: ListTile(
                  leading: Icon(Icons.share),
                  title: Text('لسه مافيش دعوات'),
                  subtitle: Text('أول دعوة هتظهر هنا بعد الحفظ.'),
                ),
              );
            }

            return ResponsiveGrid(
              minItemWidth: 280,
              children: [
                for (final doc in referrals)
                  _ReferralCard(data: doc.data()),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _InviteForm extends StatelessWidget {
  const _InviteForm({
    required this.formKey,
    required this.inviterName,
    required this.inviterPhone,
    required this.friendPhones,
    required this.saving,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController inviterName;
  final TextEditingController inviterPhone;
  final List<TextEditingController> friendPhones;
  final bool saving;
  final VoidCallback onSave;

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
                'إضافة دعوات للعميل',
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
                      controller: inviterName,
                      decoration: const InputDecoration(
                        labelText: 'اسم العميل',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                  ),
                  _SizedField(
                    child: TextFormField(
                      controller: inviterPhone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'رقم صاحب الدعوة',
                        prefixIcon: Icon(Icons.phone_iphone),
                      ),
                      validator: (value) =>
                          (value ?? '').trim().length < 10 ? 'رقم صحيح مطلوب' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < friendPhones.length; i++)
                    _SizedField(
                      child: TextFormField(
                        controller: friendPhones[i],
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'رقم الصديق ${i + 1}',
                          prefixIcon: const Icon(Icons.group_add),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: saving ? null : onSave,
                  icon: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: const Text('حفظ وإرسال واتساب'),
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

class _ReferralCard extends StatelessWidget {
  const _ReferralCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final status = (data['status'] as String?) ?? 'invited';
    final completed = status == 'completed';
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(completed ? Icons.check : Icons.schedule),
        ),
        title: Text('من ${data['inviterPhone'] ?? '-'}'),
        subtitle: Text('إلى ${data['friendPhone'] ?? '-'}'),
        trailing: Chip(
          label: Text(completed ? 'استخدم الخصم' : 'في الانتظار'),
        ),
      ),
    );
  }
}
