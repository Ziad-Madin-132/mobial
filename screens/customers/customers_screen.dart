import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../../utils/app_helpers.dart';
import '../../widgets/app_page.dart';
import '../../widgets/header_panel.dart';
import '../../widgets/responsive_grid.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key, required this.employeeName});

  final String employeeName;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _firestore = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _carNumber = TextEditingController();
  final _referredByPhone = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _carNumber.dispose();
    _referredByPhone.dispose();
    super.dispose();
  }

  Future<void> _saveVisit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await _firestore.registerCustomerVisit(
        name: _name.text,
        phone: _phone.text,
        carNumber: _carNumber.text,
        referredByPhone: _referredByPhone.text,
        employeeName: widget.employeeName,
      );
      _name.clear();
      _phone.clear();
      _carNumber.clear();
      _referredByPhone.clear();
      if (mounted) {
        showAppSnack(
          context,
          'تم تسجيل الغسلة. لو فيه رقم دعوة صالح الخصم اتحسب مرة واحدة.',
        );
      }
    } catch (_) {
      if (mounted) showAppSnack(context, 'تعذر حفظ العميل في Firebase.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      children: [
        const HeaderPanel(
          title: 'إدارة العملاء',
          subtitle:
              'سجل رقم العميل عند الغسلة، واكتب رقم صاحب الدعوة لتفعيل خصم 20% مرة واحدة.',
        ),
        _VisitForm(
          formKey: _formKey,
          name: _name,
          phone: _phone,
          carNumber: _carNumber,
          referredByPhone: _referredByPhone,
          saving: _saving,
          onSave: _saveVisit,
        ),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _firestore.watchCustomers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final customers = snapshot.data?.docs ?? [];
            if (customers.isEmpty) {
              return const Card(
                child: ListTile(
                  leading: Icon(Icons.groups),
                  title: Text('لسه مافيش عملاء'),
                  subtitle: Text('أول غسلة هتظهر هنا تلقائيًا من Firestore.'),
                ),
              );
            }

            return ResponsiveGrid(
              minItemWidth: 280,
              children: [
                for (final doc in customers)
                  _CustomerCard(id: doc.id, data: doc.data()),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _VisitForm extends StatelessWidget {
  const _VisitForm({
    required this.formKey,
    required this.name,
    required this.phone,
    required this.carNumber,
    required this.referredByPhone,
    required this.saving,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController carNumber;
  final TextEditingController referredByPhone;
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
                'تسجيل غسلة جديدة',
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
                        labelText: 'اسم العميل',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                  ),
                  _SizedField(
                    child: TextFormField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'رقم العميل',
                        prefixIcon: Icon(Icons.phone_iphone),
                      ),
                      validator: (value) =>
                          (value ?? '').trim().length < 10 ? 'رقم صحيح مطلوب' : null,
                    ),
                  ),
                  _SizedField(
                    child: TextFormField(
                      controller: carNumber,
                      decoration: const InputDecoration(
                        labelText: 'رقم العربية',
                        prefixIcon: Icon(Icons.directions_car),
                      ),
                    ),
                  ),
                  _SizedField(
                    child: TextFormField(
                      controller: referredByPhone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'رقم اللي دعاه',
                        prefixIcon: Icon(Icons.card_giftcard),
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
                      : const Icon(Icons.save),
                  label: const Text('حفظ الغسلة'),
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

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final name = (data['name'] as String?)?.trim();
    final visits = (data['visits'] as num?)?.toInt() ?? 0;
    final successful = (data['successfulReferrals'] as num?)?.toInt() ?? 0;
    final freeWashes = (data['freeWashes'] as num?)?.toInt() ?? 0;
    final discount = (data['availableDiscountPercent'] as num?)?.toInt() ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(
                name == null || name.isEmpty ? id : name,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: Text(data['phone'] as String? ?? id),
            ),
            const Divider(),
            _InfoLine(icon: Icons.local_car_wash, label: 'الغسلات', value: '$visits'),
            _InfoLine(
              icon: Icons.share,
              label: 'دعوات ناجحة',
              value: '$successful / 5',
            ),
            _InfoLine(
              icon: Icons.percent,
              label: 'خصم الزيارة الحالية',
              value: discount > 0 ? '$discount%' : 'لا يوجد',
            ),
            _InfoLine(
              icon: Icons.redeem,
              label: 'غسلات مجانية',
              value: '$freeWashes',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
