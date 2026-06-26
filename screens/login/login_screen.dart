import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_helpers.dart';
import '../../widgets/brand_mark.dart';
import '../dashboard/management_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _firestore = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController(text: 'الأدمن');
  final _phone = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;
  bool _checkingAdmin = true;
  bool _hasAdmin = true;

  @override
  void initState() {
    super.initState();
    _loadAdminState();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _loadAdminState() async {
    try {
      final hasAdmin = await _firestore.hasAdminAccount();
      if (mounted) {
        setState(() {
          _hasAdmin = hasAdmin;
          _checkingAdmin = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _checkingAdmin = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      if (_hasAdmin) {
        await _login();
      } else {
        await _createFirstAdmin();
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) showAppSnack(context, _authMessage(error));
    } catch (error) {
      if (mounted) showAppSnack(context, 'حصل خطأ، راجع اتصال Firebase وحاول تاني.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _login() async {
    final credential = await _auth.signInWithPhoneAndPassword(
      phone: _phone.text,
      password: _password.text,
    );
    final uid = credential.user?.uid;
    if (uid == null) throw StateError('Missing user id');

    final profile = await _firestore.getUserProfile(uid);
    if (profile == null || profile['active'] == false) {
      await _auth.signOut();
      if (mounted) {
        showAppSnack(context, 'الحساب غير موجود في Firestore أو غير مفعل.');
      }
      return;
    }

    final role = (profile['role'] as String?) ?? 'Cashier';
    final name = (profile['name'] as String?) ?? roleLabel(role);
    await _openDashboard(role: role, userName: name);
  }

  Future<void> _createFirstAdmin() async {
    final credential = await _auth.createAdminAccount(
      phone: _phone.text,
      password: _password.text,
    );
    final uid = credential.user?.uid;
    if (uid == null) throw StateError('Missing admin id');

    await _firestore.saveAdminProfile(
      uid: uid,
      phone: _phone.text,
      name: _name.text.trim().isEmpty ? 'الأدمن' : _name.text.trim(),
    );
    await _openDashboard(role: 'Admin', userName: _name.text.trim());
  }

  Future<void> _openDashboard({
    required String role,
    required String userName,
  }) async {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ManagementShell(
          role: role,
          userName: userName.isEmpty ? roleLabel(role) : userName,
          darkMode: widget.darkMode,
          onThemeChanged: widget.onThemeChanged,
        ),
      ),
    );
  }

  String _authMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        'رقم الموبايل أو كلمة المرور غير صحيحة.',
      'email-already-in-use' => 'رقم الأدمن متسجل بالفعل.',
      'weak-password' => 'كلمة المرور لازم تكون 6 حروف أو أرقام على الأقل.',
      _ => error.message ?? 'تعذر تسجيل الدخول.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final firstAdminMode = !_checkingAdmin && !_hasAdmin;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 820;
            return Row(
              children: [
                if (wide) const _LoginVisual(),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(22),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _LoginHeader(
                                darkMode: widget.darkMode,
                                onThemeChanged: widget.onThemeChanged,
                              ),
                              const SizedBox(height: 26),
                              if (firstAdminMode)
                                const _FirstAdminNotice()
                              else
                                const _LoginNotice(),
                              const SizedBox(height: 16),
                              if (firstAdminMode) ...[
                                TextFormField(
                                  controller: _name,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'اسم الأدمن',
                                    prefixIcon: Icon(Icons.person),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                controller: _phone,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'رقم الموبايل',
                                  prefixIcon: Icon(Icons.phone_iphone),
                                ),
                                validator: (value) {
                                  final phone =
                                      AuthService.normalizePhone(value ?? '');
                                  if (phone.length < 10) {
                                    return 'اكتب رقم موبايل صحيح';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _password,
                                obscureText: true,
                                onFieldSubmitted: (_) => _submit(),
                                decoration: const InputDecoration(
                                  labelText: 'كلمة المرور',
                                  prefixIcon: Icon(Icons.lock),
                                ),
                                validator: (value) {
                                  if ((value ?? '').length < 6) {
                                    return 'كلمة المرور 6 حروف أو أرقام على الأقل';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 18),
                              FilledButton.icon(
                                onPressed:
                                    _loading || _checkingAdmin ? null : _submit,
                                icon: _loading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Icon(
                                        firstAdminMode
                                            ? Icons.admin_panel_settings
                                            : Icons.login,
                                      ),
                                label: Text(
                                  firstAdminMode
                                      ? 'إنشاء حساب الأدمن'
                                      : 'دخول النظام',
                                ),
                              ),
                              TextButton(
                                onPressed: _loading
                                    ? null
                                    : () async {
                                        if (_phone.text.trim().isEmpty) {
                                          showAppSnack(
                                            context,
                                            'اكتب رقم الموبايل الأول.',
                                          );
                                          return;
                                        }
                                        try {
                                          await _auth.sendPasswordReset(
                                            _phone.text,
                                          );
                                          if (context.mounted) {
                                            showAppSnack(
                                              context,
                                              'تم إرسال رابط استعادة كلمة المرور.',
                                            );
                                          }
                                        } catch (_) {
                                          if (context.mounted) {
                                            showAppSnack(
                                              context,
                                              'تأكد أن الرقم متسجل في Firebase Auth.',
                                            );
                                          }
                                        }
                                      },
                                child: const Text('نسيت كلمة المرور؟'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LoginVisual extends StatelessWidget {
  const _LoginVisual();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('images/Hit2.jpeg', fit: BoxFit.cover),
          Container(color: const Color(0xAA06111D)),
          const Padding(
            padding: EdgeInsets.all(36),
            child: Align(
              alignment: Alignment.bottomRight,
              child: Text(
                'كل غسلة، كل دعوة، وكل خصم متسجلين في Firebase لحظة بلحظة.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({
    required this.darkMode,
    required this.onThemeChanged,
  });

  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(size: 56),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hit Car Wash',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text('تسجيل دخول الأدمن والكاشير'),
            ],
          ),
        ),
        IconButton(
          tooltip: 'تبديل الوضع',
          onPressed: () => onThemeChanged(!darkMode),
          icon: Icon(darkMode ? Icons.light_mode : Icons.dark_mode),
        ),
      ],
    );
  }
}

class _LoginNotice extends StatelessWidget {
  const _LoginNotice();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.verified_user),
        title: Text('دخول برقم الموبايل'),
        subtitle: Text('الأدمن والكاشير يدخلوا بالرقم والباسورد المسجلين في Firebase.'),
      ),
    );
  }
}

class _FirstAdminNotice extends StatelessWidget {
  const _FirstAdminNotice();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.admin_panel_settings),
        title: Text('إنشاء أول أدمن'),
        subtitle: Text('الزر ده يظهر فقط لو مافيش أي أدمن في users على Firestore.'),
      ),
    );
  }
}
