import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:dr_pro/theme/app_colors.dart';

/// Opens a voice-search bottom sheet powered by [SpeechToText] and returns
/// the recognized search text (or null if cancelled).
Future<String?> showVoiceSearchSheet(
  BuildContext context, {
  List<String> quickPrompts = const <String>[
    'General Physician',
    'Cardiologist',
    'Kolkata',
    'Barasat',
  ],
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext sheetContext) {
      return _VoiceSearchSheet(quickPrompts: quickPrompts);
    },
  );
}

class _VoiceSearchSheet extends StatefulWidget {
  const _VoiceSearchSheet({required this.quickPrompts});

  final List<String> quickPrompts;

  @override
  State<_VoiceSearchSheet> createState() => _VoiceSearchSheetState();
}

class _VoiceSearchSheetState extends State<_VoiceSearchSheet> {
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  bool _speechUnavailable = false;
  String _recognizedWords = '';

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  Future<void> _startListening() async {
    try {
      final bool available = await _speech.initialize(
        onStatus: (String status) {
          if (!mounted) {
            return;
          }
          if (status == 'done' || status == 'notListening') {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) {
            setState(() {
              _isListening = false;
              _speechUnavailable = true;
            });
          }
        },
      );

      if (!mounted) {
        return;
      }

      if (!available) {
        setState(() {
          _isListening = false;
          _speechUnavailable = true;
        });
        return;
      }

      setState(() {
        _isListening = true;
        _speechUnavailable = false;
      });

      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          if (!mounted) {
            return;
          }
          setState(() {
            _recognizedWords = result.recognizedWords;
          });
          if (result.finalResult && _recognizedWords.trim().isNotEmpty) {
            Navigator.of(context).pop(_recognizedWords.trim());
          }
        },
      );
    } on MissingPluginException {
      if (mounted) {
        setState(() {
          _isListening = false;
          _speechUnavailable = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _speechUnavailable = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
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
            const SizedBox(height: 18),
            GestureDetector(
              onTap: _isListening ? null : _startListening,
              child: CircleAvatar(
                radius: 34,
                backgroundColor: _isListening
                    ? AppColors.primaryEmerald
                    : AppColors.lightMint,
                child: Icon(
                  _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                  size: 32,
                  color: _isListening ? Colors.white : AppColors.primaryEmerald,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _isListening
                  ? 'Listening...'
                  : _speechUnavailable
                  ? 'Microphone unavailable on this device'
                  : 'Tap mic to speak again',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _recognizedWords.isNotEmpty
                  ? '"$_recognizedWords"'
                  : 'Try saying a doctor name, specialty, or hospital',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: widget.quickPrompts.map((String q) {
                return ActionChip(
                  label: Text(q),
                  backgroundColor: AppColors.lightMint,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryEmerald,
                  ),
                  onPressed: () => Navigator.of(context).pop(q),
                );
              }).toList(),
            ),
            if (_recognizedWords.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(_recognizedWords.trim()),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryEmerald,
                  ),
                  child: const Text('Use Voice Query'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
