class Review {
  const Review({
    required this.id,
    required this.salonId,
    required this.customerId,
    required this.customerName,
    required this.serviceNameKm,
    required this.rating,
    required this.commentKm,
    required this.dateLabel,
    this.ownerReplyKm,
  });

  final String id;
  final String salonId;
  final String customerId;
  final String customerName;
  final String serviceNameKm;
  final double rating;
  final String commentKm;
  final String dateLabel;
  final String? ownerReplyKm;

  Review copyWith({String? ownerReplyKm}) {
    return Review(
      id: id,
      salonId: salonId,
      customerId: customerId,
      customerName: customerName,
      serviceNameKm: serviceNameKm,
      rating: rating,
      commentKm: commentKm,
      dateLabel: dateLabel,
      ownerReplyKm: ownerReplyKm ?? this.ownerReplyKm,
    );
  }
}
