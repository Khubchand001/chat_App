import 'package:chat_app/models/chat_message.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/Services/api_service.dart';
import '../Widgets/Chat_Bubbles.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  List<ChatMessage> messages = [];
  bool isLoading = false;
  String? threadId;

  Future<void> pickImageFromCamera() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        messages.add(
          ChatMessage(imagePath: image.path, isSender: true, time: _timeNow()),
        );
      });
    }
  }

  //  API CALL
  Future<void> sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final text = _controller.text.trim();
    _controller.clear();

    setState(() {
      messages.add(ChatMessage(text: text, isSender: true, time: _timeNow()));
      isLoading = true;
    });

    try {
      final res = await ApiService.sendText(text);

      setState(() {
        messages.add(ChatMessage(text: res, isSender: false, time: _timeNow()));
      });
    } catch (e) {
      setState(() {
        messages.add(
          ChatMessage(
            text: " Failed to connect",
            isSender: false,
            time: _timeNow(),
          ),
        );
      });
    }

    setState(() => isLoading = false);
  }

  String _timeNow() {
    final now = DateTime.now();
    return "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F3),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(children: [title(), header()]),
            ),

            chatArea(),

            inputbar(),
          ],
        ),
      ),
    );
  }

  Widget title() {
    return Container(
      margin: EdgeInsets.only(top: 20, left: 24, right: 10),
      height: 50,
      width: double.infinity,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Message",
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.more_horiz, color: const Color(0xFF000000)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Container(
      margin: EdgeInsets.only(top: 20, left: 24, right: 10),
      height: 50,
      width: double.infinity,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                  "https://images.unsplash.com/photo-1508214751196-bcfd4ca60f91?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8cHJvZmlsZSUyMHBpY3R1cmV8ZW58MHx8MHx8fDA%3D&auto=format&fit=crop&w=500&q=60",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "David Wayne",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "(+44) 50 9285 3022",
                      style: TextStyle(color: Colors.black87, fontSize: 13),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.videocam_outlined,
                  color: const Color(0xFF000000),
                ),
              ),
              const SizedBox(width: 12),

              IconButton(
                onPressed: () {},
                icon: Icon(Icons.call_outlined, color: const Color(0xFF000000)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget chatArea() {
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: messages.length + (isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == messages.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text("Assistant is typing..."),
            );
          }

          final msg = messages[index];
          return msg.isSender
              ? SenderBubble(text: msg.text ?? "", time: msg.time)
              : ReceiverBubble(text: msg.text ?? "", time: msg.time);
        },
      ),
    );
  }

  Widget inputbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Type a message ...",
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),

                suffixIcon: IconButton(
                  icon: const Icon(Icons.camera_alt_outlined),
                  color: Colors.grey,
                  onPressed: pickImageFromCamera,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),
          GestureDetector(
            onTap: sendMessage,
            child: const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
