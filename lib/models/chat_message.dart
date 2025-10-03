class ChatMessage {
  final String role;
  final String text;

  ChatMessage({required this.role, required this.text});

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      role: json['role'] ?? 'bot',
      text: json['content'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "role": role,
      "content": text,
    };
  }
}
