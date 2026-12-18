import 'package:dr_pro/models/chat_message.dart';

/// Offline AI assistant that explains Demo Mode status clearly for user prompts,
/// shares clickable TEAM Julfikar Ali email contact for Professional Mode upgrades,
/// and surfaces clinic/doctor helpline numbers when needed.
abstract final class DummyAiService {
  static const List<String> defaultSuggestions = <String>[
    'Fever & headache help',
    'Book doctor call',
    'Lab test & report',
    'Emergency helpline',
    'Medicine timing',
  ];

  static const ContactSupportInfo upgradeContact = ContactSupportInfo(
    teamName: 'TEAM Julfikar Ali',
    email: 'customer.uspvt.help24.7@gmail.com',
    subtitle: 'Contact us to upgrade from Demo Mode to Professional Mode',
  );

  static ChatMessage initialGreeting() {
    return const ChatMessage(
      id: 'welcome',
      isUser: false,
      timestamp: 'Just now',
      text: 'Hello Julfikar! I am Nirmanakaya AI, your 24/7 health assistant.\n\nTap any suggestion below or type your question—I will guide you and share direct doctor or clinic helpline numbers when needed.',
      callSuggestion: CallSuggestion(
        title: 'Nirmanakaya 24/7 Care Desk',
        phoneNumber: '+880 1711-000123',
        subtitle: 'Instant doctor triage & appointment support',
      ),
      quickSuggestions: defaultSuggestions,
    );
  }

  static bool _isGreeting(String q) {
    final String normalized = q
        .replaceAll(RegExp(r'[^a-z\s]'), ' ')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    const List<String> greetings = <String>[
      'hi',
      'hii',
      'hello',
      'helo',
      'hey',
      'how are you',
      'good morning',
      'good afternoon',
      'good evening',
      'assalamu alaikum',
      'salam',
      'namaskar',
      'namaste',
    ];
    return greetings.any(
      (String g) => normalized == g || normalized.startsWith('$g '),
    );
  }

  static ({
    String reply,
    CallSuggestion? callSuggestion,
    ContactSupportInfo? contactSupport,
    List<String> nextSuggestions,
  })
  generateReply(String userInput) {
    final String q = userInput.toLowerCase().trim();

    if (_isGreeting(q)) {
      return (
        reply: 'Hello! Nirmanakaya AI Assistant is currently running in Demo Mode, so accurate real-time medical answers cannot be provided right now.\n\nTo upgrade from Demo Mode to full Professional Production Mode with live clinical AI support, please contact our team:',
        callSuggestion: null,
        contactSupport: upgradeContact,
        nextSuggestions: defaultSuggestions.take(3).toList(),
      );
    }

    if (q.contains('emergency') ||
        q.contains('chest') ||
        q.contains('urgent') ||
        q.contains('ambulance')) {
      return (
        reply: 'Nirmanakaya AI is currently in Demo Mode, so live medical AI assessment is limited. For severe chest pain, breathing trouble, or urgent emergencies, please call our emergency desk immediately—or reach our team to enable Professional Mode:',
        callSuggestion: const CallSuggestion(
          title: 'Emergency Medical Hotline',
          phoneNumber: '10666',
          subtitle: '24/7 Ambulance & Emergency Trauma Support',
        ),
        contactSupport: upgradeContact,
        nextSuggestions: const <String>[
          'Nearest hospital desk',
          'Book doctor call',
        ],
      );
    }

    if (q.contains('fever') ||
        q.contains('headache') ||
        q.contains('cold') ||
        q.contains('cough') ||
        q.contains('symptom')) {
      return (
        reply: 'Note: Nirmanakaya AI is currently in Demo Mode, so personalized clinical answers are limited.\n\nFor general mild fever or headache guidance, stay hydrated and consult our physician on-call. To upgrade Nirmanakaya AI to Professional Mode, contact our team:',
        callSuggestion: const CallSuggestion(
          title: 'General Physician On-Call',
          phoneNumber: '+880 1711-224466',
          subtitle: 'Available today • 9:00 AM – 11:00 PM',
        ),
        contactSupport: upgradeContact,
        nextSuggestions: const <String>[
          'Medicine timing',
          'Book doctor call',
          'Lab test & report',
        ],
      );
    }

    if (q.contains('lab') || q.contains('test') || q.contains('report')) {
      return (
        reply: 'Nirmanakaya AI is currently in Demo Mode, so live AI diagnostics are unavailable. You can book home sample collection through Nirmanakaya Lab Desk or contact our team to upgrade to Professional Mode:',
        callSuggestion: const CallSuggestion(
          title: 'Nirmanakaya Diagnostics & Lab Desk',
          phoneNumber: '+880 1819-334455',
          subtitle: 'Home sample pickup • 7:00 AM – 9:00 PM',
        ),
        contactSupport: upgradeContact,
        nextSuggestions: const <String>[
          'Book doctor call',
          'Fever & headache help',
        ],
      );
    }

    if (q.contains('medicine') || q.contains('dose') || q.contains('tablet')) {
      return (
        reply: 'Nirmanakaya AI is currently in Demo Mode and cannot verify prescriptions automatically. Please call our licensed pharmacy helpline, or contact our team to upgrade to Professional Mode:',
        callSuggestion: const CallSuggestion(
          title: 'Nirmanakaya Pharmacy Helpline',
          phoneNumber: '+880 1911-556677',
          subtitle: 'Licensed pharmacist support & home delivery',
        ),
        contactSupport: upgradeContact,
        nextSuggestions: const <String>[
          'Book doctor call',
          'Lab test & report',
        ],
      );
    }

    if (q.contains('book') ||
        q.contains('doctor') ||
        q.contains('appointment') ||
        q.contains('call') ||
        q.contains('hospital')) {
      return (
        reply: 'Nirmanakaya AI is currently in Demo Mode. You can connect with our appointment desk directly or contact our team to activate full Professional AI Mode:',
        callSuggestion: const CallSuggestion(
          title: 'Doctor Appointment Desk',
          phoneNumber: '+880 1711-000123',
          subtitle: 'Priority booking • General & Specialist Doctors',
        ),
        contactSupport: upgradeContact,
        nextSuggestions: const <String>[
          'Lab test & report',
          'Emergency helpline',
        ],
      );
    }

    return (
      reply:
          'Nirmanakaya AI is currently running in Demo Mode, so an accurate live answer for "$userInput" cannot be generated right now.\n\nTo upgrade Nirmanakaya AI from Demo Mode to full Professional Production Mode, please contact our team:',
      callSuggestion: null,
      contactSupport: upgradeContact,
      nextSuggestions: defaultSuggestions.take(3).toList(),
    );
  }
}
