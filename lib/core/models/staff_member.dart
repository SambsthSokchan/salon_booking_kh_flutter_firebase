class StaffMember {
  const StaffMember({
    required this.id,
    required this.salonId,
    required this.name,
    required this.roleKm,
    required this.phone,
    this.rating = 4.9,
    this.isAvailable = true,
    this.avatarUrl,
  });

  final String id;
  final String salonId;
  final String name;
  final String roleKm;
  final String phone;
  final double rating;
  final bool isAvailable;
  final String? avatarUrl;

  StaffMember copyWith({
    String? name,
    String? roleKm,
    String? phone,
    double? rating,
    bool? isAvailable,
    String? avatarUrl,
  }) {
    return StaffMember(
      id: id,
      salonId: salonId,
      name: name ?? this.name,
      roleKm: roleKm ?? this.roleKm,
      phone: phone ?? this.phone,
      rating: rating ?? this.rating,
      isAvailable: isAvailable ?? this.isAvailable,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
