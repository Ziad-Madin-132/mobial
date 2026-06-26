import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_service.dart';

class FirestoreCollections {
  const FirestoreCollections._();

  static const settings = 'settings';
  static const users = 'users';
  static const employees = 'employees';
  static const customers = 'customers';
  static const cars = 'cars';
  static const services = 'services';
  static const invoices = 'invoices';
  static const inventory = 'inventory';
  static const oils = 'oils';
  static const suppliers = 'suppliers';
  static const referrals = 'referrals';
  static const rewards = 'rewards';
  static const notifications = 'notifications';
  static const expenses = 'expenses';
  static const reports = 'reports';
  static const activityLogs = 'activity_logs';
}

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> collection(String path) {
    return _db.collection(path);
  }

  DocumentReference<Map<String, dynamic>> doc(String path, String id) {
    return _db.collection(path).doc(id);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCollection(
    String path, {
    String orderBy = 'createdAt',
    bool descending = true,
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _db
        .collection(path)
        .orderBy(orderBy, descending: descending);

    if (limit != null) query = query.limit(limit);
    return query.snapshots();
  }

  Future<DocumentReference<Map<String, dynamic>>> add(
    String path,
    Map<String, dynamic> data,
  ) {
    return _db.collection(path).add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(String path, String id, Map<String, dynamic> data) {
    return _db.collection(path).doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String path, String id) {
    return _db.collection(path).doc(id).delete();
  }

  Future<void> logActivity({
    required String action,
    required String employeeName,
    String? targetId,
    Map<String, dynamic>? metadata,
  }) {
    return add(FirestoreCollections.activityLogs, {
      'action': action,
      'employeeName': employeeName,
      'targetId': targetId,
      'metadata': metadata ?? {},
    });
  }

  Future<bool> hasAdminAccount() async {
    final snapshot = await _db
        .collection(FirestoreCollections.users)
        .where('role', isEqualTo: 'Admin')
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _db.collection(FirestoreCollections.users).doc(uid).get();
    return doc.data();
  }

  Future<void> saveAdminProfile({
    required String uid,
    required String phone,
    required String name,
  }) {
    final normalizedPhone = AuthService.normalizePhone(phone);
    return _db.collection(FirestoreCollections.users).doc(uid).set({
      'name': name,
      'phone': normalizedPhone,
      'role': 'Admin',
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveCashierProfile({
    required String uid,
    required String phone,
    required String name,
    required String createdBy,
  }) async {
    final normalizedPhone = AuthService.normalizePhone(phone);
    final data = {
      'name': name,
      'phone': normalizedPhone,
      'role': 'Cashier',
      'active': true,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final batch = _db.batch();
    batch.set(_db.collection(FirestoreCollections.users).doc(uid), data);
    batch.set(_db.collection(FirestoreCollections.employees).doc(uid), data);
    batch.set(_db.collection(FirestoreCollections.activityLogs).doc(), {
      'action': 'create_cashier',
      'employeeName': createdBy,
      'targetId': uid,
      'metadata': {'phone': normalizedPhone, 'name': name},
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUsers() {
    return _db
        .collection(FirestoreCollections.users)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCustomers() {
    return _db
        .collection(FirestoreCollections.customers)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchReferrals() {
    return _db
        .collection(FirestoreCollections.referrals)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> registerCustomerVisit({
    required String name,
    required String phone,
    String? carNumber,
    String? referredByPhone,
    String employeeName = 'System',
  }) async {
    final normalizedPhone = AuthService.normalizePhone(phone);
    final inviterPhone = referredByPhone == null || referredByPhone.isEmpty
        ? null
        : AuthService.normalizePhone(referredByPhone);
    final customerRef = _db
        .collection(FirestoreCollections.customers)
        .doc(normalizedPhone);

    await _db.runTransaction((transaction) async {
      final customerDoc = await transaction.get(customerRef);
      final customerData = customerDoc.data() ?? {};
      final visits = (customerData['visits'] as num?)?.toInt() ?? 0;
      final hasUsedReferralDiscount =
          customerData['referralDiscountUsed'] == true;
      final canApplyReferralDiscount =
          inviterPhone != null && inviterPhone != normalizedPhone;

      DocumentSnapshot<Map<String, dynamic>>? referralDoc;
      DocumentSnapshot<Map<String, dynamic>>? inviterDoc;
      DocumentReference<Map<String, dynamic>>? referralRef;
      DocumentReference<Map<String, dynamic>>? inviterRef;

      if (canApplyReferralDiscount) {
        referralRef = _db
            .collection(FirestoreCollections.referrals)
            .doc('${inviterPhone}_$normalizedPhone');
        inviterRef = _db
            .collection(FirestoreCollections.customers)
            .doc(inviterPhone!);
        referralDoc = await transaction.get(referralRef);
        inviterDoc = await transaction.get(inviterRef);
      }

      transaction.set(customerRef, {
        'name': name.trim().isEmpty ? normalizedPhone : name.trim(),
        'phone': normalizedPhone,
        'carNumber': carNumber?.trim() ?? '',
        'visits': visits + 1,
        'referredByPhone': customerData['referredByPhone'] ?? inviterPhone,
        'availableDiscountPercent':
            canApplyReferralDiscount && !hasUsedReferralDiscount ? 20 : 0,
        'referralDiscountUsed':
            canApplyReferralDiscount ? true : hasUsedReferralDiscount,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!customerDoc.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (canApplyReferralDiscount && !hasUsedReferralDiscount) {
        if (referralRef != null &&
            inviterRef != null &&
            referralDoc != null &&
            (!referralDoc.exists ||
                referralDoc.data()?['status'] != 'completed')) {
          transaction.set(referralRef, {
            'inviterPhone': inviterPhone,
            'friendPhone': normalizedPhone,
            'friendName': name.trim(),
            'status': 'completed',
            'discountPercent': 20,
            'discountUsed': true,
            'updatedAt': FieldValue.serverTimestamp(),
            if (!referralDoc.exists) 'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

          final inviterData = inviterDoc?.data() ?? {};
          final successful =
              ((inviterData['successfulReferrals'] as num?)?.toInt() ?? 0) + 1;
          final freeWashes =
              ((inviterData['freeWashes'] as num?)?.toInt() ?? 0) +
              (successful == 5 ? 1 : 0);

          transaction.set(inviterRef, {
            'phone': inviterPhone,
            'successfulReferrals': successful,
            'freeWashes': freeWashes,
            'rewardReady': successful >= 5,
            'updatedAt': FieldValue.serverTimestamp(),
            if (inviterDoc?.exists != true)
              'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

          if (successful == 5) {
            transaction.set(
              _db.collection(FirestoreCollections.rewards).doc(),
              {
                'customerPhone': inviterPhone,
                'type': 'free_wash',
                'reason': 'five_referrals',
                'used': false,
                'createdAt': FieldValue.serverTimestamp(),
                'updatedAt': FieldValue.serverTimestamp(),
              },
            );
          }
        }
      }

      transaction.set(_db.collection(FirestoreCollections.activityLogs).doc(), {
        'action': 'customer_visit',
        'employeeName': employeeName,
        'targetId': normalizedPhone,
        'metadata': {
          'referredByPhone': inviterPhone,
          'discountPercent': canApplyReferralDiscount ? 20 : 0,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> addReferralInvites({
    required String inviterName,
    required String inviterPhone,
    required List<String> friendPhones,
    String employeeName = 'System',
  }) async {
    final normalizedInviterPhone = AuthService.normalizePhone(inviterPhone);
    final cleanFriends = friendPhones
        .map(AuthService.normalizePhone)
        .where((phone) => phone.isNotEmpty && phone != normalizedInviterPhone)
        .toSet()
        .take(5)
        .toList();

    final batch = _db.batch();
    final inviterRef = _db
        .collection(FirestoreCollections.customers)
        .doc(normalizedInviterPhone);
    batch.set(inviterRef, {
      'name': inviterName.trim().isEmpty
          ? normalizedInviterPhone
          : inviterName.trim(),
      'phone': normalizedInviterPhone,
      'invitedPhones': cleanFriends,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    for (final friendPhone in cleanFriends) {
      final ref = _db
          .collection(FirestoreCollections.referrals)
          .doc('${normalizedInviterPhone}_$friendPhone');
      batch.set(ref, {
        'inviterName': inviterName.trim(),
        'inviterPhone': normalizedInviterPhone,
        'friendPhone': friendPhone,
        'status': 'invited',
        'discountPercent': 20,
        'discountUsed': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    batch.set(_db.collection(FirestoreCollections.activityLogs).doc(), {
      'action': 'add_referral_invites',
      'employeeName': employeeName,
      'targetId': normalizedInviterPhone,
      'metadata': {'friends': cleanFriends},
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> seedInitialData() async {
    final settingsDoc = _db
        .collection(FirestoreCollections.settings)
        .doc('business');
    final settings = await settingsDoc.get();
    if (!settings.exists) {
      await settingsDoc.set({
        'name': 'واش برو',
        'phone': '0500000000',
        'city': 'الرياض',
        'rewardReferralTarget': 5,
        'defaultDiscountPercent': 20,
        'dailyReportAutoPdf': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await _seedServices();
    await _seedInventory();
  }

  Future<void> _seedServices() async {
    final snapshot = await _db
        .collection(FirestoreCollections.services)
        .limit(1)
        .get();
    if (snapshot.docs.isNotEmpty) return;

    final batch = _db.batch();
    final services = [
      {'name': 'غسيل عادي', 'price': 45, 'durationMinutes': 25},
      {'name': 'غسيل VIP', 'price': 180, 'durationMinutes': 75},
      {'name': 'تنظيف داخلي', 'price': 90, 'durationMinutes': 40},
      {'name': 'تغيير زيت وفلتر', 'price': 260, 'durationMinutes': 35},
    ];

    for (final service in services) {
      final ref = _db.collection(FirestoreCollections.services).doc();
      batch.set(ref, {
        ...service,
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> _seedInventory() async {
    final snapshot = await _db
        .collection(FirestoreCollections.inventory)
        .limit(1)
        .get();
    if (snapshot.docs.isNotEmpty) return;

    final batch = _db.batch();
    final items = [
      {'name': 'شامبو تلميع', 'quantity': 12, 'minimumQuantity': 15},
      {'name': 'فوط مايكروفايبر', 'quantity': 46, 'minimumQuantity': 20},
      {'name': 'ملمع إطارات', 'quantity': 7, 'minimumQuantity': 12},
    ];

    for (final item in items) {
      final ref = _db.collection(FirestoreCollections.inventory).doc();
      batch.set(ref, {
        ...item,
        'unit': 'قطعة',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
