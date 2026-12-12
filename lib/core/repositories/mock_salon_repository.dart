import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/firebase_auth_repository.dart';
import '../config/app_config.dart';
import '../models/models.dart';

/// Phnom Penh districts used across filters and salon listings.
const List<String> kPhnomPenhDistricts = [
  'ទាំងអស់',
  'ដូនពេញ',
  'ចំការមន',
  'ទួលគោក',
  'បឹងកេងកង ១',
  'សែនសុខ',
];

const List<String> kServiceCategories = [
  'ទាំងអស់',
  'កាត់សក់',
  'លាបពណ៌សក់',
  'ថែរក្សាមុខ',
  'ធ្វើក្រចក',
  'ស្ប៉ា និងម៉ាស្សា',
  'តុបតែងមុខ',
];

class BookingDraft {
  const BookingDraft({
    this.salonId,
    this.serviceId,
    this.staffId,
    this.date,
    this.timeSlot,
    this.voucherCode,
    this.discountUsd = 0,
    this.notes,
  });

  final String? salonId;
  final String? serviceId;
  final String? staffId;
  final DateTime? date;
  final String? timeSlot;
  final String? voucherCode;
  final double discountUsd;
  final String? notes;

  BookingDraft copyWith({
    String? salonId,
    String? serviceId,
    String? staffId,
    DateTime? date,
    String? timeSlot,
    String? voucherCode,
    double? discountUsd,
    String? notes,
  }) {
    return BookingDraft(
      salonId: salonId ?? this.salonId,
      serviceId: serviceId ?? this.serviceId,
      staffId: staffId ?? this.staffId,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      voucherCode: voucherCode ?? this.voucherCode,
      discountUsd: discountUsd ?? this.discountUsd,
      notes: notes ?? this.notes,
    );
  }
}

class SalonFilterState {
  const SalonFilterState({
    this.query = '',
    this.district = 'ទាំងអស់',
    this.category = 'ទាំងអស់',
    this.priceTier,
    this.minRating = 0,
    this.sortBy = 'popular',
  });

  final String query;
  final String district;
  final String category;
  final String? priceTier;
  final double minRating;
  final String sortBy; // popular | rating | distance | price_low

  SalonFilterState copyWith({
    String? query,
    String? district,
    String? category,
    String? priceTier,
    bool clearPriceTier = false,
    double? minRating,
    String? sortBy,
  }) {
    return SalonFilterState(
      query: query ?? this.query,
      district: district ?? this.district,
      category: category ?? this.category,
      priceTier: clearPriceTier ? null : (priceTier ?? this.priceTier),
      minRating: minRating ?? this.minRating,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class AppDataState {
  const AppDataState({
    required this.currentUser,
    required this.salons,
    required this.services,
    required this.staff,
    required this.bookings,
    required this.reviews,
    required this.promotions,
    required this.chatThreads,
    required this.chatMessages,
    required this.notifications,
    required this.payouts,
    required this.disputes,
    required this.tickets,
    required this.favoriteSalonIds,
    required this.salonRequests,
    this.users = const [],
    this.categories = const [],
    this.banners = const [],
    this.announcements = const [],
    this.platformCommissionPercent = 10,
    this.lastConfirmedBookingId,
  });

  final AppUser? currentUser;
  final List<Salon> salons;
  final List<SalonService> services;
  final List<StaffMember> staff;
  final List<Booking> bookings;
  final List<Review> reviews;
  final List<Promotion> promotions;
  final List<ChatThread> chatThreads;
  final List<ChatMessage> chatMessages;
  final List<AppNotification> notifications;
  final List<Payout> payouts;
  final List<Dispute> disputes;
  final List<SupportTicket> tickets;
  final Set<String> favoriteSalonIds;
  final List<String> salonRequests;
  final List<AppUser> users;
  final List<String> categories;
  final List<String> banners;
  final List<String> announcements;
  final int platformCommissionPercent;
  final String? lastConfirmedBookingId;

  AppDataState copyWith({
    AppUser? currentUser,
    bool clearUser = false,
    List<Salon>? salons,
    List<SalonService>? services,
    List<StaffMember>? staff,
    List<Booking>? bookings,
    List<Review>? reviews,
    List<Promotion>? promotions,
    List<ChatThread>? chatThreads,
    List<ChatMessage>? chatMessages,
    List<AppNotification>? notifications,
    List<Payout>? payouts,
    List<Dispute>? disputes,
    List<SupportTicket>? tickets,
    Set<String>? favoriteSalonIds,
    List<String>? salonRequests,
    List<AppUser>? users,
    List<String>? categories,
    List<String>? banners,
    List<String>? announcements,
    int? platformCommissionPercent,
    String? lastConfirmedBookingId,
  }) {
    return AppDataState(
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      salons: salons ?? this.salons,
      services: services ?? this.services,
      staff: staff ?? this.staff,
      bookings: bookings ?? this.bookings,
      reviews: reviews ?? this.reviews,
      promotions: promotions ?? this.promotions,
      chatThreads: chatThreads ?? this.chatThreads,
      chatMessages: chatMessages ?? this.chatMessages,
      notifications: notifications ?? this.notifications,
      payouts: payouts ?? this.payouts,
      disputes: disputes ?? this.disputes,
      tickets: tickets ?? this.tickets,
      favoriteSalonIds: favoriteSalonIds ?? this.favoriteSalonIds,
      salonRequests: salonRequests ?? this.salonRequests,
      users: users ?? this.users,
      categories: categories ?? this.categories,
      banners: banners ?? this.banners,
      announcements: announcements ?? this.announcements,
      platformCommissionPercent:
          platformCommissionPercent ?? this.platformCommissionPercent,
      lastConfirmedBookingId:
          lastConfirmedBookingId ?? this.lastConfirmedBookingId,
    );
  }
}

class AppDataNotifier extends StateNotifier<AppDataState> {
  AppDataNotifier([this._firebaseAuthRepo]) : super(_initialState()) {
    if (!AppConfig.useMockData) {
      _initFirebaseAuthListener();
    }
  }

  final FirebaseAuthRepository? _firebaseAuthRepo;
  StreamSubscription<User?>? _authSub;
  final Map<String, String> _userPasswords = {};

  static AppDataState _emptyLiveState() {
    return const AppDataState(
      currentUser: null,
      salons: [],
      services: [],
      staff: [],
      bookings: [],
      reviews: [],
      promotions: [],
      chatThreads: [],
      chatMessages: [],
      notifications: [],
      payouts: [],
      disputes: [],
      tickets: [],
      favoriteSalonIds: {},
      salonRequests: [],
      users: [],
      categories: [
        'កាត់សក់',
        'លាបពណ៌សក់',
        'ថែរក្សាមុខ',
        'ធ្វើក្រចក',
        'ស្ប៉ា និងម៉ាស្សា',
        'តុបតែងមុខ',
      ],
      banners: [
        'បញ្ចុះតម្លៃ 20% សម្រាប់ការកក់លើកដំបូង • WELCOME20',
      ],
      announcements: [],
      platformCommissionPercent: 10,
    );
  }

  static AppDataState _initialState() {
    return AppConfig.useMockData ? _seedData() : _emptyLiveState();
  }

  static SalonApprovalStatus _parseSalonStatus(String? raw) {
    return switch (raw) {
      'approved' => SalonApprovalStatus.approved,
      'rejected' => SalonApprovalStatus.rejected,
      'suspended' => SalonApprovalStatus.suspended,
      _ => SalonApprovalStatus.pending,
    };
  }

  static UserRole _parseUserRole(String? raw) {
    return switch (raw) {
      'owner' => UserRole.owner,
      'admin' => UserRole.admin,
      _ => UserRole.customer,
    };
  }

  Salon _salonFromDoc(String id, Map<String, dynamic> data) {
    return Salon(
      id: id,
      ownerId: (data['ownerId'] as String?) ?? '',
      name: (data['name'] as String?) ?? (data['nameKm'] as String?) ?? '',
      nameKm: (data['nameKm'] as String?) ?? (data['name'] as String?) ?? '',
      district: (data['district'] as String?) ?? 'ភ្នំពេញ',
      addressKm: (data['addressKm'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      descriptionKm: (data['descriptionKm'] as String?) ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      priceTier: (data['priceTier'] as String?) ?? r'$$',
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 1.5,
      isOpenNow: (data['isOpenNow'] as bool?) ?? true,
      coverImageUrl: (data['coverImageUrl'] as String?) ??
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800',
      categories: List<String>.from(
        (data['categories'] as List?) ?? const ['កាត់សក់'],
      ),
      galleryUrls: List<String>.from((data['galleryUrls'] as List?) ?? const []),
      khqrAccountId: (data['khqrAccountId'] as String?) ?? 'salon_kh@aba',
      status: _parseSalonStatus(data['status'] as String?),
      statusReason: data['statusReason'] as String?,
      workingDays: _parseWorkingDays(data['workingDays']),
    );
  }

  List<SalonWorkingDay> _parseWorkingDays(dynamic raw) {
    if (raw is! List || raw.isEmpty) return _defaultWorkingDays;
    return raw.whereType<Map>().map((m) {
      return SalonWorkingDay(
        dayKey: (m['dayKey'] as String?) ?? '',
        dayLabelKm: (m['dayLabelKm'] as String?) ?? '',
        isOpen: (m['isOpen'] as bool?) ?? true,
        openTime: (m['openTime'] as String?) ?? '09:00',
        closeTime: (m['closeTime'] as String?) ?? '20:00',
      );
    }).toList();
  }

  StaffMember _staffFromDoc(
    String id,
    String salonId,
    Map<String, dynamic> data,
  ) {
    return StaffMember(
      id: id,
      salonId: (data['salonId'] as String?) ?? salonId,
      name: (data['name'] as String?) ?? '',
      roleKm: (data['roleKm'] as String?) ?? 'ជាងជំនាញ',
      phone: (data['phone'] as String?) ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 4.9,
      isAvailable: (data['isAvailable'] as bool?) ?? true,
      avatarUrl: data['avatarUrl'] as String?,
    );
  }

  Review _reviewFromDoc(
    String id,
    String salonId,
    Map<String, dynamic> data,
  ) {
    return Review(
      id: id,
      salonId: (data['salonId'] as String?) ?? salonId,
      customerId: (data['customerId'] as String?) ?? '',
      customerName: (data['customerName'] as String?) ?? 'អតិថិជន',
      serviceNameKm: (data['serviceNameKm'] as String?) ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
      commentKm: (data['commentKm'] as String?) ?? '',
      dateLabel: (data['dateLabel'] as String?) ?? 'ថ្ងៃនេះ',
      ownerReplyKm: data['ownerReplyKm'] as String?,
    );
  }

  String _paymentStatusStr(PaymentStatus s) => switch (s) {
        PaymentStatus.unpaid => 'unpaid',
        PaymentStatus.pendingVerification => 'pending_verification',
        PaymentStatus.paid => 'paid',
        PaymentStatus.refunded => 'refunded',
      };

  PaymentStatus _parsePaymentStatus(String? raw) => switch (raw) {
        'pending_verification' => PaymentStatus.pendingVerification,
        'paid' => PaymentStatus.paid,
        'refunded' => PaymentStatus.refunded,
        _ => PaymentStatus.unpaid,
      };

  BookingStatus _parseBookingStatus(String? raw) => switch (raw) {
        'confirmed' => BookingStatus.confirmed,
        'completed' => BookingStatus.completed,
        'cancelled' => BookingStatus.cancelled,
        'noShow' => BookingStatus.noShow,
        _ => BookingStatus.pending,
      };

  Booking _bookingFromDoc(String id, Map<String, dynamic> data) {
    final ts = data['appointmentDate'];
    final date = ts is Timestamp
        ? ts.toDate()
        : (ts is String ? DateTime.tryParse(ts) : null) ?? DateTime.now();
    return Booking(
      id: id,
      code: (data['code'] as String?) ?? '#SBK',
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
      appointmentDate: date,
      timeSlot: (data['timeSlot'] as String?) ?? '10:00',
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 60,
      totalUsd: (data['totalUsd'] as num?)?.toDouble() ?? 0,
      status: _parseBookingStatus(data['status'] as String?),
      paymentStatus: _parsePaymentStatus(data['paymentStatus'] as String?),
      paymentMethod: (data['paymentMethod'] as String?) == 'cash'
          ? PaymentMethod.cash
          : PaymentMethod.khqr,
      isWalkIn: (data['isWalkIn'] as bool?) ?? false,
      walkInName: data['walkInName'] as String?,
      walkInPhone: data['walkInPhone'] as String?,
      notes: data['notes'] as String?,
      voucherCode: data['voucherCode'] as String?,
      discountUsd: (data['discountUsd'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> _bookingToMap(Booking b) {
    return {
      'code': b.code,
      'salonId': b.salonId,
      'salonNameKm': b.salonNameKm,
      'serviceId': b.serviceId,
      'serviceNameKm': b.serviceNameKm,
      'ownerId': b.ownerId,
      'customerId': b.customerId,
      'customerName': b.customerName,
      'customerPhone': b.customerPhone,
      'staffId': b.staffId,
      'staffName': b.staffName,
      'appointmentDate': Timestamp.fromDate(b.appointmentDate),
      'timeSlot': b.timeSlot,
      'durationMinutes': b.durationMinutes,
      'totalUsd': b.totalUsd,
      'status': b.status.name,
      'paymentStatus': _paymentStatusStr(b.paymentStatus),
      'paymentMethod': b.paymentMethod.name,
      'isWalkIn': b.isWalkIn,
      'walkInName': b.walkInName,
      'walkInPhone': b.walkInPhone,
      'notes': b.notes,
      'voucherCode': b.voucherCode,
      'discountUsd': b.discountUsd,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ChatThread _chatThreadFromDoc(String id, Map<String, dynamic> data) {
    return ChatThread(
      id: id,
      salonId: (data['salonId'] as String?) ?? '',
      salonNameKm: (data['salonNameKm'] as String?) ?? '',
      customerId: (data['customerId'] as String?) ?? '',
      customerName: (data['customerName'] as String?) ?? 'អតិថិជន',
      lastMessage: (data['lastMessage'] as String?) ?? '',
      lastMessageTime: (data['lastMessageTime'] as String?) ?? '',
      unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
      avatarUrl: data['avatarUrl'] as String?,
    );
  }

  ChatMessage _chatMessageFromDoc(
    String id,
    String threadId,
    Map<String, dynamic> data,
  ) {
    return ChatMessage(
      id: id,
      threadId: threadId,
      senderId: (data['senderId'] as String?) ?? '',
      senderName: (data['senderName'] as String?) ?? '',
      isFromCustomer: (data['isFromCustomer'] as bool?) ?? true,
      text: (data['text'] as String?) ?? '',
      timeLabel: (data['timeLabel'] as String?) ?? '',
    );
  }

  Promotion _promotionFromDoc(String id, Map<String, dynamic> data) {
    return Promotion(
      id: id,
      salonId: (data['salonId'] as String?) ?? '',
      titleKm: (data['titleKm'] as String?) ?? '',
      code: (data['code'] as String?) ?? '',
      discountPercent: (data['discountPercent'] as num?)?.toInt() ?? 0,
      maxDiscountUsd: (data['maxDiscountUsd'] as num?)?.toDouble() ?? 0,
      validUntilLabel: (data['validUntilLabel'] as String?) ?? '',
      isActive: (data['isActive'] as bool?) ?? true,
      usageCount: (data['usageCount'] as num?)?.toInt() ?? 0,
    );
  }

  Payout _payoutFromDoc(String id, Map<String, dynamic> data) {
    final status = switch (data['status'] as String?) {
      'completed' => PayoutStatus.completed,
      'pending' => PayoutStatus.pending,
      _ => PayoutStatus.processing,
    };
    return Payout(
      id: id,
      salonId: (data['salonId'] as String?) ?? '',
      amountUsd: (data['amountUsd'] as num?)?.toDouble() ?? 0,
      referenceCode: (data['referenceCode'] as String?) ?? '',
      destinationAccount: (data['destinationAccount'] as String?) ?? '',
      dateLabel: (data['dateLabel'] as String?) ?? 'ថ្ងៃនេះ',
      status: status,
    );
  }

  Dispute _disputeFromDoc(String id, Map<String, dynamic> data) {
    final status = switch (data['status'] as String?) {
      'underReview' => DisputeStatus.underReview,
      'resolved' => DisputeStatus.resolved,
      _ => DisputeStatus.open,
    };
    return Dispute(
      id: id,
      bookingCode: (data['bookingCode'] as String?) ?? '',
      salonNameKm: (data['salonNameKm'] as String?) ?? '',
      customerName: (data['customerName'] as String?) ?? '',
      reasonKm: (data['reasonKm'] as String?) ?? '',
      amountUsd: (data['amountUsd'] as num?)?.toDouble() ?? 0,
      dateLabel: (data['dateLabel'] as String?) ?? '',
      status: status,
    );
  }

  SupportTicket _ticketFromDoc(String id, Map<String, dynamic> data) {
    return SupportTicket(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      subjectKm: (data['subjectKm'] as String?) ?? '',
      categoryKm: (data['categoryKm'] as String?) ?? '',
      messageKm: (data['messageKm'] as String?) ?? '',
      dateLabel: (data['dateLabel'] as String?) ?? 'ថ្ងៃនេះ',
      statusLabelKm: (data['statusLabelKm'] as String?) ?? 'បានទទួល',
    );
  }

  AppUser _userFromDoc(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: (data['fullName'] as String?) ??
          (data['name'] as String?) ??
          'អ្នកប្រើប្រាស់',
      phone: (data['phone'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      role: _parseUserRole(data['role'] as String?),
      avatarUrl: data['avatarUrl'] as String?,
      district: data['district'] as String?,
      loyaltyPoints: (data['loyaltyPoints'] as num?)?.toInt() ?? 0,
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  SalonService _serviceFromDoc(
    String id,
    String salonId,
    Map<String, dynamic> data,
  ) {
    return SalonService(
      id: id,
      salonId: (data['salonId'] as String?) ?? salonId,
      nameKm: (data['nameKm'] as String?) ?? '',
      nameEn: (data['nameEn'] as String?) ?? 'Salon Service',
      categoryKm: (data['categoryKm'] as String?) ?? 'កាត់សក់',
      priceUsd: (data['priceUsd'] as num?)?.toDouble() ?? 0,
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 60,
      descriptionKm: (data['descriptionKm'] as String?) ?? '',
      imageUrl: (data['imageUrl'] as String?) ?? '',
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> _serviceToMap(SalonService service) {
    return {
      'salonId': service.salonId,
      'nameKm': service.nameKm,
      'nameEn': service.nameEn,
      'categoryKm': service.categoryKm,
      'priceUsd': service.priceUsd,
      'durationMinutes': service.durationMinutes,
      'descriptionKm': service.descriptionKm,
      'imageUrl': service.imageUrl,
      'isActive': service.isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Future<String?> refreshFromFirestore() async {
    final user = state.currentUser;
    if (AppConfig.useMockData || user == null) return null;
    try {
      await _syncFromFirestore(user);
      return null;
    } on FirebaseException catch (e) {
      return e.message ?? 'មិនអាចទាញយកទិន្នន័យពី Firestore បានទេ';
    } catch (_) {
      return 'មិនអាចទាញយកទិន្នន័យពី Firestore បានទេ';
    }
  }

  Future<void> _syncFromFirestore(AppUser profile) async {
    final db = FirebaseFirestore.instance;
    final salonsById = <String, Salon>{};

    if (profile.role == UserRole.admin) {
      final snap = await db.collection('salons').get();
      for (final doc in snap.docs) {
        salonsById[doc.id] = _salonFromDoc(doc.id, doc.data());
      }
    } else {
      final approvedSnap = await db
          .collection('salons')
          .where('status', isEqualTo: 'approved')
          .get();
      for (final doc in approvedSnap.docs) {
        salonsById[doc.id] = _salonFromDoc(doc.id, doc.data());
      }
      final ownSnap = await db
          .collection('salons')
          .where('ownerId', isEqualTo: profile.id)
          .get();
      for (final doc in ownSnap.docs) {
        salonsById[doc.id] = _salonFromDoc(doc.id, doc.data());
      }
    }

    var users = <AppUser>[profile];
    if (profile.role == UserRole.admin) {
      final usersSnap = await db.collection('users').get();
      users = usersSnap.docs
          .map((doc) => _userFromDoc(doc.id, doc.data()))
          .toList();
    }

    final serviceSnaps = await Future.wait(
      salonsById.keys.map(
        (salonId) => db
            .collection('salons')
            .doc(salonId)
            .collection('services')
            .get(),
      ),
    );
    final staffSnaps = await Future.wait(
      salonsById.keys.map(
        (salonId) => db
            .collection('salons')
            .doc(salonId)
            .collection('staff')
            .get(),
      ),
    );
    final reviewSnaps = await Future.wait(
      salonsById.keys.map(
        (salonId) => db
            .collection('salons')
            .doc(salonId)
            .collection('reviews')
            .get(),
      ),
    );
    final services = <SalonService>[];
    final staff = <StaffMember>[];
    final reviews = <Review>[];
    for (var i = 0; i < salonsById.keys.length; i++) {
      final salonId = salonsById.keys.elementAt(i);
      for (final doc in serviceSnaps[i].docs) {
        services.add(_serviceFromDoc(doc.id, salonId, doc.data()));
      }
      for (final doc in staffSnaps[i].docs) {
        staff.add(_staffFromDoc(doc.id, salonId, doc.data()));
      }
      for (final doc in reviewSnaps[i].docs) {
        reviews.add(_reviewFromDoc(doc.id, salonId, doc.data()));
      }
    }

    final bookingsById = <String, Booking>{};
    if (profile.role == UserRole.admin) {
      final bSnap = await db.collection('bookings').get();
      for (final doc in bSnap.docs) {
        bookingsById[doc.id] = _bookingFromDoc(doc.id, doc.data());
      }
    } else {
      final custBookings = await db
          .collection('bookings')
          .where('customerId', isEqualTo: profile.id)
          .get();
      for (final doc in custBookings.docs) {
        bookingsById[doc.id] = _bookingFromDoc(doc.id, doc.data());
      }
      final ownBookings = await db
          .collection('bookings')
          .where('ownerId', isEqualTo: profile.id)
          .get();
      for (final doc in ownBookings.docs) {
        bookingsById[doc.id] = _bookingFromDoc(doc.id, doc.data());
      }
    }

    final threadsById = <String, ChatThread>{};
    if (profile.role == UserRole.admin) {
      final cSnap = await db.collection('chats').get();
      for (final doc in cSnap.docs) {
        threadsById[doc.id] = _chatThreadFromDoc(doc.id, doc.data());
      }
    } else {
      final custChats = await db
          .collection('chats')
          .where('customerId', isEqualTo: profile.id)
          .get();
      for (final doc in custChats.docs) {
        threadsById[doc.id] = _chatThreadFromDoc(doc.id, doc.data());
      }
      final ownChats = await db
          .collection('chats')
          .where('ownerId', isEqualTo: profile.id)
          .get();
      for (final doc in ownChats.docs) {
        threadsById[doc.id] = _chatThreadFromDoc(doc.id, doc.data());
      }
    }
    final msgSnaps = await Future.wait(
      threadsById.keys.map(
        (tid) => db.collection('chats').doc(tid).collection('messages').get(),
      ),
    );
    final chatMessages = <ChatMessage>[];
    for (var i = 0; i < threadsById.keys.length; i++) {
      final tid = threadsById.keys.elementAt(i);
      for (final doc in msgSnaps[i].docs) {
        chatMessages.add(_chatMessageFromDoc(doc.id, tid, doc.data()));
      }
    }

    final notifSnap = await db
        .collection('users')
        .doc(profile.id)
        .collection('notifications')
        .get();
    final notifications = notifSnap.docs.map((doc) {
      final d = doc.data();
      return AppNotification(
        id: doc.id,
        titleKm: (d['titleKm'] as String?) ?? '',
        bodyKm: (d['bodyKm'] as String?) ?? '',
        timeLabel: (d['timeLabel'] as String?) ?? 'ថ្មីៗ',
        isRead: (d['isRead'] as bool?) ?? false,
        type: (d['type'] as String?) ?? 'booking',
      );
    }).toList();

    final ownSalonIds = salonsById.values
        .where((s) => s.ownerId == profile.id)
        .map((s) => s.id)
        .toSet();
    for (final b in bookingsById.values) {
      if (ownSalonIds.contains(b.salonId) &&
          b.status == BookingStatus.pending) {
        notifications.add(
          AppNotification(
            id: 'noti_bk_${b.id}',
            titleKm: 'សំណើការកក់ថ្មី',
            bodyKm:
                '${b.displayCustomerName} បានស្នើសុំសេវាកម្ម ${b.serviceNameKm} ម៉ោង ${b.timeSlot}។',
            timeLabel: 'ថ្មីៗ',
            type: 'booking',
          ),
        );
      }
    }
    for (final r in reviews) {
      if (ownSalonIds.contains(r.salonId) &&
          (r.ownerReplyKm == null || r.ownerReplyKm!.isEmpty)) {
        notifications.add(
          AppNotification(
            id: 'noti_rev_${r.id}',
            titleKm: 'ការវាយតម្លៃផ្កាយ ${r.rating.toStringAsFixed(0)} ថ្មី',
            bodyKm: '${r.customerName}: ${r.commentKm}',
            timeLabel: r.dateLabel,
            type: 'review',
          ),
        );
      }
    }

    final updatedSalons = salonsById.values.map((s) {
      final salonRevs = reviews.where((r) => r.salonId == s.id).toList();
      if (salonRevs.isEmpty) return s;
      final avg =
          salonRevs.fold<double>(0, (sum, r) => sum + r.rating) /
          salonRevs.length;
      return s.copyWith(rating: avg, reviewCount: salonRevs.length);
    }).toList();

    final promosSnap = await db.collection('promotions').get();
    final promotions = promosSnap.docs
        .map((d) => _promotionFromDoc(d.id, d.data()))
        .toList();

    final payoutsSnap = profile.role == UserRole.admin
        ? await db.collection('payouts').get()
        : await db
            .collection('payouts')
            .where('ownerId', isEqualTo: profile.id)
            .get();
    final payouts =
        payoutsSnap.docs.map((d) => _payoutFromDoc(d.id, d.data())).toList();

    final disputesById = <String, Dispute>{};
    if (profile.role == UserRole.admin) {
      final dSnap = await db.collection('disputes').get();
      for (final d in dSnap.docs) {
        disputesById[d.id] = _disputeFromDoc(d.id, d.data());
      }
    } else {
      final custDisputes = await db
          .collection('disputes')
          .where('customerId', isEqualTo: profile.id)
          .get();
      for (final d in custDisputes.docs) {
        disputesById[d.id] = _disputeFromDoc(d.id, d.data());
      }
      final ownDisputes = await db
          .collection('disputes')
          .where('ownerId', isEqualTo: profile.id)
          .get();
      for (final d in ownDisputes.docs) {
        disputesById[d.id] = _disputeFromDoc(d.id, d.data());
      }
    }

    final ticketsSnap = profile.role == UserRole.admin
        ? await db.collection('support_tickets').get()
        : await db
            .collection('support_tickets')
            .where('userId', isEqualTo: profile.id)
            .get();
    final tickets =
        ticketsSnap.docs.map((d) => _ticketFromDoc(d.id, d.data())).toList();

    var salonRequests = <String>[];
    if (profile.role == UserRole.admin) {
      final reqSnap = await db.collection('salon_requests').get();
      salonRequests = reqSnap.docs
          .map((d) => (d.data()['nameAndLocation'] as String?) ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final bannersSnap = await db.collection('banners').get();
    final banners = bannersSnap.docs
        .map((d) => (d.data()['title'] as String?) ?? '')
        .where((e) => e.isNotEmpty)
        .toList();

    final annSnap = await db.collection('announcements').get();
    final announcements = annSnap.docs
        .map((d) => (d.data()['message'] as String?) ?? '')
        .where((e) => e.isNotEmpty)
        .toList();

    final settingsDoc =
        await db.collection('platform_settings').doc('global').get();
    final settingsData = settingsDoc.data();
    final commissionPercent =
        (settingsData?['commissionPercent'] as num?)?.toInt() ??
            state.platformCommissionPercent;
    final rawCats = settingsData?['categories'];
    final categories = rawCats is List && rawCats.isNotEmpty
        ? List<String>.from(rawCats)
        : state.categories;

    if (!mounted) return;
    state = state.copyWith(
      salons: updatedSalons,
      services: services,
      staff: staff,
      reviews: reviews,
      bookings: bookingsById.values.toList(),
      chatThreads: threadsById.values.toList(),
      chatMessages: chatMessages,
      notifications: notifications,
      promotions: promotions,
      payouts: payouts,
      disputes: disputesById.values.toList(),
      tickets: tickets,
      salonRequests: salonRequests,
      banners: banners,
      announcements: announcements,
      platformCommissionPercent: commissionPercent,
      categories: categories,
      users: users,
    );
  }

  void _initFirebaseAuthListener() {
    final repo = _firebaseAuthRepo;
    if (repo == null) return;
    _authSub = repo.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser == null) {
        if (!mounted) return;
        state = _emptyLiveState();
        return;
      }
      try {
        final profile = await repo.loadUserProfile(firebaseUser);
        if (!mounted) return;
        if (!profile.isActive) {
          await repo.signOut();
          state = _emptyLiveState();
          return;
        }
        state = state.copyWith(currentUser: profile);
        await _syncFromFirestore(profile);
      } catch (_) {
        // Keep current state if transient Firestore read fails.
      }
    });
  }

  void setCurrentUser(AppUser user) {
    state = state.copyWith(currentUser: user);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  static bool _isEmail(String value) => value.contains('@');

  static String _normalizePhone(String value) =>
      value.replaceAll(RegExp(r'[\s\-()]'), '');

  // --- Auth & Role ---
  void loginAsRole(UserRole role) {
    final user = switch (role) {
      UserRole.customer => _customerUser,
      UserRole.owner => _ownerUser,
      UserRole.admin => _adminUser,
    };
    state = state.copyWith(currentUser: user);
  }

  String? registerAccount({
    required String name,
    required String identifier,
    required String password,
  }) {
    final trimmed = identifier.trim();
    final isEmail = _isEmail(trimmed);
    final normalizedEmail = isEmail ? trimmed.toLowerCase() : '';
    final normalizedPhone = isEmail ? '' : _normalizePhone(trimmed);

    final exists = state.users.any((u) {
      if (isEmail) {
        return u.email.trim().toLowerCase() == normalizedEmail;
      }
      return _normalizePhone(u.phone) == normalizedPhone;
    });
    if (exists) {
      return isEmail
          ? 'អ៊ីមែលនេះមានគណនីរួចហើយ'
          : 'លេខទូរស័ព្ទនេះមានគណនីរួចហើយ';
    }

    final newUser = AppUser(
      id: 'cust_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      phone: isEmail ? '' : trimmed,
      email: isEmail ? trimmed : '',
      role: UserRole.customer,
      district: 'បឹងកេងកង ១',
    );
    _userPasswords[newUser.id] = password;
    state = state.copyWith(
      currentUser: newUser,
      users: [...state.users, newUser],
    );
    return null;
  }

  ({AppUser? user, String? error}) loginWithIdentifier({
    required String identifier,
    required String password,
  }) {
    final trimmed = identifier.trim();
    final isEmail = _isEmail(trimmed);
    final normalizedEmail = trimmed.toLowerCase();
    final normalizedPhone = _normalizePhone(trimmed);

    AppUser? matched;
    for (final u in state.users) {
      if (isEmail && u.email.trim().toLowerCase() == normalizedEmail) {
        matched = u;
        break;
      }
      if (!isEmail &&
          u.phone.isNotEmpty &&
          _normalizePhone(u.phone) == normalizedPhone) {
        matched = u;
        break;
      }
    }

    if (matched == null) {
      return (user: null, error: 'អ៊ីមែល ឬលេខទូរស័ព្ទមិនត្រឹមត្រូវទេ');
    }

    final savedPassword = _userPasswords[matched.id];
    if (savedPassword != null && savedPassword != password) {
      return (user: null, error: 'ពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ');
    }

    if (!matched.isActive) {
      return (user: null, error: 'គណនីនេះត្រូវបានផ្អាកបណ្តោះអាសន្ន');
    }

    state = state.copyWith(currentUser: matched);
    return (user: matched, error: null);
  }

  void logout() {
    state = state.copyWith(clearUser: true);
    if (!AppConfig.useMockData) {
      _firebaseAuthRepo?.signOut();
    }
  }

  void updatePassword(String newPassword) {
    final user = state.currentUser;
    if (user == null) return;
    _userPasswords[user.id] = newPassword;
  }

  void updateProfile({
    required String name,
    String? email,
    required String phone,
    String? district,
  }) {
    final user = state.currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      name: name,
      email: email ?? user.email,
      phone: phone,
      district: district,
    );
    state = state.copyWith(
      currentUser: updated,
      users: state.users.map((u) => u.id == updated.id ? updated : u).toList(),
    );
  }

  // --- Favorites ---
  void toggleFavorite(String salonId) {
    final next = Set<String>.from(state.favoriteSalonIds);
    if (!next.add(salonId)) {
      next.remove(salonId);
    }
    state = state.copyWith(favoriteSalonIds: next);
  }

  // --- Bookings (Customer & Owner) ---
  Booking createCustomerBooking({
    required Salon salon,
    required SalonService service,
    StaffMember? staff,
    required DateTime date,
    required String timeSlot,
    String? voucherCode,
    double discountUsd = 0,
    String? notes,
    PaymentMethod paymentMethod = PaymentMethod.khqr,
    PaymentStatus paymentStatus = PaymentStatus.pendingVerification,
  }) {
    final user = state.currentUser ?? _customerUser;
    final id = 'bk_${DateTime.now().millisecondsSinceEpoch}';
    final code = '#SBK-${1000 + state.bookings.length + 1}';
    final total = (service.priceUsd - discountUsd).clamp(0.0, 9999.0);
    final booking = Booking(
      id: id,
      code: code,
      salonId: salon.id,
      salonNameKm: salon.nameKm,
      serviceId: service.id,
      serviceNameKm: service.nameKm,
      customerId: user.id,
      customerName: user.name,
      customerPhone: user.phone,
      ownerId: salon.ownerId,
      staffId: staff?.id,
      staffName: staff?.name,
      appointmentDate: date,
      timeSlot: timeSlot,
      durationMinutes: service.durationMinutes,
      totalUsd: total,
      status: BookingStatus.pending,
      paymentStatus: paymentStatus,
      paymentMethod: paymentMethod,
      notes: notes,
      voucherCode: voucherCode,
      discountUsd: discountUsd,
    );
    state = state.copyWith(
      bookings: [booking, ...state.bookings],
      lastConfirmedBookingId: booking.id,
    );
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('bookings')
            .doc(booking.id)
            .set(_bookingToMap(booking)),
      );
    }
    return booking;
  }

  Booking createWalkInBooking({
    required String salonId,
    required String walkInName,
    required String walkInPhone,
    required SalonService service,
    StaffMember? staff,
    required String timeSlot,
    required PaymentMethod paymentMethod,
  }) {
    final salon = state.salons.firstWhere((s) => s.id == salonId);
    final id = 'bk_walkin_${DateTime.now().millisecondsSinceEpoch}';
    final code = '#SBK-${1000 + state.bookings.length + 1}';
    final booking = Booking(
      id: id,
      code: code,
      salonId: salon.id,
      salonNameKm: salon.nameKm,
      serviceId: service.id,
      serviceNameKm: service.nameKm,
      customerId: null,
      ownerId: salon.ownerId,
      staffId: staff?.id,
      staffName: staff?.name,
      appointmentDate: DateTime.now(),
      timeSlot: timeSlot,
      durationMinutes: service.durationMinutes,
      totalUsd: service.priceUsd,
      status: BookingStatus.confirmed,
      paymentStatus: paymentMethod == PaymentMethod.khqr
          ? PaymentStatus.paid
          : PaymentStatus.unpaid,
      paymentMethod: paymentMethod,
      isWalkIn: true,
      walkInName: walkInName,
      walkInPhone: walkInPhone,
    );
    state = state.copyWith(bookings: [booking, ...state.bookings]);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('bookings')
            .doc(booking.id)
            .set(_bookingToMap(booking)),
      );
    }
    return booking;
  }

  void updateBookingStatus(String bookingId, BookingStatus status) {
    final updated = state.bookings.map((b) {
      if (b.id != bookingId) return b;
      return b.copyWith(
        status: status,
        paymentStatus: status == BookingStatus.completed
            ? PaymentStatus.paid
            : b.paymentStatus,
      );
    }).toList();
    state = state.copyWith(bookings: updated);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('bookings')
            .doc(bookingId)
            .update({'status': status.name}),
      );
    }
  }

  void rescheduleBooking({
    required String bookingId,
    required DateTime newDate,
    required String newTimeSlot,
  }) {
    final updated = state.bookings.map((b) {
      if (b.id != bookingId) return b;
      return b.copyWith(
        appointmentDate: newDate,
        timeSlot: newTimeSlot,
        status: BookingStatus.confirmed,
      );
    }).toList();
    state = state.copyWith(bookings: updated);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('bookings')
            .doc(bookingId)
            .update({
          'appointmentDate': Timestamp.fromDate(newDate),
          'timeSlot': newTimeSlot,
          'status': BookingStatus.confirmed.name,
        }),
      );
    }
  }

  // --- Reviews ---
  Future<void> addReview({
    required String salonId,
    required String serviceNameKm,
    required double rating,
    required String commentKm,
  }) async {
    final user = state.currentUser ?? _customerUser;
    final review = Review(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      salonId: salonId,
      customerId: user.id,
      customerName: user.name,
      serviceNameKm: serviceNameKm,
      rating: rating,
      commentKm: commentKm,
      dateLabel: 'ថ្ងៃនេះ',
    );
    final nextReviews = [review, ...state.reviews];
    final salonRevs = nextReviews.where((r) => r.salonId == salonId).toList();
    final avg =
        salonRevs.fold<double>(0, (sum, r) => sum + r.rating) /
        salonRevs.length;
    state = state.copyWith(
      reviews: nextReviews,
      salons: state.salons
          .map(
            (s) => s.id == salonId
                ? s.copyWith(rating: avg, reviewCount: salonRevs.length)
                : s,
          )
          .toList(),
    );
    if (!AppConfig.useMockData && salonId.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(salonId)
          .collection('reviews')
          .doc(review.id)
          .set({
        'salonId': salonId,
        'customerId': user.id,
        'customerName': user.name,
        'serviceNameKm': serviceNameKm,
        'rating': rating,
        'commentKm': commentKm,
        'dateLabel': review.dateLabel,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> replyToReview(String reviewId, String replyKm) async {
    final target = state.reviews.where((r) => r.id == reviewId).firstOrNull;
    final updated = state.reviews
        .map((r) => r.id == reviewId ? r.copyWith(ownerReplyKm: replyKm) : r)
        .toList();
    state = state.copyWith(reviews: updated);
    if (!AppConfig.useMockData &&
        target != null &&
        target.salonId.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(target.salonId)
          .collection('reviews')
          .doc(reviewId)
          .update({'ownerReplyKm': replyKm});
    }
  }

  // --- Chat ---
  String ensureChatThread(String salonId) {
    final user = state.currentUser ?? _customerUser;
    final existing = state.chatThreads
        .where((t) => t.salonId == salonId && t.customerId == user.id)
        .firstOrNull;
    if (existing != null) return existing.id;

    final salon = state.salons.where((s) => s.id == salonId).firstOrNull;
    final thread = ChatThread(
      id: 'thr_${salonId}_${user.id}',
      salonId: salonId,
      salonNameKm: salon?.nameKm ?? 'ហាងសាឡន',
      customerId: user.id,
      customerName: user.name,
      lastMessage: '',
      lastMessageTime: '',
    );
    state = state.copyWith(chatThreads: [thread, ...state.chatThreads]);
    return thread.id;
  }

  void sendMessage({
    required String threadId,
    required String text,
    required bool isFromCustomer,
  }) {
    final user = state.currentUser ?? _customerUser;
    final msg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      threadId: threadId,
      senderId: user.id,
      senderName: user.name,
      isFromCustomer: isFromCustomer,
      text: text,
      timeLabel: 'ឥឡូវនេះ',
    );
    final threads = state.chatThreads.map((t) {
      if (t.id != threadId) return t;
      return t.copyWith(lastMessage: text, lastMessageTime: 'ឥឡូវនេះ', unreadCount: 0);
    }).toList();
    state = state.copyWith(
      chatMessages: [...state.chatMessages, msg],
      chatThreads: threads,
    );
    if (!AppConfig.useMockData) {
      final thread = threads.where((t) => t.id == threadId).firstOrNull;
      final salon = thread == null
          ? null
          : state.salons.where((s) => s.id == thread.salonId).firstOrNull;
      final db = FirebaseFirestore.instance;
      if (thread != null) {
        unawaited(
          db.collection('chats').doc(threadId).set({
            'salonId': thread.salonId,
            'salonNameKm': thread.salonNameKm,
            'ownerId': salon?.ownerId ?? '',
            'customerId': thread.customerId,
            'customerName': thread.customerName,
            'lastMessage': text,
            'lastMessageTime': 'ឥឡូវនេះ',
            'unreadCount': isFromCustomer ? thread.unreadCount + 1 : 0,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true)),
        );
      }
      unawaited(
        db
            .collection('chats')
            .doc(threadId)
            .collection('messages')
            .doc(msg.id)
            .set({
          'threadId': threadId,
          'senderId': msg.senderId,
          'senderName': msg.senderName,
          'isFromCustomer': msg.isFromCustomer,
          'text': msg.text,
          'timeLabel': msg.timeLabel,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    }
  }

  // --- Notifications ---
  void markAllNotificationsRead() {
    state = state.copyWith(
      notifications:
          state.notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
  }

  // --- Owner Services, Staff, Working Hours, Gallery, Promotions, Salon Settings ---
  Future<void> upsertService(SalonService service) async {
    final idx = state.services.indexWhere((s) => s.id == service.id);
    if (idx >= 0) {
      final list = [...state.services];
      list[idx] = service;
      state = state.copyWith(services: list);
    } else {
      state = state.copyWith(services: [service, ...state.services]);
    }
    if (!AppConfig.useMockData && service.salonId.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(service.salonId)
          .collection('services')
          .doc(service.id)
          .set(_serviceToMap(service), SetOptions(merge: true));
    }
  }

  Future<void> deleteService(String serviceId) async {
    final existing =
        state.services.where((s) => s.id == serviceId).firstOrNull;
    state = state.copyWith(
      services: state.services.where((s) => s.id != serviceId).toList(),
    );
    if (!AppConfig.useMockData &&
        existing != null &&
        existing.salonId.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(existing.salonId)
          .collection('services')
          .doc(serviceId)
          .delete();
    }
  }

  Future<void> addStaffMember(StaffMember member) async {
    state = state.copyWith(staff: [member, ...state.staff]);
    if (!AppConfig.useMockData && member.salonId.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(member.salonId)
          .collection('staff')
          .doc(member.id)
          .set({
        'salonId': member.salonId,
        'name': member.name,
        'roleKm': member.roleKm,
        'phone': member.phone,
        'rating': member.rating,
        'isAvailable': member.isAvailable,
        if (member.avatarUrl != null && member.avatarUrl!.isNotEmpty)
          'avatarUrl': member.avatarUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> updateWorkingHours(
    String salonId,
    List<SalonWorkingDay> days,
  ) async {
    state = state.copyWith(
      salons: state.salons
          .map((s) => s.id == salonId ? s.copyWith(workingDays: days) : s)
          .toList(),
    );
    if (!AppConfig.useMockData && salonId.isNotEmpty) {
      await FirebaseFirestore.instance.collection('salons').doc(salonId).update({
        'workingDays': days
            .map((d) => {
                  'dayKey': d.dayKey,
                  'dayLabelKm': d.dayLabelKm,
                  'isOpen': d.isOpen,
                  'openTime': d.openTime,
                  'closeTime': d.closeTime,
                })
            .toList(),
      });
    }
  }

  Future<void> addGalleryPhoto(String salonId, String url) async {
    final target = state.salons.where((s) => s.id == salonId).firstOrNull;
    final nextGallery = [...?target?.galleryUrls, url];
    state = state.copyWith(
      salons: state.salons.map((s) {
        if (s.id != salonId) return s;
        return s.copyWith(galleryUrls: [...s.galleryUrls, url]);
      }).toList(),
    );
    if (!AppConfig.useMockData && salonId.isNotEmpty) {
      await FirebaseFirestore.instance.collection('salons').doc(salonId).update({
        'galleryUrls': nextGallery,
      });
    }
  }

  Future<void> removeGalleryPhoto(String salonId, String url) async {
    final target = state.salons.where((s) => s.id == salonId).firstOrNull;
    final nextGallery =
        (target?.galleryUrls ?? const <String>[]).where((u) => u != url).toList();
    state = state.copyWith(
      salons: state.salons.map((s) {
        if (s.id != salonId) return s;
        return s.copyWith(
          galleryUrls: s.galleryUrls.where((u) => u != url).toList(),
        );
      }).toList(),
    );
    if (!AppConfig.useMockData && salonId.isNotEmpty) {
      await FirebaseFirestore.instance.collection('salons').doc(salonId).update({
        'galleryUrls': nextGallery,
      });
    }
  }

  void updateSalonProfile(Salon updated) {
    state = state.copyWith(
      salons: state.salons.map((s) => s.id == updated.id ? updated : s).toList(),
    );
  }

  Future<String?> submitNewSalonApplication(Salon salon) async {
    if (!AppConfig.useMockData) {
      try {
        await FirebaseFirestore.instance.collection('salons').doc(salon.id).set({
          'ownerId': salon.ownerId,
          'name': salon.name,
          'nameKm': salon.nameKm,
          'district': salon.district,
          'addressKm': salon.addressKm,
          'phone': salon.phone,
          'khqrAccountId': salon.khqrAccountId,
          'descriptionKm': salon.descriptionKm,
          'rating': salon.rating,
          'reviewCount': salon.reviewCount,
          'priceTier': salon.priceTier,
          'distanceKm': salon.distanceKm,
          'isOpenNow': salon.isOpenNow,
          'coverImageUrl': salon.coverImageUrl,
          'categories': salon.categories,
          'galleryUrls': salon.galleryUrls,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } on FirebaseException catch (e) {
        return e.message ?? 'មិនអាចរក្សាទុកហាងទៅ Firestore បានទេ';
      } catch (_) {
        return 'មិនអាចរក្សាទុកហាងទៅ Firestore បានទេ';
      }
    }
    state = state.copyWith(salons: [salon, ...state.salons]);
    return null;
  }

  void updateSalonStatus(
    String salonId,
    SalonApprovalStatus status, {
    String? reason,
  }) {
    String? targetOwnerId;
    final updatedSalons = state.salons.map((s) {
      if (s.id == salonId) {
        targetOwnerId = s.ownerId;
        return s.copyWith(status: status, statusReason: reason);
      }
      return s;
    }).toList();

    var updatedUsers = state.users;
    var updatedCurrentUser = state.currentUser;
    if (status == SalonApprovalStatus.approved && targetOwnerId != null) {
      updatedUsers = state.users
          .map(
            (u) => u.id == targetOwnerId ? u.copyWith(role: UserRole.owner) : u,
          )
          .toList();
      if (updatedCurrentUser?.id == targetOwnerId) {
        updatedCurrentUser = updatedCurrentUser!.copyWith(role: UserRole.owner);
      }
      if (!AppConfig.useMockData) {
        final db = FirebaseFirestore.instance;
        db.collection('salons').doc(salonId).update({'status': 'approved'});
        db.collection('users').doc(targetOwnerId).update({'role': 'owner'});
      }
    } else if (!AppConfig.useMockData) {
      final statusStr = switch (status) {
        SalonApprovalStatus.pending => 'pending',
        SalonApprovalStatus.approved => 'approved',
        SalonApprovalStatus.rejected => 'rejected',
        SalonApprovalStatus.suspended => 'suspended',
      };
      FirebaseFirestore.instance.collection('salons').doc(salonId).update({
        'status': statusStr,
        if (reason != null) 'statusReason': reason,
      });
    }

    state = state.copyWith(
      salons: updatedSalons,
      users: updatedUsers,
      currentUser: updatedCurrentUser,
    );
  }

  // --- Admin Actions ---
  void toggleUserActive(String userId) {
    state = state.copyWith(
      users: state.users
          .map((u) => u.id == userId ? u.copyWith(isActive: !u.isActive) : u)
          .toList(),
    );
  }

  void resolveDispute(String disputeId, DisputeStatus status) {
    state = state.copyWith(
      disputes: state.disputes
          .map((d) => d.id == disputeId ? d.copyWith(status: status) : d)
          .toList(),
    );
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('disputes')
            .doc(disputeId)
            .update({'status': status.name}),
      );
    }
  }

  void addCategory(String category) {
    final trimmed = category.trim();
    if (trimmed.isEmpty || state.categories.contains(trimmed)) {
      return;
    }
    final next = [...state.categories, trimmed];
    state = state.copyWith(categories: next);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('platform_settings')
            .doc('global')
            .set({'categories': next}, SetOptions(merge: true)),
      );
    }
  }

  void removeCategory(String category) {
    final next = state.categories.where((c) => c != category).toList();
    state = state.copyWith(categories: next);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('platform_settings')
            .doc('global')
            .set({'categories': next}, SetOptions(merge: true)),
      );
    }
  }

  void addBanner(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(banners: [trimmed, ...state.banners]);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('banners')
            .doc('ban_${DateTime.now().millisecondsSinceEpoch}')
            .set({
          'title': trimmed,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    }
  }

  void broadcastAnnouncement(String message) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(
      announcements: [trimmed, ...state.announcements],
      notifications: [
        AppNotification(
          id: 'noti_${DateTime.now().millisecondsSinceEpoch}',
          titleKm: 'សេចក្តីជូនដំណឹងពីប្រព័ន្ធ',
          bodyKm: trimmed,
          timeLabel: 'ឥឡូវនេះ',
        ),
        ...state.notifications,
      ],
    );
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('announcements')
            .doc('ann_${DateTime.now().millisecondsSinceEpoch}')
            .set({
          'message': trimmed,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    }
  }

  void updatePlatformCommission(int percent) {
    state = state.copyWith(platformCommissionPercent: percent);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('platform_settings')
            .doc('global')
            .set({'commissionPercent': percent}, SetOptions(merge: true)),
      );
    }
  }

  void addPromotion(Promotion promo) {
    state = state.copyWith(promotions: [promo, ...state.promotions]);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('promotions')
            .doc(promo.id)
            .set({
          'salonId': promo.salonId,
          'ownerId': state.currentUser?.id ?? '',
          'titleKm': promo.titleKm,
          'code': promo.code,
          'discountPercent': promo.discountPercent,
          'maxDiscountUsd': promo.maxDiscountUsd,
          'validUntilLabel': promo.validUntilLabel,
          'isActive': promo.isActive,
          'usageCount': promo.usageCount,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    }
  }

  void requestPayout({required String salonId, required double amountUsd, required String account}) {
    final payout = Payout(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      salonId: salonId,
      amountUsd: amountUsd,
      referenceCode: 'KHQR-${DateTime.now().millisecondsSinceEpoch % 100000}',
      destinationAccount: account,
      dateLabel: 'ថ្ងៃនេះ',
      status: PayoutStatus.processing,
    );
    state = state.copyWith(payouts: [payout, ...state.payouts]);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('payouts')
            .doc(payout.id)
            .set({
          'salonId': payout.salonId,
          'ownerId': state.currentUser?.id ?? '',
          'amountUsd': payout.amountUsd,
          'referenceCode': payout.referenceCode,
          'destinationAccount': payout.destinationAccount,
          'dateLabel': payout.dateLabel,
          'status': payout.status.name,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    }
  }

  void submitSupportTicket({
    required String subjectKm,
    required String categoryKm,
    required String messageKm,
    String? bookingCode,
  }) {
    final user = state.currentUser ?? _customerUser;
    final ticket = SupportTicket(
      id: 'tkt_${DateTime.now().millisecondsSinceEpoch}',
      userId: user.id,
      subjectKm: subjectKm,
      categoryKm: categoryKm,
      messageKm: messageKm,
      dateLabel: 'ថ្ងៃនេះ',
    );
    final normalizedCode = (bookingCode ?? '').trim();
    final matchedBooking = normalizedCode.isEmpty
        ? null
        : state.bookings
            .where((b) =>
                b.code.toLowerCase().contains(normalizedCode.toLowerCase()))
            .firstOrNull;
    final dispute = Dispute(
      id: 'dsp_${DateTime.now().millisecondsSinceEpoch}',
      bookingCode: normalizedCode.isEmpty ? ticket.id : normalizedCode,
      salonNameKm: matchedBooking?.salonNameKm ?? categoryKm,
      customerName: user.name,
      reasonKm: subjectKm.isNotEmpty ? subjectKm : messageKm,
      amountUsd: matchedBooking?.totalUsd ?? 0,
      dateLabel: 'ថ្ងៃនេះ',
      status: DisputeStatus.open,
    );
    state = state.copyWith(
      tickets: [ticket, ...state.tickets],
      disputes: [dispute, ...state.disputes],
    );
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('support_tickets')
            .doc(ticket.id)
            .set({
          'userId': ticket.userId,
          'subjectKm': ticket.subjectKm,
          'categoryKm': ticket.categoryKm,
          'messageKm': ticket.messageKm,
          'dateLabel': ticket.dateLabel,
          'statusLabelKm': ticket.statusLabelKm,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
      unawaited(
        FirebaseFirestore.instance
            .collection('disputes')
            .doc(dispute.id)
            .set({
          'bookingCode': dispute.bookingCode,
          'salonNameKm': dispute.salonNameKm,
          'customerId': user.id,
          'ownerId': matchedBooking?.ownerId ?? '',
          'customerName': dispute.customerName,
          'reasonKm': dispute.reasonKm,
          'amountUsd': dispute.amountUsd,
          'dateLabel': dispute.dateLabel,
          'status': dispute.status.name,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    }
  }

  void submitSalonRequest(String nameAndLocation) {
    state = state.copyWith(salonRequests: [nameAndLocation, ...state.salonRequests]);
    if (!AppConfig.useMockData) {
      unawaited(
        FirebaseFirestore.instance
            .collection('salon_requests')
            .doc('req_${DateTime.now().millisecondsSinceEpoch}')
            .set({
          'nameAndLocation': nameAndLocation,
          'userId': state.currentUser?.id ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
    }
  }
}

final appDataProvider = StateNotifierProvider<AppDataNotifier, AppDataState>(
  (ref) => AppDataNotifier(
    AppConfig.useMockData ? null : ref.read(firebaseAuthRepositoryProvider),
  ),
);

final authStateProvider = Provider<AppUser?>(
  (ref) => ref.watch(appDataProvider).currentUser,
);

final currentUserRoleProvider = Provider<UserRole>(
  (ref) => ref.watch(authStateProvider)?.role ?? UserRole.customer,
);

final localeProvider = StateProvider<Locale>((ref) => const Locale('km'));

final salonFilterProvider = StateProvider<SalonFilterState>(
  (ref) => const SalonFilterState(),
);

final bookingDraftProvider = StateProvider<BookingDraft>(
  (ref) => BookingDraft(date: DateTime.now().add(const Duration(days: 1))),
);

final filteredSalonsProvider = Provider<List<Salon>>((ref) {
  final state = ref.watch(appDataProvider);
  final filter = ref.watch(salonFilterProvider);
  var list = state.salons.where((s) => s.status == SalonApprovalStatus.approved);

  if (filter.district != 'ទាំងអស់') {
    list = list.where((s) => s.district == filter.district);
  }
  if (filter.category != 'ទាំងអស់') {
    list = list.where((s) => s.categories.contains(filter.category));
  }
  if (filter.priceTier != null) {
    list = list.where((s) => s.priceTier == filter.priceTier);
  }
  if (filter.minRating > 0) {
    list = list.where((s) => s.rating >= filter.minRating);
  }
  if (filter.query.trim().isNotEmpty) {
    final q = filter.query.trim().toLowerCase();
    list = list.where(
      (s) =>
          s.nameKm.toLowerCase().contains(q) ||
          s.name.toLowerCase().contains(q) ||
          s.district.toLowerCase().contains(q) ||
          s.categories.any((c) => c.toLowerCase().contains(q)),
    );
  }

  final result = list.toList();
  switch (filter.sortBy) {
    case 'rating':
      result.sort((a, b) => b.rating.compareTo(a.rating));
    case 'distance':
      result.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    case 'price_low':
      result.sort((a, b) => a.priceTier.length.compareTo(b.priceTier.length));
    default:
      result.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
  }
  return result;
});

/// Owner's primary salon in mock data.
final ownerSalonProvider = Provider<Salon>((ref) {
  final state = ref.watch(appDataProvider);
  final uid = state.currentUser?.id;
  if (uid != null) {
    final own = state.salons.where((s) => s.ownerId == uid).toList();
    if (own.isNotEmpty) return own.first;
  }
  if (!AppConfig.useMockData || state.salons.isEmpty) {
    return Salon(
      id: 'pending_salon',
      ownerId: uid ?? '',
      name: '',
      nameKm: 'ហាងរបស់ខ្ញុំ',
      district: 'បឹងកេងកង ១',
      addressKm: 'ភ្នំពេញ',
      phone: state.currentUser?.phone ?? '',
      descriptionKm: '',
      rating: 5.0,
      reviewCount: 0,
      distanceKm: 1.0,
      priceTier: r'$$',
      coverImageUrl: '',
      categories: const ['កាត់សក់'],
      workingDays: _defaultWorkingDays,
    );
  }
  return state.salons.firstWhere(
    (s) => s.ownerId == 'owner_1',
    orElse: () => state.salons.first,
  );
});

// --- Seed Data ---
const _customerUser = AppUser(
  id: 'cust_1',
  name: 'សុខ ចន្ទ្រា',
  phone: '012 889 456',
  email: 'chantrea.sok@example.com',
  role: UserRole.customer,
  district: 'បឹងកេងកង ១',
  loyaltyPoints: 420,
);

const _ownerUser = AppUser(
  id: 'owner_1',
  name: 'សុភា វឌ្ឍនា',
  phone: '016 772 310',
  email: 'sophea.owner@salonbookingkh.com',
  role: UserRole.owner,
  district: 'បឹងកេងកង ១',
);

const _adminUser = AppUser(
  id: 'admin_1',
  name: 'រដ្ឋា វិបុល (Admin)',
  phone: '077 555 001',
  email: 'admin@salonbookingkh.com',
  role: UserRole.admin,
  district: 'ដូនពេញ',
);

const List<SalonWorkingDay> _defaultWorkingDays = [
  SalonWorkingDay(dayKey: 'mon', dayLabelKm: 'ច័ន្ទ', isOpen: true, openTime: '08:30', closeTime: '20:00'),
  SalonWorkingDay(dayKey: 'tue', dayLabelKm: 'អង្គារ', isOpen: true, openTime: '08:30', closeTime: '20:00'),
  SalonWorkingDay(dayKey: 'wed', dayLabelKm: 'ពុធ', isOpen: true, openTime: '08:30', closeTime: '20:00'),
  SalonWorkingDay(dayKey: 'thu', dayLabelKm: 'ព្រហស្បតិ៍', isOpen: true, openTime: '08:30', closeTime: '20:00'),
  SalonWorkingDay(dayKey: 'fri', dayLabelKm: 'សុក្រ', isOpen: true, openTime: '08:30', closeTime: '20:30'),
  SalonWorkingDay(dayKey: 'sat', dayLabelKm: 'សៅរ៍', isOpen: true, openTime: '08:00', closeTime: '21:00'),
  SalonWorkingDay(dayKey: 'sun', dayLabelKm: 'អាទិត្យ', isOpen: true, openTime: '09:00', closeTime: '20:00'),
];

AppDataState _seedData() {
  final now = DateTime.now();
  return AppDataState(
    currentUser: _customerUser,
    salons: const [
      Salon(
        id: 'salon_1',
        ownerId: 'owner_1',
        name: 'Apsara Rose Beauty & Spa',
        nameKm: 'អប្សរា រ៉ូស ប៊ីយូធី & ស្ប៉ា',
        district: 'បឹងកេងកង ១',
        addressKm: 'ផ្ទះលេខ ៤២ ផ្លូវ ៣១០ សង្កាត់បឹងកេងកង ១',
        phone: '016 772 310',
        descriptionKm:
            'ហាងកែសម្ផស្ស និងថែរក្សាសក់ទំនើបនៅកណ្តាល BKK1 ជាមួយផលិតផលសរីរាង្គ និងជាងជំនាញ។',
        rating: 4.9,
        reviewCount: 218,
        distanceKm: 0.8,
        priceTier: r'$$',
        coverImageUrl:
            'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800',
        categories: ['កាត់សក់', 'លាបពណ៌សក់', 'ថែរក្សាមុខ', 'ស្ប៉ា និងម៉ាស្សា'],
        galleryUrls: [
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800',
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800',
          'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?w=800',
        ],
        khqrMerchantName: 'APSARA ROSE SALON',
        khqrAccountId: 'apsara_rose@aba',
        workingDays: _defaultWorkingDays,
      ),
      Salon(
        id: 'salon_2',
        ownerId: 'owner_2',
        name: 'Champa Studio Daun Penh',
        nameKm: 'ចំប៉ា ស្ទូឌីយ៉ូ ដូនពេញ',
        district: 'ដូនពេញ',
        addressKm: 'ផ្លូវ ១៧៨ ក្បែរសារមន្ទីរជាតិ ខណ្ឌដូនពេញ',
        phone: '012 440 221',
        descriptionKm:
            'ជំនាញកាត់សក់បុរស-នារី លាបពណ៌ និងតុបតែងមុខសម្រាប់កម្មវិធីពិសេស។',
        rating: 4.7,
        reviewCount: 142,
        distanceKm: 1.9,
        priceTier: r'$$',
        coverImageUrl:
            'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=800',
        categories: ['កាត់សក់', 'តុបតែងមុខ', 'លាបពណ៌សក់'],
        galleryUrls: [
          'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=800',
          'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=800',
        ],
        khqrMerchantName: 'CHAMPA STUDIO KH',
        khqrAccountId: 'champa_studio@acleda',
        workingDays: _defaultWorkingDays,
      ),
      Salon(
        id: 'salon_3',
        ownerId: 'owner_3',
        name: 'Khmersilk Nail & Lash Chamkarmon',
        nameKm: 'ខ្មែរស៊ីល ណែល & ឡាស ចំការមន',
        district: 'ចំការមន',
        addressKm: 'មហាវិថីព្រះនរោត្តម សង្កាត់ទន្លេបាសាក់',
        phone: '093 661 889',
        descriptionKm:
            'សេវាកម្មធ្វើក្រចក Gel តរោមភ្នែក និងថែរក្សាស្បែកមុខបែបកូរ៉េ។',
        rating: 4.8,
        reviewCount: 96,
        distanceKm: 2.3,
        priceTier: r'$',
        coverImageUrl:
            'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=800',
        categories: ['ធ្វើក្រចក', 'ថែរក្សាមុខ'],
        galleryUrls: [
          'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=800',
        ],
        khqrMerchantName: 'KHMERSILK NAIL',
        khqrAccountId: 'khmersilk@wing',
        workingDays: _defaultWorkingDays,
      ),
      Salon(
        id: 'salon_4',
        ownerId: 'owner_4',
        name: 'TK Luxury Hair & Spa',
        nameKm: 'ធីខេ ឡាក់សឺរី ហ៊ែរ & ស្ប៉ា',
        district: 'ទួលគោក',
        addressKm: 'ផ្លូវ ៣១៥ សង្កាត់បឹងកក់ ២ ខណ្ឌទួលគោក',
        phone: '089 321 900',
        descriptionKm:
            'បរិយាកាសស្ងប់ស្ងាត់ ផាសុកភាព និងសេវាកម្មស្ប៉ាសក់កម្រិតខ្ពស់។',
        rating: 4.6,
        reviewCount: 74,
        distanceKm: 4.1,
        priceTier: r'$$$',
        coverImageUrl:
            'https://images.unsplash.com/photo-1559599101-f09722fb4948?w=800',
        categories: ['កាត់សក់', 'ស្ប៉ា និងម៉ាស្សា', 'លាបពណ៌សក់'],
        workingDays: _defaultWorkingDays,
      ),
      Salon(
        id: 'salon_5',
        ownerId: 'owner_5',
        name: 'Sen Sok Bloom Salon',
        nameKm: 'សែនសុខ ប្លូម សាឡន',
        district: 'សែនសុខ',
        addressKm: 'ជិតផ្សារអ៊ីអន ២ សង្កាត់ភ្នំពេញថ្មី',
        phone: '015 510 772',
        descriptionKm:
            'ហាងកាត់សក់ និងថែរក្សាសម្ផស្សសម្រាប់គ្រួសារ តម្លៃសមរម្យ និងស្អាតបាត។',
        rating: 4.5,
        reviewCount: 53,
        distanceKm: 6.4,
        priceTier: r'$',
        coverImageUrl:
            'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800',
        categories: ['កាត់សក់', 'ធ្វើក្រចក', 'តុបតែងមុខ'],
        workingDays: _defaultWorkingDays,
      ),
      Salon(
        id: 'salon_6',
        ownerId: 'owner_6',
        name: 'Nary Glow Studio',
        nameKm: 'ណារី ក្លូ ស្ទូឌីយ៉ូ',
        district: 'ចំការមន',
        addressKm: 'ផ្លូវ ៣៦០ សង្កាត់បឹងកេងកង ៣ ខណ្ឌចំការមន',
        phone: '088 912 334',
        descriptionKm: 'ហាងថែរក្សាស្បែកមុខ និងធ្វើក្រចកទំនើប (ស្នើសុំចុះឈ្មោះថ្មី)។',
        rating: 0,
        reviewCount: 0,
        distanceKm: 2.1,
        priceTier: r'$$',
        coverImageUrl:
            'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?w=800',
        categories: ['ថែរក្សាមុខ', 'ធ្វើក្រចក'],
        status: SalonApprovalStatus.pending,
        workingDays: _defaultWorkingDays,
      ),
    ],
    services: const [
      SalonService(
        id: 'srv_1',
        salonId: 'salon_1',
        nameKm: 'កាត់សក់ និងផ្លុំម៉ូដនារី',
        nameEn: 'Women Haircut & Blowdry',
        categoryKm: 'កាត់សក់',
        priceUsd: 15,
        durationMinutes: 45,
        descriptionKm: 'រួមបញ្ចូលការកក់សក់ និងផ្លុំម៉ូដតាមចំណង់ចំណូលចិត្ត។',
      ),
      SalonService(
        id: 'srv_2',
        salonId: 'salon_1',
        nameKm: 'លាបពណ៌សក់ Balayage សរីរាង្គ',
        nameEn: 'Organic Balayage Color',
        categoryKm: 'លាបពណ៌សក់',
        priceUsd: 45,
        durationMinutes: 120,
        descriptionKm: 'ថ្នាំលាបសក់គ្មានជាតិអាម៉ូញាក់ ជួយរក្សាសក់ឱ្យទន់រលោង។',
      ),
      SalonService(
        id: 'srv_3',
        salonId: 'salon_1',
        nameKm: 'ស្ប៉ាមុខ និងម៉ាស្សាបន្ធូរអារម្មណ៍',
        nameEn: 'Relaxing Facial Spa',
        categoryKm: 'ថែរក្សាមុខ',
        priceUsd: 25,
        durationMinutes: 60,
      ),
      SalonService(
        id: 'srv_4',
        salonId: 'salon_2',
        nameKm: 'កាត់សក់ទាន់សម័យ',
        nameEn: 'Modern Haircut',
        categoryKm: 'កាត់សក់',
        priceUsd: 12,
        durationMinutes: 40,
      ),
      SalonService(
        id: 'srv_5',
        salonId: 'salon_3',
        nameKm: 'ធ្វើក្រចក Gel ដៃ និងជើង',
        nameEn: 'Gel Manicure & Pedicure',
        categoryKm: 'ធ្វើក្រចក',
        priceUsd: 18,
        durationMinutes: 75,
      ),
    ],
    staff: const [
      StaffMember(
        id: 'stf_1',
        salonId: 'salon_1',
        name: 'កញ្ញា ស្រីពេជ្រ',
        roleKm: 'ជាងកាត់សក់ជំនាញ',
        phone: '012 333 111',
        rating: 4.9,
      ),
      StaffMember(
        id: 'stf_2',
        salonId: 'salon_1',
        name: 'លោក ដារ៉ា',
        roleKm: 'អ្នកជំនាញលាបពណ៌សក់',
        phone: '017 444 222',
        rating: 4.8,
      ),
      StaffMember(
        id: 'stf_3',
        salonId: 'salon_1',
        name: 'កញ្ញា ម៉ាលីស',
        roleKm: 'អ្នកជំនាញថែរក្សាមុខ',
        phone: '096 555 333',
        rating: 4.9,
      ),
    ],
    bookings: [
      Booking(
        id: 'bk_1',
        code: '#SBK-1042',
        salonId: 'salon_1',
        salonNameKm: 'អប្សរា រ៉ូស ប៊ីយូធី & ស្ប៉ា',
        serviceId: 'srv_1',
        serviceNameKm: 'កាត់សក់ និងផ្លុំម៉ូដនារី',
        customerId: 'cust_1',
        customerName: 'សុខ ចន្ទ្រា',
        customerPhone: '012 889 456',
        ownerId: 'owner_1',
        staffId: 'stf_1',
        staffName: 'កញ្ញា ស្រីពេជ្រ',
        appointmentDate: now.add(const Duration(days: 1)),
        timeSlot: '10:30',
        durationMinutes: 45,
        totalUsd: 15,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.paid,
      ),
      Booking(
        id: 'bk_2',
        code: '#SBK-1043',
        salonId: 'salon_3',
        salonNameKm: 'ខ្មែរស៊ីល ណែល & ឡាស ចំការមន',
        serviceId: 'srv_5',
        serviceNameKm: 'ធ្វើក្រចក Gel ដៃ និងជើង',
        customerId: 'cust_1',
        customerName: 'សុខ ចន្ទ្រា',
        customerPhone: '012 889 456',
        ownerId: 'owner_3',
        appointmentDate: now.add(const Duration(days: 3)),
        timeSlot: '14:00',
        durationMinutes: 75,
        totalUsd: 18,
        status: BookingStatus.pending,
        paymentStatus: PaymentStatus.pendingVerification,
      ),
      Booking(
        id: 'bk_3',
        code: '#SBK-1029',
        salonId: 'salon_2',
        salonNameKm: 'ចំប៉ា ស្ទូឌីយ៉ូ ដូនពេញ',
        serviceId: 'srv_4',
        serviceNameKm: 'កាត់សក់ទាន់សម័យ',
        customerId: 'cust_1',
        customerName: 'សុខ ចន្ទ្រា',
        customerPhone: '012 889 456',
        ownerId: 'owner_2',
        appointmentDate: now.subtract(const Duration(days: 5)),
        timeSlot: '16:00',
        durationMinutes: 40,
        totalUsd: 12,
        status: BookingStatus.completed,
        paymentStatus: PaymentStatus.paid,
      ),
      Booking(
        id: 'bk_4',
        code: '#SBK-1044',
        salonId: 'salon_1',
        salonNameKm: 'អប្សរា រ៉ូស ប៊ីយូធី & ស្ប៉ា',
        serviceId: 'srv_2',
        serviceNameKm: 'លាបពណ៌សក់ Balayage សរីរាង្គ',
        ownerId: 'owner_1',
        staffId: 'stf_2',
        staffName: 'លោក ដារ៉ា',
        appointmentDate: now,
        timeSlot: '13:30',
        durationMinutes: 120,
        totalUsd: 45,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.unpaid,
        paymentMethod: PaymentMethod.cash,
        isWalkIn: true,
        walkInName: 'លី ណារី (Walk-in)',
        walkInPhone: '077 998 112',
      ),
    ],
    reviews: const [
      Review(
        id: 'rev_1',
        salonId: 'salon_1',
        customerId: 'cust_1',
        customerName: 'សុខ ចន្ទ្រា',
        serviceNameKm: 'កាត់សក់ និងផ្លុំម៉ូដនារី',
        rating: 5.0,
        commentKm: 'សេវាកម្មល្អណាស់ ជាងរួសរាយ ហើយហាងស្អាតមានផាសុកភាព។',
        dateLabel: '២ ថ្ងៃមុន',
        ownerReplyKm: 'សូមអរគុណច្រើនបងចន្ទ្រា! រីករាយដែលបានបម្រើសេវាកម្មជូនបង។',
      ),
      Review(
        id: 'rev_2',
        salonId: 'salon_1',
        customerId: 'cust_2',
        customerName: 'កញ្ញា វីរៈ',
        serviceNameKm: 'ស្ប៉ាមុខ និងម៉ាស្សាបន្ធូរអារម្មណ៍',
        rating: 4.8,
        commentKm: 'ស្ប៉ាមុខធ្វើឱ្យស្បែកស្រស់ថ្លា និងបន្ធូរអារម្មណ៍បានល្អ។',
        dateLabel: '១ សប្តាហ៍មុន',
      ),
    ],
    promotions: const [
      Promotion(
        id: 'promo_1',
        salonId: 'salon_1',
        titleKm: 'បញ្ចុះតម្លៃ 20% សម្រាប់ការកក់លើកដំបូង',
        code: 'WELCOME20',
        discountPercent: 20,
        maxDiscountUsd: 10,
        validUntilLabel: '៣១ ធ្នូ ២០២៦',
        usageCount: 38,
      ),
      Promotion(
        id: 'promo_2',
        salonId: 'salon_1',
        titleKm: 'បញ្ចុះតម្លៃ 15% ចុងសប្តាហ៍ BKK1',
        code: 'BKK15',
        discountPercent: 15,
        maxDiscountUsd: 8,
        validUntilLabel: '១៥ មករា ២០២៧',
        usageCount: 19,
      ),
    ],
    chatThreads: const [
      ChatThread(
        id: 'thr_1',
        salonId: 'salon_1',
        salonNameKm: 'អប្សរា រ៉ូស ប៊ីយូធី & ស្ប៉ា',
        customerId: 'cust_1',
        customerName: 'សុខ ចន្ទ្រា',
        lastMessage: '',
        lastMessageTime: '',
        unreadCount: 0,
      ),
      ChatThread(
        id: 'thr_2',
        salonId: 'salon_3',
        salonNameKm: 'ខ្មែរស៊ីល ណែល & ឡាស ចំការមន',
        customerId: 'cust_1',
        customerName: 'សុខ ចន្ទ្រា',
        lastMessage: '',
        lastMessageTime: '',
        unreadCount: 0,
      ),
    ],
    chatMessages: const [],
    notifications: const [
      AppNotification(
        id: 'noti_1',
        titleKm: 'ការកក់ #SBK-1042 ត្រូវបានបញ្ជាក់',
        bodyKm: 'ហាង អប្សរា រ៉ូស បានបញ្ជាក់ការណាត់ជួបរបស់អ្នកនៅម៉ោង ១០:៣០។',
        timeLabel: '១៥ នាទីមុន',
      ),
      AppNotification(
        id: 'noti_2',
        titleKm: 'ប្រូម៉ូសិនពិសេស WELCOME20',
        bodyKm: 'ប្រើកូដ WELCOME20 ដើម្បីទទួលបានការបញ្ចុះតម្លៃ 20% ថ្ងៃនេះ!',
        timeLabel: '២ ម៉ោងមុន',
        isRead: true,
      ),
    ],
    payouts: const [
      Payout(
        id: 'pay_1',
        salonId: 'salon_1',
        amountUsd: 320,
        referenceCode: 'KHQR-88241',
        destinationAccount: 'apsara_rose@aba',
        dateLabel: '០៥ ធ្នូ ២០២៦',
        status: PayoutStatus.completed,
      ),
      Payout(
        id: 'pay_2',
        salonId: 'salon_1',
        amountUsd: 215,
        referenceCode: 'KHQR-88109',
        destinationAccount: 'apsara_rose@aba',
        dateLabel: '២៨ វិច្ឆិកា ២០២៦',
        status: PayoutStatus.completed,
      ),
    ],
    disputes: const [
      Dispute(
        id: 'dsp_1',
        bookingCode: '#SBK-1018',
        salonNameKm: 'ចំប៉ា ស្ទូឌីយ៉ូ ដូនពេញ',
        customerName: 'ម៉ៅ សុផល',
        reasonKm: 'អតិថិជនស្នើសុំសងប្រាក់វិញដោយសារពន្យារពេលយូរ',
        amountUsd: 18,
        dateLabel: '០៩ ធ្នូ ២០២៦',
        status: DisputeStatus.open,
      ),
    ],
    tickets: const [],
    favoriteSalonIds: const {'salon_1', 'salon_3'},
    salonRequests: const [],
    users: const [
      _customerUser,
      _ownerUser,
      AppUser(
        id: 'cust_2',
        name: 'កញ្ញា វីរៈ',
        phone: '092 114 889',
        email: 'vireak@example.com',
        role: UserRole.customer,
        district: 'ទួលគោក',
        loyaltyPoints: 180,
      ),
      AppUser(
        id: 'owner_2',
        name: 'ចាន់ មករា',
        phone: '012 440 221',
        email: 'makara@champa.kh',
        role: UserRole.owner,
        district: 'ដូនពេញ',
      ),
      _adminUser,
    ],
    categories: const [
      'កាត់សក់',
      'លាបពណ៌សក់',
      'ថែរក្សាមុខ',
      'ធ្វើក្រចក',
      'ស្ប៉ា និងម៉ាស្សា',
      'តុបតែងមុខ',
    ],
    banners: const [
      'ប្រូម៉ូសិនចុងឆ្នាំ WELCOME20 — បញ្ចុះ 20%',
      'ហាងស្ប៉ាល្បីៗនៅ BKK1 និងដូនពេញ',
    ],
    announcements: const [
      'ប្រព័ន្ធ KHQR ដំណើរការជាធម្មតា 24/7 សម្រាប់គ្រប់ធនាគារ Bakong។',
    ],
    platformCommissionPercent: 10,
  );
}
