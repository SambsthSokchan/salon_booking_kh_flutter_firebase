enum DisputeStatus { open, underReview, resolved }

class Dispute {
  const Dispute({
    required this.id,
    required this.bookingCode,
    required this.salonNameKm,
    required this.customerName,
    required this.reasonKm,
    required this.amountUsd,
    required this.dateLabel,
    required this.status,
  });

  final String id;
  final String bookingCode;
  final String salonNameKm;
  final String customerName;
  final String reasonKm;
  final double amountUsd;
  final String dateLabel;
  final DisputeStatus status;

  Dispute copyWith({DisputeStatus? status}) {
    return Dispute(
      id: id,
      bookingCode: bookingCode,
      salonNameKm: salonNameKm,
      customerName: customerName,
      reasonKm: reasonKm,
      amountUsd: amountUsd,
      dateLabel: dateLabel,
      status: status ?? this.status,
    );
  }
}
