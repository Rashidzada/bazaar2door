import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models/chat_message_model.dart';
import '../data/services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  StreamSubscription<List<ChatMessageModel>>? _messagesSubscription;
  String? _currentOrderId;
  List<ChatMessageModel> _messages = [];

  List<ChatMessageModel> get messages => _messages;

  void listenToOrder(String orderId) {
    if (_currentOrderId == orderId) return;
    _currentOrderId = orderId;
    _messagesSubscription?.cancel();
    _messagesSubscription = _chatService.getMessages(orderId).listen((msgs) {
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
    _messagesSubscription?.cancel();
    _messages = [];
    _currentOrderId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    super.dispose();
  }
}
