class SalonService {
  const SalonService({
    required this.id,
    required this.salonId,
    required this.nameKm,
    required this.nameEn,
    required this.categoryKm,
    required this.priceUsd,
    required this.durationMinutes,
    this.descriptionKm = '',
    this.imageUrl = '',
    this.isActive = true,
  });

  final String id;
  final String salonId;
  final String nameKm;
  final String nameEn;
  final String categoryKm;
  final double priceUsd;
  final int durationMinutes;
  final String descriptionKm;
  final String imageUrl;
  final bool isActive;

  SalonService copyWith({
    String? nameKm,
    String? nameEn,
    String? categoryKm,
    double? priceUsd,
    int? durationMinutes,
    String? descriptionKm,
    String? imageUrl,
    bool? isActive,
  }) {
    return SalonService(
      id: id,
      salonId: salonId,
      nameKm: nameKm ?? this.nameKm,
      nameEn: nameEn ?? this.nameEn,
      categoryKm: categoryKm ?? this.categoryKm,
      priceUsd: priceUsd ?? this.priceUsd,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      descriptionKm: descriptionKm ?? this.descriptionKm,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}
