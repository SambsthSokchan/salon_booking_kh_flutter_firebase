class ChatThread {
  const ChatThread({
    required this.id,
    required this.salonId,
    required this.salonNameKm,
    required this.customerId,
    required this.customerName,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.avatarUrl,
  });

  final String id;
  final String salonId;
  final String salonNameKm;
  final String customerId;
  final String customerName;
  final String lastMessage;
  final String lastMessageTime;
  final int unreadCount;
  final String? avatarUrl;

  ChatThread copyWith({
    String? lastMessage,
    String? lastMessageTime,
    int? unreadCount,
  }) {
    return ChatThread(
      id: id,
      salonId: salonId,
      salonNameKm: salonNameKm,
      customerId: customerId,
      customerName: customerName,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      avatarUrl: avatarUrl,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.senderName,
    required this.isFromCustomer,
    required this.text,
    required this.timeLabel,
  });

  final String id;
  final String threadId;
  final String senderId;
  final String senderName;
  final bool isFromCustomer;
  final String text;
  final String timeLabel;
}
