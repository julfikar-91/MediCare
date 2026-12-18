import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:dr_pro/data/dummy_ai_service.dart';
import 'package:dr_pro/models/chat_message.dart';
import 'package:dr_pro/theme/app_colors.dart';

typedef AiVoiceListenHandler = Future<void> Function({
  required ValueChanged<String> onTranscript,
  required VoidCallback onCompleted,
  required VoidCallback onUnavailable,
});

/// Polished AI healthcare assistant screen matching the DrPro reference UI,
/// featuring auto-help suggestions, clickable helpline cards, inline voice input,
/// and toggleable automatic text-to-speech playback for AI answers.
class AiChatPage extends StatefulWidget {
  const AiChatPage({
    super.key,
    this.initialPrompt,
    this.voiceListenOverride,
    this.ttsSpeakOverride,
    this.ttsStopOverride,
    this.emailLaunchOverride,
  });

  final String? initialPrompt;
  final AiVoiceListenHandler? voiceListenOverride;
  final ValueChanged<String>? ttsSpeakOverride;
  final VoidCallback? ttsStopOverride;
  final ValueChanged<Uri>? emailLaunchOverride;

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _tts = FlutterTts();
  final List<ChatMessage> _messages = <ChatMessage>[
    DummyAiService.initialGreeting(),
  ];

  bool _isTyping = false;
  bool _autoSpeakEnabled = true;
  bool _isSpeaking = false;
  int _counter = 1;

  @override
  void initState() {
    super.initState();
    _initTts();
    final String? prompt = widget.initialPrompt?.trim();
    if (prompt != null && prompt.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendMessage(prompt);
      });
    }
  }

  Future<void> _initTts() async {
    if (widget.ttsSpeakOverride != null) {
      return;
    }
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);
      await _tts.setPitch(1.0);
      _tts.setCompletionHandler(() {
        if (mounted) {
          setState(() => _isSpeaking = false);
        }
      });
      _tts.setCancelHandler(() {
        if (mounted) {
          setState(() => _isSpeaking = false);
        }
      });
    } catch (_) {
      // Headless/test environments without native TTS safely ignore init errors.
    }
  }

  Future<void> _speakReply(String text) async {
    if (!_autoSpeakEnabled || text.trim().isEmpty) {
      return;
    }
    if (widget.ttsSpeakOverride != null) {
      setState(() => _isSpeaking = true);
      widget.ttsSpeakOverride!(text);
      return;
    }
    try {
      await _tts.stop();
      if (mounted) {
        setState(() => _isSpeaking = true);
      }
      await _tts.speak(text);
    } catch (_) {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    }
  }

  Future<void> _stopSpeaking() async {
    if (mounted && _isSpeaking) {
      setState(() => _isSpeaking = false);
    }
    if (widget.ttsStopOverride != null) {
      widget.ttsStopOverride!();
      return;
    }
    try {
      await _tts.stop();
    } catch (_) {
      // Safe no-op when native TTS is unavailable.
    }
  }

  Future<void> _toggleAutoSpeak() async {
    HapticFeedback.selectionClick();
    final bool next = !_autoSpeakEnabled;
    setState(() {
      _autoSpeakEnabled = next;
    });
    if (!next) {
      await _stopSpeaking();
      _showFeedback('Auto-read answers turned off');
    } else {
      _showFeedback('Auto-read answers turned on');
    }
  }

  @override
  void dispose() {
    if (widget.ttsStopOverride == null) {
      try {
        _tts.stop();
      } catch (_) {}
    }
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showFeedback(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryEmerald,
        ),
      );
  }

  Future<void> _sendMessage(String rawText) async {
    final String text = rawText.trim();
    if (text.isEmpty || _isTyping) {
      return;
    }

    _messageController.clear();
    setState(() {
      _messages.add(
        ChatMessage(
          id: 'user_${_counter++}',
          text: text,
          isUser: true,
          timestamp: _formattedTime(),
        ),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) {
      return;
    }

    final result = DummyAiService.generateReply(text);
    setState(() {
      _isTyping = false;
      _messages.add(
        ChatMessage(
          id: 'ai_${_counter++}',
          text: result.reply,
          isUser: false,
          timestamp: _formattedTime(),
          callSuggestion: result.callSuggestion,
          contactSupport: result.contactSupport,
          quickSuggestions: result.nextSuggestions,
        ),
      );
    });
    _scrollToBottom();
    await _speakReply(result.reply);
  }

  String _formattedTime() {
    final TimeOfDay now = TimeOfDay.now();
    final String hour = now.hourOfPeriod == 0 ? '12' : '${now.hourOfPeriod}';
    final String minute = now.minute.toString().padLeft(2, '0');
    final String period = now.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _handleEmailTap(ContactSupportInfo contact) async {
    final Uri mailUri = Uri(
      scheme: 'mailto',
      path: contact.email,
      queryParameters: const <String, String>{
        'subject': 'Upgrade Nirmanakaya AI from Demo Mode to Professional Mode',
      },
    );

    if (widget.emailLaunchOverride != null) {
      widget.emailLaunchOverride!(mailUri);
      return;
    }

    try {
      final bool launched = await launchUrl(
        mailUri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        return;
      }
    } catch (_) {
      // Fall back to clipboard if no mail app is registered on device.
    }

    await Clipboard.setData(ClipboardData(text: contact.email));
    _showFeedback('Email copied: ${contact.email}');
  }

  Future<void> _handleCallTap(CallSuggestion call) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.lightMint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.call_rounded,
                    color: AppColors.primaryEmerald,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  call.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  call.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.creamBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    call.phoneNumber,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: call.phoneNumber),
                          );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          _showFeedback('Copied ${call.phoneNumber}');
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy Number'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryEmerald,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _showFeedback(
                            'Connecting call to ${call.phoneNumber}...',
                          );
                        },
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: const Text('Call Now'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryEmerald,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: _AiWaveBackdrop()),
          SafeArea(
            child: Column(
              children: <Widget>[
                _AiTopHeader(
                  autoSpeakEnabled: _autoSpeakEnabled,
                  isSpeaking: _isSpeaking,
                  onToggleAutoSpeak: _toggleAutoSpeak,
                  onBack: () => Navigator.of(context).pop(),
                  onCallTap: () => _handleCallTap(
                    const CallSuggestion(
                      title: 'Nirmanakaya 24/7 Care Desk',
                      phoneNumber: '+880 1711-000123',
                      subtitle: 'Direct clinic & doctor helpline',
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (BuildContext context, int index) {
                      if (_isTyping && index == _messages.length) {
                        return const _TypingBubble();
                      }

                      final ChatMessage message = _messages[index];
                      final bool isLatest = index == _messages.length - 1;
                      return _ChatBubble(
                        message: message,
                        showSuggestions:
                            !message.isUser && isLatest && !_isTyping,
                        onSuggestionTap: _sendMessage,
                        onCallTap: _handleCallTap,
                        onEmailTap: _handleEmailTap,
                      );
                    },
                  ),
                ),
                _ChatComposer(
                  controller: _messageController,
                  isSending: _isTyping,
                  voiceListenOverride: widget.voiceListenOverride,
                  onVoiceUnavailable: () => _showFeedback(
                    'Microphone permission is needed for voice input',
                  ),
                  onSend: () => _sendMessage(_messageController.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AiWaveBackdrop extends StatelessWidget {
  const _AiWaveBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFF7FAFF),
            Color(0xFFFFFFFF),
            Color(0xFFF2F7FF),
          ],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: CustomPaint(painter: _BottomWavePainter())),
          Positioned(
            right: 22,
            bottom: 138,
            child: Icon(
              Icons.add_rounded,
              size: 46,
              color: const Color(0xFF93C5FD).withValues(alpha: 0.35),
            ),
          ),
          Positioned(
            right: 68,
            bottom: 112,
            child: Icon(
              Icons.add_rounded,
              size: 26,
              color: const Color(0xFF93C5FD).withValues(alpha: 0.30),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint upperWave = Paint()
      ..color = const Color(0xFFEAF2FE).withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    final Path path1 = Path()
      ..moveTo(0, size.height * 0.78)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.74,
        size.width * 0.55,
        size.height * 0.84,
        size.width,
        size.height * 0.77,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path1, upperWave);

    final Paint lowerWave = Paint()
      ..color = const Color(0xFFDBEAFE).withValues(alpha: 0.60)
      ..style = PaintingStyle.fill;

    final Path path2 = Path()
      ..moveTo(0, size.height * 0.85)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.81,
        size.width * 0.68,
        size.height * 0.89,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path2, lowerWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AiTopHeader extends StatelessWidget {
  const _AiTopHeader({
    required this.autoSpeakEnabled,
    required this.isSpeaking,
    required this.onToggleAutoSpeak,
    required this.onBack,
    required this.onCallTap,
  });

  final bool autoSpeakEnabled;
  final bool isSpeaking;
  final VoidCallback onToggleAutoSpeak;
  final VoidCallback onBack;
  final VoidCallback onCallTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: AppColors.darkText,
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD6E5FD)),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 21,
              color: AppColors.primaryEmerald,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Nirmanakaya AI Assistant',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: AppColors.darkText,
                  ),
                ),
                SizedBox(height: 1),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: AppColors.primaryEmerald,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Online • Auto Help & Helpline',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: autoSpeakEnabled
                  ? AppColors.lightMint
                  : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
              border: Border.all(
                color: isSpeaking && autoSpeakEnabled
                    ? AppColors.successGreen
                    : (autoSpeakEnabled
                          ? const Color(0xFFD6E5FD)
                          : AppColors.border),
              ),
            ),
            child: IconButton(
              onPressed: onToggleAutoSpeak,
              padding: EdgeInsets.zero,
              tooltip: autoSpeakEnabled
                  ? 'Auto-read answers: On'
                  : 'Auto-read answers: Off',
              icon: Icon(
                autoSpeakEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                size: 19,
                color: autoSpeakEnabled
                    ? (isSpeaking
                          ? AppColors.successGreen
                          : AppColors.primaryEmerald)
                    : AppColors.secondaryText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.lightMint,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: onCallTap,
              padding: EdgeInsets.zero,
              tooltip: 'Call Clinic Helpline',
              icon: const Icon(
                Icons.call_rounded,
                size: 19,
                color: AppColors.primaryEmerald,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.showSuggestions,
    required this.onSuggestionTap,
    required this.onCallTap,
    required this.onEmailTap,
  });

  final ChatMessage message;
  final bool showSuggestions;
  final ValueChanged<String> onSuggestionTap;
  final ValueChanged<CallSuggestion> onCallTap;
  final ValueChanged<ContactSupportInfo> onEmailTap;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: const BoxDecoration(
            color: AppColors.primaryEmerald,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Color(0x1F0866E8),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                message.text,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message.timestamp,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x120866E8),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: <Widget>[
                Positioned(
                  right: -24,
                  top: -24,
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.lightMint.withValues(alpha: 0.55),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 68,
                  child: Icon(
                    Icons.add_rounded,
                    size: 40,
                    color: const Color(0xFF93C5FD).withValues(alpha: 0.38),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: AppColors.primaryEmerald,
                          ),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'Nirmanakaya AI',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryEmerald,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F7FC),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 12,
                                  color: AppColors.secondaryText,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  message.timestamp,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message.text,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.48,
                          color: AppColors.darkText,
                        ),
                      ),
                      if (message.contactSupport != null) ...<Widget>[
                        const SizedBox(height: 14),
                        _ContactEmailCard(
                          contact: message.contactSupport!,
                          onEmailTap: () => onEmailTap(message.contactSupport!),
                        ),
                      ],
                      if (message.callSuggestion != null) ...<Widget>[
                        const SizedBox(height: 12),
                        _CallNumberCard(
                          call: message.callSuggestion!,
                          onCallTap: () => onCallTap(message.callSuggestion!),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showSuggestions &&
              message.quickSuggestions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: message.quickSuggestions.map((String label) {
                return _SuggestionPillButton(
                  label: label,
                  icon: _iconForSuggestion(label),
                  onTap: () => onSuggestionTap(label),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconForSuggestion(String label) {
    final String lower = label.toLowerCase();
    if (lower.contains('lab') || lower.contains('report')) {
      return Icons.science_rounded;
    }
    if (lower.contains('emergency') || lower.contains('helpline')) {
      return Icons.headset_mic_rounded;
    }
    if (lower.contains('medicine') || lower.contains('timing')) {
      return Icons.access_time_rounded;
    }
    return Icons.bolt_rounded;
  }
}

class _SuggestionPillButton extends StatelessWidget {
  const _SuggestionPillButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x0A101B33),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.lightMint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 15, color: AppColors.primaryEmerald),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallNumberCard extends StatelessWidget {
  const _CallNumberCard({required this.call, required this.onCallTap});

  final CallSuggestion call;
  final VoidCallback onCallTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE8FC)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primaryEmerald,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Color(0x280866E8),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.phone_in_talk_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  call.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  call.phoneNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryEmerald,
                  ),
                ),
                Text(
                  call.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onCallTap,
            icon: const Icon(Icons.call_rounded, size: 15),
            label: const Text('Call'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryEmerald,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactEmailCard extends StatelessWidget {
  const _ContactEmailCard({required this.contact, required this.onEmailTap});

  final ContactSupportInfo contact;
  final VoidCallback onEmailTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onEmailTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFD6E5FD)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD6E5FD)),
              ),
              child: const Icon(
                Icons.mail_rounded,
                color: AppColors.primaryEmerald,
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    contact.teamName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    contact.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryEmerald,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primaryEmerald,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    contact.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: onEmailTap,
              icon: const Icon(Icons.open_in_new_rounded, size: 14),
              label: const Text('Email'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkText,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryEmerald,
              ),
            ),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                'Nirmanakaya AI is checking...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatComposer extends StatefulWidget {
  const _ChatComposer({
    required this.controller,
    required this.isSending,
    required this.onVoiceUnavailable,
    required this.onSend,
    this.voiceListenOverride,
  });

  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onVoiceUnavailable;
  final VoidCallback onSend;
  final AiVoiceListenHandler? voiceListenOverride;

  @override
  State<_ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<_ChatComposer>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.24).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    HapticFeedback.selectionClick();
    if (_isListening) {
      await _stopListening();
      return;
    }

    setState(() => _isListening = true);
    _pulseController.repeat(reverse: true);

    if (widget.voiceListenOverride != null) {
      await widget.voiceListenOverride!(
        onTranscript: (String words) {
          if (!mounted || !_isListening) {
            return;
          }
          final String trimmed = words.trim();
          if (trimmed.isNotEmpty) {
            widget.controller.value = TextEditingValue(
              text: trimmed,
              selection: TextSelection.collapsed(offset: trimmed.length),
            );
          }
        },
        onCompleted: () {
          if (mounted) {
            _stopListening(stopEngine: false);
          }
        },
        onUnavailable: () {
          if (mounted) {
            _stopListening(stopEngine: false);
            widget.onVoiceUnavailable();
          }
        },
      );
      return;
    }

    try {
      final bool available = await _speech.initialize(
        onStatus: (String status) {
          if (!mounted) {
            return;
          }
          if (status == 'done' || status == 'notListening') {
            _stopListening(stopEngine: false);
          }
        },
        onError: (_) {
          if (mounted) {
            _stopListening(stopEngine: false);
          }
        },
      );

      if (!mounted || !_isListening) {
        return;
      }

      if (!available) {
        await _stopListening(stopEngine: false);
        widget.onVoiceUnavailable();
        return;
      }

      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          if (!mounted) {
            return;
          }
          final String words = result.recognizedWords.trim();
          if (words.isNotEmpty) {
            widget.controller.value = TextEditingValue(
              text: words,
              selection: TextSelection.collapsed(offset: words.length),
            );
          }
          if (result.finalResult) {
            _stopListening(stopEngine: false);
          }
        },
        listenOptions: SpeechListenOptions(partialResults: true),
      );
    } catch (_) {
      if (mounted) {
        await _stopListening(stopEngine: false);
        widget.onVoiceUnavailable();
      }
    }
  }

  Future<void> _stopListening({bool stopEngine = true}) async {
    _pulseController.stop();
    _pulseController.reset();
    if (mounted && _isListening) {
      setState(() => _isListening = false);
    }
    if (stopEngine) {
      try {
        await _speech.stop();
      } catch (_) {
        // Safe no-op when speech engine is inactive.
      }
    }
  }

  Future<void> _handleSend() async {
    if (_isListening) {
      await _stopListening();
    }
    widget.onSend();
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = _isListening
        ? const Color(0xFF16A36A)
        : AppColors.primaryEmerald;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: _isListening
                    ? const Color(0xFFF0FDF4)
                    : AppColors.cardBackground,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: _isListening ? activeColor : AppColors.border,
                  width: _isListening ? 1.5 : 1.0,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: _isListening
                        ? const Color(0x2216A36A)
                        : const Color(0x0F101B33),
                    blurRadius: _isListening ? 16 : 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: widget.controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSend(),
                style: const TextStyle(fontSize: 14, color: AppColors.darkText),
                decoration: InputDecoration(
                  hintText: _isListening
                      ? 'Listening... Speak now'
                      : 'Ask symptoms, medicines, or helpline...',
                  hintStyle: TextStyle(
                    fontSize: 13.5,
                    fontWeight: _isListening
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: _isListening ? activeColor : AppColors.secondaryText,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 19,
                    color: activeColor,
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggleListening,
                      child: Tooltip(
                        message: _isListening
                            ? 'Stop voice input'
                            : 'Voice input',
                        child: SizedBox(
                          width: 38,
                          height: 38,
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              if (_isListening)
                                ScaleTransition(
                                  scale: _pulseScale,
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: activeColor.withValues(
                                        alpha: 0.22,
                                      ),
                                    ),
                                  ),
                                ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _isListening
                                      ? activeColor
                                      : AppColors.lightMint,
                                ),
                                child: Icon(
                                  _isListening
                                      ? Icons.mic_rounded
                                      : Icons.mic_none_rounded,
                                  size: 18,
                                  color: _isListening
                                      ? Colors.white
                                      : AppColors.primaryEmerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Color(0x2E0866E8),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: IconButton.filled(
              onPressed: widget.isSending ? null : _handleSend,
              tooltip: 'Send message',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryEmerald,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.border,
              ),
              icon: const Icon(Icons.send_rounded, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
