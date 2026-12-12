import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/app_user.dart';

/// Repository handling Firebase Auth + Cloud Firestore persistence
/// for combined email-or-phone authentication.
class FirebaseAuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const String _phoneEmailDomain = 'phone.salonbookingkh.app';

  /// Returns true when [identifier] should be treated as an email address.
  static bool isEmailIdentifier(String identifier) =>
      identifier.trim().contains('@');

  /// Normalizes Cambodian phone numbers to E.164 format (`+85512345678`).
  static String normalizeCambodiaPhone(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.startsWith('+855')) {
      return cleaned;
    }
    if (cleaned.startsWith('855') && cleaned.length >= 10) {
      return '+$cleaned';
    }
    if (cleaned.startsWith('0')) {
      return '+855${cleaned.substring(1)}';
    }
    return '+855$cleaned';
  }

  /// Resolves an email or phone number into the email used by Firebase Auth.
  ///
  /// - Emails are trimmed and lowercased.
  /// - Phone numbers are normalized to `+855...` and mapped to
  ///   `<digits>@phone.salonbookingkh.app`.
  static String resolveAuthEmail(String identifier) {
    final trimmed = identifier.trim();
    if (isEmailIdentifier(trimmed)) {
      return trimmed.toLowerCase();
    }
    final normalizedPhone = normalizeCambodiaPhone(trimmed);
    final localPart = normalizedPhone.replaceFirst('+', '');
    return '$localPart@$_phoneEmailDomain';
  }

  static UserRole _parseRole(String? raw) {
    return switch (raw) {
      'owner' => UserRole.owner,
      'admin' => UserRole.admin,
      _ => UserRole.customer,
    };
  }

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<({AppUser? user, String? error})> registerAccount({
    required String name,
    required String identifier,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedIdentifier = identifier.trim();
    final isEmail = isEmailIdentifier(trimmedIdentifier);
    final authEmail = resolveAuthEmail(trimmedIdentifier);
    final storedEmail = isEmail ? trimmedIdentifier.toLowerCase() : '';
    final storedPhone =
        isEmail ? '' : normalizeCambodiaPhone(trimmedIdentifier);

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: authEmail,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        return (user: null, error: 'មិនអាចបង្កើតគណនីបានទេ សូមព្យាយាមម្តងទៀត');
      }

      await firebaseUser.updateDisplayName(trimmedName);

      await _firestore.collection('users').doc(firebaseUser.uid).set({
        'uid': firebaseUser.uid,
        'fullName': trimmedName,
        'email': storedEmail,
        'phone': storedPhone,
        'role': 'customer',
        'locale': 'km',
        'loyaltyPoints': 0,
        'favoriteSalonIds': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });

      final appUser = AppUser(
        id: firebaseUser.uid,
        name: trimmedName,
        phone: storedPhone,
        email: storedEmail,
        role: UserRole.customer,
      );
      return (user: appUser, error: null);
    } on FirebaseAuthException catch (e) {
      return (user: null, error: mapAuthError(e));
    } on FirebaseException catch (e) {
      return (
        user: null,
        error: e.message ?? 'មានបញ្ហាក្នុងការរក្សាទុកទិន្នន័យគណនី'
      );
    } catch (_) {
      return (user: null, error: 'មានបញ្ហាមិនរំពឹងទុក សូមព្យាយាមម្តងទៀត');
    }
  }

  Future<({AppUser? user, String? error})> loginWithIdentifier({
    required String identifier,
    required String password,
  }) async {
    final authEmail = resolveAuthEmail(identifier);
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: authEmail,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        return (user: null, error: 'ចូលគណនីមិនបានសម្រេច');
      }

      final appUser = await loadUserProfile(firebaseUser);
      if (!appUser.isActive) {
        await _auth.signOut();
        return (user: null, error: 'គណនីនេះត្រូវបានផ្អាកបណ្តោះអាសន្ន');
      }
      return (user: appUser, error: null);
    } on FirebaseAuthException catch (e) {
      return (user: null, error: mapAuthError(e));
    } on FirebaseException catch (e) {
      return (
        user: null,
        error: e.message ?? 'មានបញ្ហាក្នុងការទាញយកទិន្នន័យគណនី'
      );
    } catch (_) {
      return (user: null, error: 'មានបញ្ហាមិនរំពឹងទុក សូមព្យាយាមម្តងទៀត');
    }
  }

  Future<AppUser> loadUserProfile(User firebaseUser) async {
    final docRef = _firestore.collection('users').doc(firebaseUser.uid);
    final doc = await docRef.get();
    final data = doc.data();

    if (data == null) {
      final rawEmail = firebaseUser.email ?? '';
      final isPhoneAlias = rawEmail.endsWith('@$_phoneEmailDomain');
      final storedEmail = isPhoneAlias ? '' : rawEmail;
      final storedPhone = isPhoneAlias
          ? '+${rawEmail.split('@').first}'
          : (firebaseUser.phoneNumber ?? '');
      final fullName = (firebaseUser.displayName?.trim().isNotEmpty ?? false)
          ? firebaseUser.displayName!.trim()
          : 'អ្នកប្រើប្រាស់';

      await docRef.set({
        'uid': firebaseUser.uid,
        'fullName': fullName,
        'email': storedEmail,
        'phone': storedPhone,
        'role': 'customer',
        'locale': 'km',
        'loyaltyPoints': 0,
        'favoriteSalonIds': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });

      return AppUser(
        id: firebaseUser.uid,
        name: fullName,
        phone: storedPhone,
        email: storedEmail,
        role: UserRole.customer,
      );
    }

    final fullName = (data['fullName'] as String?) ??
        (data['name'] as String?) ??
        firebaseUser.displayName ??
        'អ្នកប្រើប្រាស់';
    final rawEmail = (data['email'] as String?) ?? '';
    final email = rawEmail.isNotEmpty
        ? rawEmail
        : (firebaseUser.email?.endsWith('@$_phoneEmailDomain') ?? false)
            ? ''
            : (firebaseUser.email ?? '');
    final phone = (data['phone'] as String?) ?? firebaseUser.phoneNumber ?? '';

    return AppUser(
      id: firebaseUser.uid,
      name: fullName,
      phone: phone,
      email: email,
      role: _parseRole(data['role'] as String?),
      avatarUrl: data['avatarUrl'] as String?,
      district: data['district'] as String?,
      loyaltyPoints: (data['loyaltyPoints'] as num?)?.toInt() ?? 0,
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    final trimmed = email.trim().toLowerCase();
    try {
      await _auth.sendPasswordResetEmail(email: trimmed);
      return null;
    } on FirebaseAuthException catch (e) {
      return mapAuthError(e);
    } catch (_) {
      return 'មិនអាចផ្ញើអ៊ីមែលកំណត់ពាក្យសម្ងាត់ឡើងវិញបានទេ';
    }
  }

  Future<String?> updateUserProfile({
    required String uid,
    required String name,
    required String email,
    required String phone,
    String? district,
  }) async {
    try {
      final current = _auth.currentUser;
      if (current != null && name.isNotEmpty) {
        await current.updateDisplayName(name);
      }
      await _firestore.collection('users').doc(uid).update({
        'fullName': name,
        'email': email,
        'phone': phone,
        if (district != null) 'district': district,
      });
      return null;
    } on FirebaseException catch (e) {
      return e.message ?? 'មិនអាចរក្សាទុកព័ត៌មានបានទេ';
    } catch (_) {
      return 'មិនអាចរក្សាទុកព័ត៌មានបានទេ';
    }
  }

  Future<String?> updatePassword(String newPassword) async {
    try {
      final current = _auth.currentUser;
      if (current == null) {
        return 'សូមចូលគណនីជាមុនសិន';
      }
      await current.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'សូមចាកចេញ ហើយចូលគណនីម្តងទៀត មុននឹងផ្លាស់ប្តូរពាក្យសម្ងាត់';
      }
      return mapAuthError(e);
    } catch (_) {
      return 'មិនអាចផ្លាស់ប្តូរពាក្យសម្ងាត់បានទេ';
    }
  }

  Future<void> signOut() => _auth.signOut();

  static String mapAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => 'អ៊ីមែល ឬលេខទូរស័ព្ទនេះមានគណនីរួចហើយ',
      'invalid-credential' => 'អ៊ីមែល/លេខទូរស័ព្ទ ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ',
      'wrong-password' => 'ពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ',
      'user-not-found' => 'រកមិនឃើញគណនីនេះទេ',
      'weak-password' => 'ពាក្យសម្ងាត់ខ្សោយពេក សូមប្រើយ៉ាងតិច ៨ តួអក្សរ',
      'network-request-failed' =>
        'មិនអាចភ្ជាប់អ៊ីនធឺណិតបានទេ សូមពិនិត្យបណ្តាញរបស់អ្នក',
      'invalid-email' => 'ទម្រង់អ៊ីមែល ឬលេខទូរស័ព្ទមិនត្រឹមត្រូវទេ',
      'user-disabled' => 'គណនីនេះត្រូវបានផ្អាកបណ្តោះអាសន្ន',
      'too-many-requests' =>
        'មានការព្យាយាមច្រើនដងពេក សូមរង់ចាំបន្តិចហើយព្យាយាមម្តងទៀត',
      _ => e.message ?? 'មានបញ្ហាក្នុងការផ្ទៀងផ្ទាត់គណនី (${e.code})',
    };
  }
}

final firebaseAuthRepositoryProvider = Provider<FirebaseAuthRepository>(
  (ref) => FirebaseAuthRepository(),
);
