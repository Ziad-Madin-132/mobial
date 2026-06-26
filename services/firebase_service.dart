import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import 'firestore_service.dart';

class FirebaseService {
  const FirebaseService._();

  static Future<void> initialize() async {
    if (Firebase.apps.isNotEmpty) return;

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    unawaited(
      FirestoreService().seedInitialData().catchError((_) {
        // The app must open even if Firestore rules/network are not ready yet.
      }),
    );
  }
}
