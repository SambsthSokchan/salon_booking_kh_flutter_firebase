class Promotion {
  const Promotion({
    required this.id,
    required this.salonId,
    required this.titleKm,
    required this.code,
    required this.discountPercent,
    required this.maxDiscountUsd,
    required this.validUntilLabel,
    this.isActive = true,
    this.usageCount = 0,
  });

  final String id;
  final String salonId;
  final String titleKm;
  final String code;
  final int discountPercent;
  final double maxDiscountUsd;
  final String validUntilLabel;
  final bool isActive;
  final int usageCount;

  Promotion copyWith({bool? isActive}) {
    return Promotion(
      id: id,
      salonId: salonId,
      titleKm: titleKm,
      code: code,
      discountPercent: discountPercent,
      maxDiscountUsd: maxDiscountUsd,
      validUntilLabel: validUntilLabel,
      isActive: isActive ?? this.isActive,
      usageCount: usageCount,
    );
  }
}
