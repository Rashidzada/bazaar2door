import '../models/chat_message_model.dart';
import 'local_data_store.dart';

class ChatService {
  final LocalDataStore _store = LocalDataStore.instance;

  Future<void> sendMessage(ChatMessageModel message) =>
      _store.sendMessage(message);

  Stream<List<ChatMessageModel>> getMessages(String orderId) =>
      _store.watchMessages(orderId);

  Future<void> markRead(String orderId, String messageId) =>
      _store.markRead(orderId, messageId);
}
