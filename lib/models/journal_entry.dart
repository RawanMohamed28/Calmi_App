import 'package:cloud_firestore/cloud_firestore.dart';

class JournalEntry {
  final String id;
  final String title;
  final String content;
  final String emotion; 
  final DateTime date;

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.emotion,
    required this.date,
  });

  factory JournalEntry.fromMap(String id, Map<String, dynamic> data) {
    return JournalEntry(
      id: id,
      title: data["title"] ?? "Untitled",
      content: data["content"] ?? "",
      emotion: data["emotion"] ?? "Not analyzed",
      date: (data["date"] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "content": content,
      "emotion": emotion,
      "date": date,
    };
  }
}
