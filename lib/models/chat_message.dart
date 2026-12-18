/// Represents a clickable helpline or doctor contact card inside an AI reply.
class CallSuggestion {
  const CallSuggestion({
    required this.title,
    required this.phoneNumber,
    required this.subtitle,
  });

  final String title;
  final String phoneNumber;
  final String subtitle;
}

/// Represents a clickable team email contact card for upgrading from Demo Mode.
class ContactSupportInfo {
  const ContactSupportInfo({
    required this.teamName,
    required this.email,
    required this.subtitle,
  });

  final String teamName;
  final String email;
  final String subtitle;
}

/// Represents a single message in the DrPro AI chatbot conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.callSuggestion,
    this.contactSupport,
    this.quickSuggestions = const <String>[],
  });

  final String id;
  final String text;
  final bool isUser;
  final String timestamp;
  final CallSuggestion? callSuggestion;
  final ContactSupportInfo? contactSupport;
  final List<String> quickSuggestions;
}
