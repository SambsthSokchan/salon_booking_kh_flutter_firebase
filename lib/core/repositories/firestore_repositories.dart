import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';

/// Firestore data repositories for all SalonBookingKH collections.
/// Denormalizes `ownerId` on bookings, chats, payouts, and disputes so
/// security rules and queries need zero extra `get()` lookups.
class FirestoreSalonRepository {
  FirestoreSalonRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _salons =>
      _db.collection('salons');

  Stream<List<Salon>> watchApprovedSalons({String? district}) {
    Query<Map<String, dynamic>> q =
        _salons.where('status', isEqualTo: 'approved');
    if (district != null && district != 'ទាំងអស់') {
      q = q.where('district', isEqualTo: district);
    }
    return q.snapshots().map(
          (snap) => snap.docs.map((d) => _salonFromDoc(d.id, d.data())).toList(),
        );
  }

  Stream<List<Salon>> watchPendingSalons() {
    return _salons.where('status', isEqualTo: 'pending').snapshots().map(
          (snap) => snap.docs.map((d) => _salonFromDoc(d.id, d.data())).toList(),
        );
  }

  Future<void> createOrUpdateSalon(Salon salon) async {
    await _salons.doc(salon.id).set({
      'ownerId': salon.ownerId,
      'name': salon.name,
      'nameKm': salon.nameKm,
      'district': salon.district,
      'addressKm': salon.addressKm,
      'phone': salon.phone,
      'descriptionKm': salon.descriptionKm,
      'averageRating': salon.rating,
      'reviewCount': salon.reviewCount,
      'distanceKm': salon.distanceKm,
      'priceTier': salon.priceTier,
      'coverImageUrl': salon.coverImageUrl,
      'categories': salon.categories,
      'galleryUrls': salon.galleryUrls,
      'status': salon.status.name,
      'statusReason': salon.statusReason,
      'isOpenNow': salon.isOpenNow,
      'khqrMerchantName': salon.khqrMerchantName,
      'khqrAccountId': salon.khqrAccountId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // --- Subcollections: services, staff, reviews ---
  Stream<List<SalonService>> watchServices(String salonId) {
    return _salons.doc(salonId).collection('services').snapshots().map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return SalonService(
              id: d.id,
              salonId: salonId,
              nameKm: (data['nameKm'] as String?) ?? '',
              nameEn: (data['nameEn'] as String?) ?? '',
              categoryKm: (data['categoryKm'] as String?) ?? '',
              priceUsd: (data['priceUsd'] as num?)?.toDouble() ?? 0,
              durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 30,
              descriptionKm: (data['descriptionKm'] as String?) ?? '',
              isActive: (data['isActive'] as bool?) ?? true,
            );
          }).toList(),
        );
  }

  Future<void> upsertService(SalonService service) async {
    await _salons
        .doc(service.salonId)
        .collection('services')
        .doc(service.id)
        .set({
      'nameKm': service.nameKm,
      'nameEn': service.nameEn,
      'categoryKm': service.categoryKm,
      'priceUsd': service.priceUsd,
      'durationMinutes': service.durationMinutes,
      'descriptionKm': service.descriptionKm,
      'isActive': service.isActive,
    }, SetOptions(merge: true));
  }

  Stream<List<StaffMember>> watchStaff(String salonId) {
    return _salons.doc(salonId).collection('staff').snapshots().map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return StaffMember(
              id: d.id,
              salonId: salonId,
              name: (data['name'] as String?) ?? '',
              roleKm: (data['roleKm'] as String?) ?? '',
              phone: (data['phone'] as String?) ?? '',
              rating: (data['rating'] as num?)?.toDouble() ?? 4.9,
              isAvailable: (data['isAvailable'] as bool?) ?? true,
              avatarUrl: data['avatarUrl'] as String?,
            );
          }).toList(),
        );
  }

  Future<void> addReview(Review review) async {
    await _salons.doc(review.salonId).collection('reviews').doc(review.id).set({
      'customerId': review.customerId,
      'customerName': review.customerName,
      'serviceNameKm': review.serviceNameKm,
      'rating': review.rating,
      'commentKm': review.commentKm,
      'dateLabel': review.dateLabel,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Salon _salonFromDoc(String id, Map<String, dynamic> data) {
    final statusStr = (data['status'] as String?) ?? 'approved';
    final status = SalonApprovalStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => SalonApprovalStatus.approved,
    );
    return Salon(
      id: id,
      ownerId: (data['ownerId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      nameKm: (data['nameKm'] as String?) ?? '',
      district: (data['district'] as String?) ?? '',
      addressKm: (data['addressKm'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      descriptionKm: (data['descriptionKm'] as String?) ?? '',
      rating: (data['averageRating'] as num?)?.toDouble() ?? 0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      priceTier: (data['priceTier'] as String?) ?? r'$$',
      coverImageUrl: (data['coverImageUrl'] as String?) ?? '',
      categories: List<String>.from((data['categories'] as List?) ?? const []),
      galleryUrls:
          List<String>.from((data['galleryUrls'] as List?) ?? const []),
      status: status,
      statusReason: data['statusReason'] as String?,
      isOpenNow: (data['isOpenNow'] as bool?) ?? true,
      khqrMerchantName:
          (data['khqrMerchantName'] as String?) ?? 'SALON BOOKING KH',
      khqrAccountId: (data['khqrAccountId'] as String?) ?? '',
    );
  }
}

class FirestoreBookingRepository {
  FirestoreBookingRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');

  Stream<List<Booking>> watchCustomerBookings(String customerId) {
    return _bookings
        .where('customerId', isEqualTo: customerId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => _fromDoc(d.id, d.data())).toList());
  }

  Stream<List<Booking>> watchOwnerBookings(String ownerId) {
    return _bookings
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => _fromDoc(d.id, d.data())).toList());
  }

  Future<void> createBooking(Booking booking) async {
    final start = booking.appointmentDate;
    final end = start.add(Duration(minutes: booking.durationMinutes));
    await _bookings.doc(booking.id).set({
      'code': booking.code,
      'salonId': booking.salonId,
      'salonNameKm': booking.salonNameKm,
      'serviceId': booking.serviceId,
      'serviceNameKm': booking.serviceNameKm,
      'ownerId': booking.ownerId,
      'customerId': booking.customerId,
      'customerName': booking.customerName,
      'customerPhone': booking.customerPhone,
      'staffId': booking.staffId,
      'staffName': booking.staffName,
      'startTime': Timestamp.fromDate(start),
      'endTime': Timestamp.fromDate(end),
      'timeSlot': booking.timeSlot,
      'durationMinutes': booking.durationMinutes,
      'totalUsd': booking.totalUsd,
      'status': _bookingStatusToString(booking.status),
      'paymentMethod': booking.paymentMethod.name,
      'paymentStatus': _paymentStatusToString(booking.paymentStatus),
      'isWalkIn': booking.isWalkIn,
      'walkInName': booking.walkInName,
      'walkInPhone': booking.walkInPhone,
      'notes': booking.notes,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    await _bookings.doc(bookingId).update({
      'status': _bookingStatusToString(status),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Booking _fromDoc(String id, Map<String, dynamic> data) {
    final startTs = data['startTime'] as Timestamp?;
    return Booking(
      id: id,
      code: (data['code'] as String?) ?? '',
      salonId: (data['salonId'] as String?) ?? '',
      salonNameKm: (data['salonNameKm'] as String?) ?? '',
      serviceId: (data['serviceId'] as String?) ?? '',
      serviceNameKm: (data['serviceNameKm'] as String?) ?? '',
      ownerId: (data['ownerId'] as String?) ?? '',
      customerId: data['customerId'] as String?,
      customerName: data['customerName'] as String?,
      customerPhone: data['customerPhone'] as String?,
      staffId: data['staffId'] as String?,
      staffName: data['staffName'] as String?,
      appointmentDate: startTs?.toDate() ?? DateTime.now(),
      timeSlot: (data['timeSlot'] as String?) ?? '',
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 45,
      totalUsd: (data['totalUsd'] as num?)?.toDouble() ?? 0,
      status: _parseBookingStatus(data['status'] as String?),
      paymentStatus: _parsePaymentStatus(data['paymentStatus'] as String?),
      paymentMethod: data['paymentMethod'] == 'cash'
          ? PaymentMethod.cash
          : PaymentMethod.khqr,
      isWalkIn: (data['isWalkIn'] as bool?) ?? false,
      walkInName: data['walkInName'] as String?,
      walkInPhone: data['walkInPhone'] as String?,
      notes: data['notes'] as String?,
    );
  }

  String _bookingStatusToString(BookingStatus s) {
    return switch (s) {
      BookingStatus.noShow => 'no_show',
      _ => s.name,
    };
  }

  BookingStatus _parseBookingStatus(String? s) {
    return switch (s) {
      'confirmed' => BookingStatus.confirmed,
      'completed' => BookingStatus.completed,
      'cancelled' => BookingStatus.cancelled,
      'no_show' => BookingStatus.noShow,
      _ => BookingStatus.pending,
    };
  }

  String _paymentStatusToString(PaymentStatus p) {
    return switch (p) {
      PaymentStatus.pendingVerification => 'pending_verification',
      _ => p.name,
    };
  }

  PaymentStatus _parsePaymentStatus(String? p) {
    return switch (p) {
      'pending_verification' => PaymentStatus.pendingVerification,
      'paid' => PaymentStatus.paid,
      'refunded' => PaymentStatus.refunded,
      _ => PaymentStatus.unpaid,
    };
  }
}

class FirestorePlatformRepository {
  FirestorePlatformRepository(this._db);

  final FirebaseFirestore _db;

  Future<void> sendChatMessage({
    required String threadId,
    required String ownerId,
    required String customerId,
    required ChatMessage message,
  }) async {
    final threadRef = _db.collection('chats').doc(threadId);
    await threadRef.set({
      'ownerId': ownerId,
      'customerId': customerId,
      'lastMessage': message.text,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await threadRef.collection('messages').doc(message.id).set({
      'senderId': message.senderId,
      'senderName': message.senderName,
      'isFromCustomer': message.isFromCustomer,
      'text': message.text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createPromotion(Promotion promo, String ownerId) async {
    await _db.collection('promotions').doc(promo.id).set({
      'salonId': promo.salonId,
      'ownerId': ownerId,
      'titleKm': promo.titleKm,
      'code': promo.code,
      'discountPercent': promo.discountPercent,
      'maxDiscountUsd': promo.maxDiscountUsd,
      'validUntilLabel': promo.validUntilLabel,
      'isActive': promo.isActive,
    });
  }

  Future<void> requestPayout(Payout payout, String ownerId) async {
    await _db.collection('payouts').doc(payout.id).set({
      'salonId': payout.salonId,
      'ownerId': ownerId,
      'amountUsd': payout.amountUsd,
      'referenceCode': payout.referenceCode,
      'destinationAccount': payout.destinationAccount,
      'status': payout.status.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createSupportTicket(SupportTicket ticket) async {
    await _db.collection('support_tickets').doc(ticket.id).set({
      'userId': ticket.userId,
      'subjectKm': ticket.subjectKm,
      'categoryKm': ticket.categoryKm,
      'messageKm': ticket.messageKm,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createSalonRequest({
    required String userId,
    required String nameAndLocation,
  }) async {
    await _db.collection('salon_requests').add({
      'userId': userId,
      'nameAndLocation': nameAndLocation,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePlatformSettings(int commissionPercent) async {
    await _db.collection('platform_settings').doc('global').set({
      'commissionPercent': commissionPercent,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

class CloudFunctionsRepository {
  CloudFunctionsRepository(this._functions);

  final FirebaseFunctions _functions;

  Future<void> verifyKhqrPayment({
    required String bookingId,
    required String khqrReference,
  }) async {
    await _functions.httpsCallable('verifyKhqrPayment').call({
      'bookingId': bookingId,
      'khqrReference': khqrReference,
    });
  }

  Future<void> setUserRole({
    required String targetUid,
    required UserRole role,
  }) async {
    await _functions.httpsCallable('setUserRole').call({
      'uid': targetUid,
      'role': role.name,
    });
  }
}

final firestoreSalonRepoProvider = Provider<FirestoreSalonRepository>(
  (_) => FirestoreSalonRepository(FirebaseFirestore.instance),
);

final firestoreBookingRepoProvider = Provider<FirestoreBookingRepository>(
  (_) => FirestoreBookingRepository(FirebaseFirestore.instance),
);

final firestorePlatformRepoProvider = Provider<FirestorePlatformRepository>(
  (_) => FirestorePlatformRepository(FirebaseFirestore.instance),
);

final cloudFunctionsRepoProvider = Provider<CloudFunctionsRepository>(
  (_) => CloudFunctionsRepository(FirebaseFunctions.instance),
);
