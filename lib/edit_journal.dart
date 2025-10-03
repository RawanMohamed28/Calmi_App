import 'package:calmi/services/Api_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AddJournal extends StatefulWidget {
  @override
  _AddJournalState createState() => _AddJournalState();
}

class _AddJournalState extends State<AddJournal> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser;
  bool _isSaving = false;

  final ApiService _apiService = ApiService(); 

  Future<void> _saveJournal() async {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _isSaving = true;
    });

    String content = _controller.text.trim();
    String title = _titleController.text.isEmpty
        ? "Untitled"
        : _titleController.text.trim();

    String emotion = await _apiService.sendMessage(
      "Analyze the emotion of this journal entry and respond with one word (Happy, Sad, Calm, Stressed): $content",
    );

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("journals")
        .add({
      "title": title,
      "content": content,
      "date": DateTime.now(),
      "emotion": emotion,
    });

    setState(() {
      _isSaving = false;
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Journal"),
        backgroundColor: const Color(0xFF2E86C1),
        actions: [
          IconButton(
            icon: const Icon(Icons.done, color: Colors.white),
            onPressed: _saveJournal,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFA7D8F0), Color(0xFF2E86C1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: _isSaving
            ? const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        hintText: "Journal Title",
                        border: InputBorder.none,
                      ),
                    ),
                    TextField(
                      controller: _controller,
                      keyboardType: TextInputType.multiline,
                      maxLines: null,
                      style:
                          const TextStyle(fontSize: 18, color: Colors.black87),
                      decoration: const InputDecoration(
                        hintText: "Write your journal here...",
                        border: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
