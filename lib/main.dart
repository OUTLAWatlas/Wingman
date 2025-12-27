import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

void main() {
  runApp(const ProviderScope(child: WingmanApp()));
}

class WingmanApp extends StatelessWidget {
  const WingmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wingman',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: const Color(0xFF00FFA3),
        textTheme: ThemeData.dark().textTheme.apply(bodyColor: Colors.white),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00FFA3),
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.1),
          ),
        ),
      ),
      home: const CockpitScreen(),
    );
  }
}

class CockpitScreen extends ConsumerStatefulWidget {
  const CockpitScreen({super.key});

  @override
  ConsumerState<CockpitScreen> createState() => _CockpitScreenState();
}

class _CockpitScreenState extends ConsumerState<CockpitScreen> {
  final TextEditingController _controller = TextEditingController();
  final Color neonGreen = const Color(0xFF00FFA3);
  final Color neonBlue = const Color(0xFF33CFFF);
  final Color neonPurple = const Color(0xFF9D7DFF);
  final Color neonOrange = const Color(0xFFFFA24C);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final replyAsync = ref.watch(generationProvider);
    final isLoading = replyAsync.isLoading;
    final error = replyAsync.whenOrNull(error: (e, _) => e.toString());
    final data = replyAsync.value;

    final replies = data != null
        ? [data.safe, data.playful, data.bold]
        : error != null
            ? [
                'Generation failed: $error',
                'Generation failed: $error',
                'Generation failed: $error',
              ]
            : const [
      'SAFE response will appear here.',
      'PLAYFUL response will appear here.',
      'BOLD response will appear here.',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WINGMAN',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: _IncognitoPill(color: neonGreen),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              _buildInputField(context),
              const SizedBox(height: 12),
              _buildGenerateButton(isLoading),
              if (error != null && !isLoading) ...[
                const SizedBox(height: 12),
                _ErrorBanner(message: error),
              ],
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    _ReplyCard(
                      title: 'SAFE',
                      accent: neonBlue,
                      body: replies[0],
                      onCopy: () => _copyReply(replies[0]),
                    ),
                    _ReplyCard(
                      title: 'PLAYFUL',
                      accent: neonPurple,
                      body: replies[1],
                      onCopy: () => _copyReply(replies[1]),
                    ),
                    _ReplyCard(
                      title: 'BOLD',
                      accent: neonOrange,
                      body: replies[2],
                      onCopy: () => _copyReply(replies[2]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _buildBottomSheetButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TextField(
        controller: _controller,
        maxLines: 6,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Paste their message here...',
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
          border: InputBorder.none,
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, color: Colors.white54),
            onPressed: () {
              _controller.clear();
              ref.read(generationProvider.notifier).reset();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGenerateButton(bool isLoading) {
    final bool disabled = _controller.text.trim().isEmpty || isLoading;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: disabled
            ? null
            : () {
                FocusScope.of(context).unfocus();
                ref.read(generationProvider.notifier).generate(_controller.text, ref);
              },
        child: isLoading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text('Generating...'),
                ],
              )
            : const Text('GENERATE REPLIES'),
      ),
    );
  }

  Widget _buildBottomSheetButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: neonGreen.withValues(alpha: 0.7)),
          foregroundColor: neonGreen,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: _openBottomSheet,
        child: const Text(
          'Customize Tone & Safety',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.6),
        ),
      ),
    );
  }

  void _openBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final settings = ref.watch(settingsProvider);

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Flight Controls',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white54),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Sexual Tone', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _SegmentedControl(
                    options: const ['Off', 'Mild', 'Flirty'],
                    selected: settings.sexualTone,
                    onSelected: (value) {
                      ref.read(settingsProvider.notifier).state =
                          settings.copyWith(sexualTone: value);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Teasing Level', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _SegmentedControl(
                    options: const ['Polite', 'Playful', 'Savage'],
                    selected: settings.teasingLevel,
                    onSelected: (value) {
                      ref.read(settingsProvider.notifier).state =
                          settings.copyWith(teasingLevel: value);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Language Intensity', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _SegmentedControl(
                    options: const ['Clean', 'Suggestive'],
                    selected: settings.languageIntensity,
                    onSelected: (value) {
                      ref.read(settingsProvider.notifier).state =
                          settings.copyWith(languageIntensity: value);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Emoji Usage', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _SegmentedControl(
                    options: const ['None', 'Light', 'Expressive'],
                    selected: settings.emojiUsage,
                    onSelected: (value) {
                      ref.read(settingsProvider.notifier).state =
                          settings.copyWith(emojiUsage: value);
                    },
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Wingman never stores your data.',
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _copyReply(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.mediumImpact();
    if (!mounted || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }
}

class _ReplyCard extends StatelessWidget {
  const _ReplyCard({
    required this.title,
    required this.accent,
    required this.body,
    required this.onCopy,
  });

  final String title;
  final Color accent;
  final String body;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B1B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(fontSize: 15, color: Colors.white),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: accent.withValues(alpha: 0.8)),
                foregroundColor: accent,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: onCopy,
              child: const Text('COPY', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _IncognitoPill extends StatelessWidget {
  const _IncognitoPill({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            'INCOGNITO ACTIVE',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedControl extends StatelessWidget {
  const _SegmentedControl({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ToggleButtons(
        isSelected: options.map((o) => o == selected).toList(),
        onPressed: (index) => onSelected(options[index]),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white70,
        selectedColor: Colors.black,
        fillColor: const Color(0xFF00FFA3),
        borderColor: Colors.white24,
        selectedBorderColor: const Color(0xFF00FFA3),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        constraints: const BoxConstraints(minWidth: 82),
        children: options.map((o) => Text(o)).toList(),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
