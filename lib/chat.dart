import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/api_service.dart';

class ChatPage extends StatefulWidget {
  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final List<ChatMessage> messages = [
    ChatMessage(
        role: "bot",
        text: "Hello 👋 I’m your AI assistant. How can I help you today?"),
  ];

  final TextEditingController _controller = TextEditingController();
  final ApiService apiService = ApiService();
  final user = FirebaseAuth.instance.currentUser;

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      messages.add(ChatMessage(role: "user", text: text));
      _controller.clear();
    });

    final reply = await apiService.sendMessage(text);

    setState(() {
      messages.add(ChatMessage(role: "bot", text: reply));
    });
  }
Future<void> endSession() async {
  final sessionsRef = FirebaseFirestore.instance
      .collection("users")
      .doc(user!.uid)
      .collection("sessions");

  final snapshot = await sessionsRef.get();
  final sessionNumber = snapshot.docs.length + 1;

  await sessionsRef.add({
    "title": "Session $sessionNumber",
    "date": DateTime.now(),
    "messages":
        messages.map((m) => {"role": m.role, "text": m.text}).toList(),
    "preview": messages.isNotEmpty ? messages.first.text : "",
  });

  Navigator.pop(context);
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Session"),
        backgroundColor: const Color(0xFF2E86C1),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: endSession,
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFA7D8F0), Color(0xFF2E86C1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isUser = msg.role == "user";
                  return Align(
                    alignment:
                        isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(14),
                      constraints: const BoxConstraints(maxWidth: 250),
                      decoration: BoxDecoration(
                        color: isUser ? Colors.indigo : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          color: isUser ? Colors.white : Colors.black87,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              color: Colors.white.withOpacity(0.9),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Type your message...",
                        border: InputBorder.none,
                      ),
                      onSubmitted: sendMessage,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.indigo),
                    onPressed: () => sendMessage(_controller.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
