class ChatMessage {
  final String? text;
  final String? imagePath;
  final bool isSender;
  final String time;

  ChatMessage({
    this.text,
    this.imagePath,
    required this.isSender,
    required this.time,
  });
}
