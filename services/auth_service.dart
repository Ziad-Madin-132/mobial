import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  static String normalizePhone(String phone) {
    var cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (cleaned.startsWith('00')) cleaned = cleaned.substring(2);
    if (cleaned.startsWith('966')) cleaned = '0${cleaned.substring(3)}';
    if (cleaned.startsWith('2') && cleaned.length > 10) {
      cleaned = '0${cleaned.substring(cleaned.length - 10)}';
    }

    return cleaned;
  }

  static String phoneEmail(String phone) {
    final normalized = normalizePhone(phone);
    return '$normalized@hit-carwash.app';
  }

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithPhoneAndPassword({
    required String phone,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: phoneEmail(phone),
      password: password,
    );
  }

  Future<UserCredential> createAdminAccount({
    required String phone,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: phoneEmail(phone),
      password: password,
    );
  }

  Future<UserCredential> createEmployeeAccount({
    required String phone,
    required String password,
  }) async {
    const appName = 'employee-account-creator';
    final app = Firebase.apps.any((app) => app.name == appName)
        ? Firebase.app(appName)
        : await Firebase.initializeApp(
            name: appName,
            options: DefaultFirebaseOptions.currentPlatform,
          );

    final employeeAuth = FirebaseAuth.instanceFor(app: app);
    final credential = await employeeAuth.createUserWithEmailAndPassword(
      email: phoneEmail(phone),
      password: password,
    );
    await employeeAuth.signOut();
    return credential;
  }

  Future<void> sendPasswordReset(String phone) {
    return _auth.sendPasswordResetEmail(email: phoneEmail(phone));
  }

  Future<void> signOut() => _auth.signOut();
}
