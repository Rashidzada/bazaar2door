import 'package:firebase_database/firebase_database.dart';
import '../models/chat_message_model.dart';

class ChatService {
  FirebaseDatabase get _db => FirebaseDatabase.instance;

  DatabaseReference _chatRef(String orderId) =>
      _db.ref('chats/$orderId/messages');

  Future<void> sendMessage(ChatMessageModel message) async {
    final ref = _chatRef(message.orderId).push();
    await ref.set(message.toMap());
  }

  Stream<List<ChatMessageModel>> getMessages(String orderId) {
    return _chatRef(orderId).orderByChild('timestamp').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      return data.entries
          .map((e) => ChatMessageModel.fromMap(
                e.key as String,
                e.value as Map<dynamic, dynamic>,
              ))
          .toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    });
  }

  Future<void> markRead(String orderId, String messageId) async {
    await _chatRef(orderId).child(messageId).update({'isRead': true});
  }
}
