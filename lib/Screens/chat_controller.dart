import '../../models/chat_message.dart';
import '../Services/api_service.dart';

class ChatController {
  List<ChatMessage> messages = [];
  String? threadId;

  Future<ChatMessage> send(String text) async {
    final res = await ApiService.sendText(text);
  

    return ChatMessage(
      text: res['reply'],
      isSender: false,
      time: _timeNow(),
    );
  }

  String _timeNow() {
    final now = DateTime.now();
    return "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
  }
}
