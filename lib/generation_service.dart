import 'dart:async' show Future;
import 'dart:io';

import 'wingman_exceptions.dart';

/// Reply bundle returned by the generator.
class ReplyModel {
  const ReplyModel({
    required this.safe,
    required this.playful,
    required this.bold,
  });

  final String safe;
  final String playful;
  final String bold;

  factory ReplyModel.fromJson(Map<String, dynamic> json) {
    return ReplyModel(
      safe: json['safe'] as String? ?? '',
      playful: json['playful'] as String? ?? '',
      bold: json['bold'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'safe': safe,
        'playful': playful,
        'bold': bold,
      };
}

class WingmanService {
  static const Map<String, String> _sexualToneMap = {
    'Off': 'Strictly platonic. No double meanings.',
    'Mild': 'Playful but subtle. Use innuendo cautiously.',
    'Flirty': 'Confident interest. Clear but charming.',
  };

  static const Map<String, String> _teasingLevelMap = {
    'Polite': 'Kind and respectful. No roasting.',
    'Playful': 'Light banter. Poke fun gently.',
    'Savage': 'High-contrast banter. Roast them hard.',
  };

  Future<ReplyModel> generateReplies({
    required String input,
    required String sexualTone,
    required String teasingLevel,
  }) async {
    final trimmed = input.trim();

    if (trimmed.isEmpty) {
      throw const InputTooShortException();
    }

    String sanitized = trimmed;
    if (sanitized.length > 500) {
      sanitized = sanitized.substring(0, 500);
      // In a real app, log a warning here.
    }

    // Safety pre-checks before any network work.
    final lower = sanitized.toLowerCase();
    if (lower.contains('hate') || lower.contains('kill')) {
      throw const SafetyException();
    }

    final toneInstruction = _sexualToneMap[sexualTone] ?? _sexualToneMap['Off']!;
    final teaseInstruction = _teasingLevelMap[teasingLevel] ?? _teasingLevelMap['Polite']!;

    final systemPrompt = [
      'SYSTEM PROMPT: Wingman V1',
      'Persona: concise, privacy-first dating copilot.',
      'Sexual Tone: $toneInstruction',
      'Teasing Level: $teaseInstruction',
      'Return JSON with keys safe, playful, bold. Keep SMS-length and human.',
      'User input: "$sanitized"',
    ].join('\n- ');
    assert(systemPrompt.isNotEmpty);

    try {
      // Simulated network call with strict timeout.
      await Future<void>.delayed(const Duration(seconds: 2)).timeout(
        const Duration(milliseconds: 2500),
        onTimeout: () => throw const TimeoutException(),
      );

      // Mock a blocked content status.
      if (lower.contains('blocked-content-simulated')) {
        throw const SafetyException();
      }

      return ReplyModel.fromJson({
        'safe': 'Reading "$sanitized" at face value. Calm, clear, and respectful reply that keeps boundaries.',
        'playful': 'For "$sanitized" add a grin and light tease; keep it warm and curious.',
        'bold': 'On "$sanitized" lean in with confident charm, a clear invite, and a wink.',
      });
    } on TimeoutException {
      rethrow;
    } on SocketException {
      throw const NetworkException();
    } on SafetyException {
      rethrow;
    } catch (_) {
      throw const NetworkException();
    }
  }
}
