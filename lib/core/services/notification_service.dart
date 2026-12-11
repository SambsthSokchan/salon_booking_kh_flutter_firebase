import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../models/app_user.dart';

/// Manages FCM permissions, token persistence on `users/{uid}`, and role topics.
class NotificationService {
  NotificationService(this._messaging, this._firestore);

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;

  Future<void> registerForUser({
    required String uid,
    required UserRole role,
  }) async {
    if (AppConfig.useMockData) return;

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await _messaging.getToken();
    if (token != null) {
      await _firestore.collection('users').doc(uid).set({
        'fcmToken': token,
        'fcmUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    // Subscribe to role-based Khmer notification topics
    if (role == UserRole.customer) {
      await _messaging.subscribeToTopic('customers_km');
      await _messaging.unsubscribeFromTopic('owners_km');
    } else if (role == UserRole.owner) {
      await _messaging.subscribeToTopic('owners_km');
      await _messaging.unsubscribeFromTopic('customers_km');
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (_) => NotificationService(
    FirebaseMessaging.instance,
    FirebaseFirestore.instance,
  ),
);
