class AppNotification {
  const AppNotification({
    required this.id,
    required this.titleKm,
    required this.bodyKm,
    required this.timeLabel,
    this.isRead = false,
    this.type = 'booking',
  });

  final String id;
  final String titleKm;
  final String bodyKm;
  final String timeLabel;
  final bool isRead;
  final String type;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      titleKm: titleKm,
      bodyKm: bodyKm,
      timeLabel: timeLabel,
      isRead: isRead ?? this.isRead,
      type: type,
    );
  }
}
