enum PayoutStatus { completed, processing, pending }

class Payout {
  const Payout({
    required this.id,
    required this.salonId,
    required this.amountUsd,
    required this.referenceCode,
    required this.destinationAccount,
    required this.dateLabel,
    required this.status,
  });

  final String id;
  final String salonId;
  final double amountUsd;
  final String referenceCode;
  final String destinationAccount;
  final String dateLabel;
  final PayoutStatus status;
}
