class ChatMessageModel {
  final String id;
  final String orderId;
  final String senderId;
  final String senderRole; // 'customer' | 'driver'
  final String message;
  final DateTime timestamp;
  final bool isRead;

  const ChatMessageModel({
    required this.id,
    required this.orderId,
    required this.senderId,
    required this.senderRole,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'senderId': senderId,
      'senderRole': senderRole,
      'message': message,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
    };
  }

  factory ChatMessageModel.fromMap(String key, Map<dynamic, dynamic> map) {
    return ChatMessageModel(
      id: key,
      orderId: map['orderId'] as String? ?? '',
      senderId: map['senderId'] as String? ?? '',
      senderRole: map['senderRole'] as String? ?? 'customer',
      message: map['message'] as String? ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (map['timestamp'] as int?) ?? 0,
      ),
      isRead: map['isRead'] as bool? ?? false,
    );
  }
}
