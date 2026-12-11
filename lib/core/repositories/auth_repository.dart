import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../models/app_user.dart';
import 'mock_salon_repository.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  Future<AppUser?> signInWithEmail(String email, String password);
  Future<AppUser> signUpWithEmail({
    required String name,
    required String phone,
    required String email,
    required String password,
  });
  Future<void> sendPhoneOtp({
    required String phone,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  });
  Future<AppUser?> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  });
  Future<UserRole> resolveUserRole(String uid);
  Future<void> signOut();
}

/// Normalizes Cambodian phone numbers to E.164 (`+855...`).
String normalizeCambodiaPhone(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.startsWith('+855')) return digits;
  if (digits.startsWith('855')) return '+$digits';
  if (digits.startsWith('0')) return '+855${digits.substring(1)}';
  return '+855$digits';
}

UserRole _parseRole(String? raw) {
  return switch (raw) {
    'owner' => UserRole.owner,
    'admin' => UserRole.admin,
    _ => UserRole.customer,
  };
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return _loadAppUser(user);
    });
  }

  @override
  Future<AppUser?> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;
    return _loadAppUser(user);
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    final normalizedPhone = normalizeCambodiaPhone(phone);
    await _firestore.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'phone': normalizedPhone,
      'email': email.trim(),
      'role': 'customer',
      'loyaltyPoints': 0,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return AppUser(
      id: user.uid,
      name: name.trim(),
      phone: normalizedPhone,
      email: email.trim(),
      role: UserRole.customer,
    );
  }

  @override
  Future<void> sendPhoneOtp({
    required String phone,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  }) async {
    final normalized = normalizeCambodiaPhone(phone);
    await _auth.verifyPhoneNumber(
      phoneNumber: normalized,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        onError(e.message ?? 'Phone verification failed');
      },
      codeSent: (verificationId, _) => onCodeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  @override
  Future<AppUser?> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    final cred = await _auth.signInWithCredential(credential);
    final user = cred.user;
    if (user == null) return null;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      await _firestore.collection('users').doc(user.uid).set({
        'name': 'អតិថិជនថ្មី',
        'phone': user.phoneNumber ?? '',
        'email': user.email ?? '',
        'role': 'customer',
        'loyaltyPoints': 0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return _loadAppUser(user);
  }

  @override
  Future<UserRole> resolveUserRole(String uid) async {
    final tokenResult = await _auth.currentUser?.getIdTokenResult(true);
    final claimRole = tokenResult?.claims?['role'] as String?;
    if (claimRole != null) {
      return _parseRole(claimRole);
    }
    final doc = await _firestore.collection('users').doc(uid).get();
    return _parseRole(doc.data()?['role'] as String?);
  }

  Future<AppUser> _loadAppUser(User user) async {
    final role = await resolveUserRole(user.uid);
    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data() ?? <String, dynamic>{};
    return AppUser(
      id: user.uid,
      name: (data['name'] as String?) ?? user.displayName ?? 'អ្នកប្រើប្រាស់',
      phone: (data['phone'] as String?) ?? user.phoneNumber ?? '',
      email: (data['email'] as String?) ?? user.email ?? '',
      role: role,
      avatarUrl: data['avatarUrl'] as String?,
      district: data['district'] as String?,
      loyaltyPoints: (data['loyaltyPoints'] as num?)?.toInt() ?? 0,
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._ref);

  final Ref _ref;

  @override
  Stream<AppUser?> authStateChanges() =>
      Stream.value(_ref.read(appDataProvider).currentUser);

  @override
  Future<AppUser?> signInWithEmail(String email, String password) async {
    _ref.read(appDataProvider.notifier).loginAsRole(UserRole.customer);
    return _ref.read(appDataProvider).currentUser;
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    _ref.read(appDataProvider.notifier).loginAsRole(UserRole.customer);
    return _ref.read(appDataProvider).currentUser!;
  }

  @override
  Future<void> sendPhoneOtp({
    required String phone,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  }) async {
    onCodeSent('mock_verification_id');
  }

  @override
  Future<AppUser?> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    _ref.read(appDataProvider.notifier).loginAsRole(UserRole.customer);
    return _ref.read(appDataProvider).currentUser;
  }

  @override
  Future<UserRole> resolveUserRole(String uid) async {
    return _ref.read(currentUserRoleProvider);
  }

  @override
  Future<void> signOut() async {
    _ref.read(appDataProvider.notifier).logout();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.useMockData) {
    return MockAuthRepository(ref);
  }
  return FirebaseAuthRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );
});
