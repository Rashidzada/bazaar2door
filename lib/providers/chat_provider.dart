import 'package:flutter/material.dart';
import '../data/services/chat_service.dart';
import '../data/models/chat_message_model.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  String? _currentOrderId;
  List<ChatMessageModel> _messages = [];

  List<ChatMessageModel> get messages => _messages;

  void listenToOrder(String orderId) {
    if (_currentOrderId == orderId) return;
    _currentOrderId = orderId;
    _chatService.getMessages(orderId).listen((msgs) {
      _messages = msgs;
      notifyListeners();
    });
  }

  Future<void> sendMessage({
    required String orderId,
    required String senderId,
    required String senderRole,
    required String message,
  }) async {
    final msg = ChatMessageModel(
      id: '',
      orderId: orderId,
      senderId: senderId,
      senderRole: senderRole,
      message: message,
      timestamp: DateTime.now(),
    );
    await _chatService.sendMessage(msg);
  }

  void clear() {
    _messages = [];
    _currentOrderId = null;
    notifyListeners();
  }
}
