enum BookingStatus { pending, confirmed, completed, cancelled, noShow }

enum PaymentStatus { unpaid, pendingVerification, paid, refunded }

enum PaymentMethod { khqr, cash }

class Booking {
  const Booking({
    required this.id,
    required this.code,
    required this.salonId,
    required this.salonNameKm,
    required this.serviceId,
    required this.serviceNameKm,
    required this.ownerId,
    required this.appointmentDate,
    required this.timeSlot,
    required this.durationMinutes,
    required this.totalUsd,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod = PaymentMethod.khqr,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.staffId,
    this.staffName,
    this.isWalkIn = false,
    this.walkInName,
    this.walkInPhone,
    this.notes,
    this.voucherCode,
    this.discountUsd = 0,
  });

  final String id;
  final String code;
  final String salonId;
  final String salonNameKm;
  final String serviceId;
  final String serviceNameKm;
  final String? customerId;
  final String? customerName;
  final String? customerPhone;
  final String ownerId;
  final String? staffId;
  final String? staffName;
  final DateTime appointmentDate;
  final String timeSlot;
  final int durationMinutes;
  final double totalUsd;
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final bool isWalkIn;
  final String? walkInName;
  final String? walkInPhone;
  final String? notes;
  final String? voucherCode;
  final double discountUsd;

  String get displayCustomerName =>
      isWalkIn ? (walkInName ?? 'អតិថិជនផ្ទាល់') : (customerName ?? 'អតិថិជន');

  String get displayCustomerPhone =>
      isWalkIn ? (walkInPhone ?? '') : (customerPhone ?? '');

  Booking copyWith({
    DateTime? appointmentDate,
    String? timeSlot,
    String? staffId,
    String? staffName,
    double? totalUsd,
    BookingStatus? status,
    PaymentStatus? paymentStatus,
    PaymentMethod? paymentMethod,
    String? notes,
  }) {
    return Booking(
      id: id,
      code: code,
      salonId: salonId,
      salonNameKm: salonNameKm,
      serviceId: serviceId,
      serviceNameKm: serviceNameKm,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      ownerId: ownerId,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      timeSlot: timeSlot ?? this.timeSlot,
      durationMinutes: durationMinutes,
      totalUsd: totalUsd ?? this.totalUsd,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isWalkIn: isWalkIn,
      walkInName: walkInName,
      walkInPhone: walkInPhone,
      notes: notes ?? this.notes,
      voucherCode: voucherCode,
      discountUsd: discountUsd,
    );
  }
}
