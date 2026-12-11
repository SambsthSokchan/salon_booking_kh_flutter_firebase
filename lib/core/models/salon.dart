enum SalonApprovalStatus { pending, approved, rejected, suspended }

class SalonWorkingDay {
  const SalonWorkingDay({
    required this.dayKey,
    required this.dayLabelKm,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  final String dayKey;
  final String dayLabelKm;
  final bool isOpen;
  final String openTime;
  final String closeTime;

  SalonWorkingDay copyWith({
    bool? isOpen,
    String? openTime,
    String? closeTime,
  }) {
    return SalonWorkingDay(
      dayKey: dayKey,
      dayLabelKm: dayLabelKm,
      isOpen: isOpen ?? this.isOpen,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
    );
  }
}

class Salon {
  const Salon({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.nameKm,
    required this.district,
    required this.addressKm,
    required this.phone,
    required this.descriptionKm,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.priceTier,
    required this.coverImageUrl,
    required this.categories,
    this.galleryUrls = const [],
    this.status = SalonApprovalStatus.approved,
    this.statusReason,
    this.isOpenNow = true,
    this.khqrMerchantName = 'SALON BOOKING KH',
    this.khqrAccountId = 'salon_kh@aba',
    this.workingDays = const [],
  });

  final String id;
  final String ownerId;
  final String name;
  final String nameKm;
  final String district;
  final String addressKm;
  final String phone;
  final String descriptionKm;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String priceTier; // e.g. "$", "$$", "$$$"
  final String coverImageUrl;
  final List<String> categories;
  final List<String> galleryUrls;
  final SalonApprovalStatus status;
  final String? statusReason;
  final bool isOpenNow;
  final String khqrMerchantName;
  final String khqrAccountId;
  final List<SalonWorkingDay> workingDays;

  Salon copyWith({
    String? name,
    String? nameKm,
    String? district,
    String? addressKm,
    String? phone,
    String? descriptionKm,
    double? rating,
    int? reviewCount,
    double? distanceKm,
    String? priceTier,
    String? coverImageUrl,
    List<String>? categories,
    List<String>? galleryUrls,
    SalonApprovalStatus? status,
    String? statusReason,
    bool? isOpenNow,
    String? khqrMerchantName,
    String? khqrAccountId,
    List<SalonWorkingDay>? workingDays,
  }) {
    return Salon(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      nameKm: nameKm ?? this.nameKm,
      district: district ?? this.district,
      addressKm: addressKm ?? this.addressKm,
      phone: phone ?? this.phone,
      descriptionKm: descriptionKm ?? this.descriptionKm,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceKm: distanceKm ?? this.distanceKm,
      priceTier: priceTier ?? this.priceTier,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      categories: categories ?? this.categories,
      galleryUrls: galleryUrls ?? this.galleryUrls,
      status: status ?? this.status,
      statusReason: statusReason ?? this.statusReason,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      khqrMerchantName: khqrMerchantName ?? this.khqrMerchantName,
      khqrAccountId: khqrAccountId ?? this.khqrAccountId,
      workingDays: workingDays ?? this.workingDays,
    );
  }
}
