class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.userId,
    required this.subjectKm,
    required this.categoryKm,
    required this.messageKm,
    required this.dateLabel,
    this.statusLabelKm = 'បានទទួល',
  });

  final String id;
  final String userId;
  final String subjectKm;
  final String categoryKm;
  final String messageKm;
  final String dateLabel;
  final String statusLabelKm;
}
