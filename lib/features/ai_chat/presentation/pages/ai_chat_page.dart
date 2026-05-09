import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lutheran/core/services/ai_service.dart';
import 'package:lutheran/features/settings/presentation/providers/settings_provider.dart';
import 'package:lutheran/core/theme/app_colors.dart';

class AiChatPage extends StatefulWidget {
  final String? initialPrompt;
  const AiChatPage({super.key, this.initialPrompt});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<AiMessage> _messages = [];
  bool _loading = false;
  bool _initialized = false;

  static const _maroon = AppColors.maroon;
  static const _gold   = AppColors.accent;

  late bool _isEn;

  List<_QuickPrompt> get _quickPrompts => _isEn
      ? const [
          _QuickPrompt('📖', 'Explain John 3:16',
              'Explain John 3:16 in simple words'),
          _QuickPrompt(
              '🙏', 'Morning prayer', 'Write me a short morning prayer'),
          _QuickPrompt('✝️', 'What is the Gospel?',
              'What is the Gospel in Lutheran theology?'),
          _QuickPrompt('📅', 'Current season',
              'What is the current liturgical season and what does it mean?'),
          _QuickPrompt('❤️', 'I feel lost',
              'I am feeling lost and discouraged. Can you offer some comfort from Scripture?'),
          _QuickPrompt('📚', 'The Catechism',
              "Summarise the main points of Luther's Small Catechism"),
        ]
      : const [
          _QuickPrompt('📖', 'Sobanura Yohana 3:16',
              'Sobanura Yohana 3:16 mu magambo yoroshye'),
          _QuickPrompt('🙏', 'Isengesho ryo mu gitondo',
              'Nyandikire isengesho ridafite uburebure ryo mu gitondo'),
          _QuickPrompt('✝️', 'Inkuru Nziza ni iki?',
              "Inkuru Nziza ni iki mu teolojiya y'Abaluteri?"),
          _QuickPrompt('📅', "Igihe cy'itorero",
              'Ni igihe ki cy\'itorero ubu kandi gisobanura iki?'),
          _QuickPrompt('❤️', 'Niyobewe',
              "Niyobewe kandi sinaruhuka. Mbwira ijambo ry'agahoza ry'Imana."),
          _QuickPrompt('📚', 'Inkoranyamagambo',
              "Sobanura intumwa nyamukuru z'Inkoranyamagambo nto ya Luteri"),
        ];

  @override
  void initState() {
    super.initState();
    final settings = Get.find<SettingsProvider>();
    _isEn = settings.language.value == 'en';
    AiService.init(settings.language.value);
    _initialized = true;
    // If opened via a suggestion chip, send the prompt automatically
    if (widget.initialPrompt != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _input.text = widget.initialPrompt!;
        _send();
      });
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? quickText]) async {
    final text = quickText ?? _input.text.trim();
    if (text.isEmpty || _loading) return;

    _input.clear();
    setState(() {
      _messages.add(AiMessage(text: text, isUser: true));
      _loading = true;
    });
    _scrollToBottom();

    final reply = await AiService.send(text);

    if (!mounted) return;
    setState(() {
      _messages.add(AiMessage(text: reply, isUser: false));
      _loading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    final settings = Get.find<SettingsProvider>();
    AiService.resetChat(settings.language.value);
    setState(() => _messages.clear());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0E0B14) : const Color(0xFFFAF7F2);
    final inputBg = isDark ? const Color(0xFF1E1924) : Colors.white;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: _maroon,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20), width: 1),
              ),
              child:
                  const Icon(Icons.auto_awesome_rounded, color: _gold, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEn ? 'AI Spiritual Guide' : 'Umufasha — AI',
                  style: GoogleFonts.cinzel(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isEn
                          ? 'Lutheran Church of Rwanda'
                          : 'Itorero ry\'Abaluteri mu Rwanda',
                      style: GoogleFonts.lato(
                        fontSize: 10,
                        color: Colors.white60,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, size: 20),
              tooltip: _isEn ? 'Clear conversation' : 'Siba ikiganiro',
              onPressed: () => _showClearDialog(context),
            ),
        ],
      ),
      body: Column(
        children: [
          if (!AiService.isConfigured) _ApiKeyBanner(isEn: _isEn),

          Expanded(
            child: !_initialized
                ? const Center(
                    child: CircularProgressIndicator(color: _maroon))
                : _messages.isEmpty
                    ? _WelcomeView(
                        isEn: _isEn,
                        prompts: _quickPrompts,
                        onPrompt: (p) => _send(p.message),
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        itemCount: _messages.length + (_loading ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (_loading && i == _messages.length) {
                            return const _TypingBubble();
                          }
                          return _MessageBubble(
                            message: _messages[i],
                            isDark: isDark,
                          );
                        },
                      ),
          ),

          // Input bar
          Container(
            decoration: BoxDecoration(
              color: inputBg,
              border: Border(top: BorderSide(color: borderColor)),
            ),
            padding: EdgeInsets.fromLTRB(
                12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2A2535)
                          : const Color(0xFFF4F1EC),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark
                            ? Colors.white10
                            : const Color(0xFFE8E2D8),
                      ),
                    ),
                    child: TextField(
                      controller: _input,
                      maxLines: 4,
                      minLines: 1,
                      textInputAction: TextInputAction.newline,
                      style: GoogleFonts.lato(
                        fontSize: 15,
                        color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                      ),
                      decoration: InputDecoration(
                        hintText: _isEn
                            ? 'Ask about the Bible, prayer, liturgy…'
                            : 'Baza ku Bibliya, isengesho, amateraniro…',
                        hintStyle: GoogleFonts.lato(
                          fontSize: 14,
                          color:
                              isDark ? Colors.white38 : Colors.grey.shade400,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _loading ? null : _send,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: _loading ? Colors.grey.shade400 : _maroon,
                      shape: BoxShape.circle,
                      boxShadow: _loading
                          ? []
                          : [
                              BoxShadow(
                                color: _maroon.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                    ),
                    child: Icon(
                      _loading
                          ? Icons.hourglass_top_rounded
                          : Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



  Future<void> _showClearDialog(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          _isEn ? 'Clear conversation?' : 'Siba ikiganiro?',
          style: GoogleFonts.cinzel(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Text(
          _isEn
              ? 'All messages will be deleted from memory. This cannot be undone.'
              : 'Ubutumwa bwose buzasibwa mu mateka. Ntibishobora gusubizwa.',
          style: GoogleFonts.lato(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_isEn ? 'Cancel' : 'Reka',
                style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_isEn ? 'Clear' : 'Siba',
                style: const TextStyle(color: Color(0xFF4A1028))),
          ),
        ],
      ),
    );
    if (confirm == true) _clearChat();
  }
}

// ─── Welcome / empty state ────────────────────────────────────────────────────

class _WelcomeView extends StatelessWidget {
  final bool isEn;
  final List<_QuickPrompt> prompts;
  final ValueChanged<_QuickPrompt> onPrompt;
  const _WelcomeView(
      {required this.isEn, required this.prompts, required this.onPrompt});

  static const _maroon = Color(0xFF4A1028);
  static const _gold = Color(0xFFC9A84C);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final textSecondary = isDark ? Colors.white60 : const Color(0xFF5A5760);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      child: Column(
        children: [
          // Hero
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _maroon.withValues(alpha: isDark ? 0.40 : 0.12),
                  _maroon.withValues(alpha: isDark ? 0.20 : 0.06),
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                  color: _maroon.withValues(alpha: 0.25), width: 1.5),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: _maroon, size: 34),
          ),
          const SizedBox(height: 16),
          Text(
            isEn ? 'AI Spiritual Guide' : 'Umufasha — AI',
            style: GoogleFonts.cinzel(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 20, height: 2, color: _gold),
              const SizedBox(width: 6),
              Text(
                'Lutheran Church of Rwanda',
                style: GoogleFonts.lato(
                  fontSize: 11,
                  color: _gold,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(width: 6),
              Container(width: 20, height: 2, color: _gold),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isEn
                ? 'Ask about the Bible, prayer, Lutheran theology,\nor find comfort through Scripture.'
                : 'Baza ku Bibliya, isengesho, teolojiya y\'Abaluteri,\ncyangwa shakisha agahoza mu Ibyanditswe.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              fontSize: 14,
              color: textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 28),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              isEn ? 'Try asking:' : 'Gerageza kubaza:',
              style: GoogleFonts.lato(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: textSecondary,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: prompts
                .map((p) => _QuickChip(
                      prompt: p,
                      onTap: () => onPrompt(p),
                      isDark: isDark,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Quick prompt chip ────────────────────────────────────────────────────────

class _QuickChip extends StatelessWidget {
  final _QuickPrompt prompt;
  final VoidCallback onTap;
  final bool isDark;
  const _QuickChip(
      {required this.prompt, required this.onTap, required this.isDark});

  static const _maroon = Color(0xFF4A1028);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1924) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? _maroon.withValues(alpha: 0.30)
                : _maroon.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(prompt.emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 8),
            Text(
              prompt.label,
              style: GoogleFonts.lato(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Message bubble ───────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final AiMessage message;
  final bool isDark;
  const _MessageBubble({required this.message, required this.isDark});

  static const _maroon = Color(0xFF4A1028);

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final bubbleBg = isUser
        ? _maroon
        : (isDark ? const Color(0xFF1E1924) : Colors.white);
    final textColor =
        isUser ? Colors.white : (isDark ? Colors.white : const Color(0xFF1A1A1A));
    final borderColor = isUser
        ? Colors.transparent
        : (isDark ? Colors.white10 : Colors.grey.shade200);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                color: _maroon.withValues(alpha: 0.10),
                shape: BoxShape.circle,
                border:
                    Border.all(color: _maroon.withValues(alpha: 0.20)),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 15, color: _maroon),
            ),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: message.text));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Copied',
                        style: GoogleFonts.lato(fontSize: 13)),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: bubbleBg,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: isDark ? 0.18 : 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: GoogleFonts.lato(
                    fontSize: 15,
                    height: 1.6,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Typing indicator ─────────────────────────────────────────────────────────

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  static const _maroon = Color(0xFF4A1028);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8, bottom: 2),
            decoration: BoxDecoration(
              color: _maroon.withValues(alpha: 0.10),
              shape: BoxShape.circle,
              border: Border.all(color: _maroon.withValues(alpha: 0.20)),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                size: 15, color: _maroon),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1924) : Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.grey.shade200,
              ),
            ),
            child: AnimatedBuilder(
              animation: _anim,
              builder: (ctx, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final delay = i * 0.25;
                  final val = ((_anim.value - delay).clamp(0.0, 1.0));
                  return Container(
                    margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: _maroon.withValues(alpha: 0.3 + (val * 0.7)),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── API key warning banner ───────────────────────────────────────────────────

class _ApiKeyBanner extends StatelessWidget {
  final bool isEn;
  const _ApiKeyBanner({required this.isEn});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFFFFF3CD),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFF856404), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isEn
                  ? 'Add your Groq API key in ai_config.dart to enable AI'
                  : 'Shyira API key ya Groq muri ai_config.dart kugira ngo AI ikorere',
              style: GoogleFonts.lato(
                fontSize: 12,
                color: const Color(0xFF856404),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Data classes ─────────────────────────────────────────────────────────────

class _QuickPrompt {
  final String emoji;
  final String label;
  final String message;
  const _QuickPrompt(this.emoji, this.label, this.message);
}
