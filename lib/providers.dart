import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'generation_service.dart';
import 'wingman_exceptions.dart';

class WingmanSettings {
  const WingmanSettings({
    required this.sexualTone,
    required this.teasingLevel,
    required this.languageIntensity,
    required this.emojiUsage,
  });

  final String sexualTone;
  final String teasingLevel;
  final String languageIntensity;
  final String emojiUsage;

  WingmanSettings copyWith({
    String? sexualTone,
    String? teasingLevel,
    String? languageIntensity,
    String? emojiUsage,
  }) {
    return WingmanSettings(
      sexualTone: sexualTone ?? this.sexualTone,
      teasingLevel: teasingLevel ?? this.teasingLevel,
      languageIntensity: languageIntensity ?? this.languageIntensity,
      emojiUsage: emojiUsage ?? this.emojiUsage,
    );
  }
}

final settingsProvider = StateProvider<WingmanSettings>((ref) {
  return const WingmanSettings(
    sexualTone: 'Off',
    teasingLevel: 'Polite',
    languageIntensity: 'Clean',
    emojiUsage: 'Light',
  );
});

final wingmanServiceProvider = Provider<WingmanService>((ref) {
  return WingmanService();
});

class GenerationNotifier extends StateNotifier<AsyncValue<ReplyModel?>> {
  GenerationNotifier(this._service) : super(const AsyncValue.data(null));

  final WingmanService _service;

  Future<void> generate(String input, WidgetRef ref) async {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      state = const AsyncValue.data(null);
      return;
    }

    final settings = ref.read(settingsProvider);

    // Input too short should short-circuit without showing a loading state.
    try {
      if (trimmed.isEmpty) {
        throw const InputTooShortException();
      }
    } on InputTooShortException catch (e) {
      state = AsyncValue.error(e, StackTrace.empty);
      return;
    }

    state = const AsyncValue.loading();

    try {
      final reply = await _service.generateReplies(
        input: trimmed,
        sexualTone: settings.sexualTone,
        teasingLevel: settings.teasingLevel,
        languageIntensity: settings.languageIntensity,
        emojiUsage: settings.emojiUsage,
      );
      state = AsyncValue.data(reply);
    } on WingmanException catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    } catch (error, stackTrace) {
      state = AsyncValue.error(const UnexpectedException(), stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final generationProvider = StateNotifierProvider<GenerationNotifier, AsyncValue<ReplyModel?>>((ref) {
  final service = ref.watch(wingmanServiceProvider);
  return GenerationNotifier(service);
});
