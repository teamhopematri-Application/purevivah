import 'package:flutter/material.dart';

class GuardianManagementPage extends StatefulWidget {
  const GuardianManagementPage({super.key});

  @override
  State<GuardianManagementPage> createState() => _GuardianManagementPageState();
}

class _GuardianManagementPageState extends State<GuardianManagementPage> {
  late List<_GuardianNote> _notes;

  static const List<_GuardianNote> _defaultNotes = [
    _GuardianNote(
      name: 'Ayesha HM14',
      time: 'Today, 8:45 AM',
      note: 'Temporary test HM144.',
      tag: 'Guardian note',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _notes = List<_GuardianNote>.from(_defaultNotes);
  }

  Future<void> _resetContent() async {
    setState(() {
      _notes = List<_GuardianNote>.from(_defaultNotes);
    });
  }

  void _addStaticNote() {
    setState(() {
      _notes = [
        const _GuardianNote(
          name: 'Ayesha HM14',
          time: 'Today, 8:45 AM',
          note: 'Temporary test HM144.',
          tag: 'Guardian note',
        ),
        ..._notes,
      ];
    });
  }

  void _deleteNote() {
    setState(() {
      _notes = [];
    });
  }

  void _openMessagingPopup() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final textPrimary = isDark ? Colors.white : _textDark;
        final textSecondary = isDark ? Colors.white70 : _textMuted;
        final surface = isDark ? const Color(0xff111827) : Colors.white;
        final surfaceAlt = isDark ? const Color(0xff1F2937) : const Color(0xffF9FAFB);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Messages',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ayesha HM14 and Ahmed HM24 conversation preview',
                    style: TextStyle(color: textSecondary),
                  ),
                  const SizedBox(height: 16),
                  _ChatBubble(
                    isIncoming: true,
                    sender: 'Ayesha HM14',
                    message: 'Hi',
                    time: '8:15 AM',
                    surface: surface,
                    surfaceAlt: surfaceAlt,
                    accent: _primary,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 10),
                  _ChatBubble(
                    isIncoming: false,
                    sender: 'Ahmed HM24',
                    message: 'Hello',
                    time: '8:16 AM',
                    surface: surface,
                    surfaceAlt: surfaceAlt,
                    accent: _primary,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 10),
                  _ChatBubble(
                    isIncoming: true,
                    sender: 'Ayesha HM14',
                    message: 'Test',
                    time: '8:17 AM',
                    surface: surface,
                    surfaceAlt: surfaceAlt,
                    accent: _primary,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 10),
                  _ChatBubble(
                    isIncoming: false,
                    sender: 'Ahmed HM24',
                    message: 'Vlaunchu',
                    time: '8:18 AM',
                    surface: surface,
                    surfaceAlt: surfaceAlt,
                    accent: _primary,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 10),
                  _ChatBubble(
                    isIncoming: true,
                    sender: 'Ayesha HM14',
                    message: 'Hello tesst',
                    time: '8:19 AM',
                    surface: surface,
                    surfaceAlt: surfaceAlt,
                    accent: _primary,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static const Color _primary = Color(0xffE91E63);
  static const Color _background = Color(0xffFFF8FB);
  static const Color _cardBorder = Color(0xffECE9F3);
  static const Color _textDark = Color(0xff111827);
  static const Color _textMuted = Color(0xff6B7280);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xff0F172A) : _background;
    final surface = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    final textPrimary = isDark ? Colors.white : _textDark;
    final textSecondary = isDark ? Colors.white70 : _textMuted;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _resetContent,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  isDark ? const Color(0xff111827) : const Color(0xffFFF6FA),
                  background,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back_ios_new_rounded, color: textPrimary),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  title: Text(
                    'Guardian Management',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  centerTitle: false,
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        _HeaderCard(
                          surface: surface,
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          onAddNote: _addStaticNote,
                          onOpenMessaging: _openMessagingPopup,
                        ),
                        const SizedBox(height: 16),
                        _SectionTitle(
                          title: 'Guardian Notes',
                          subtitle: 'One active note can be added or removed locally',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        const SizedBox(height: 12),
                        if (_notes.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : _cardBorder),
                            ),
                            child: Text(
                              'No guardian notes currently available.',
                              style: TextStyle(color: textSecondary),
                            ),
                          )
                        else
                          for (var i = 0; i < _notes.length; i++) ...[
                            _NoteCard(note: _notes[i], onDelete: _deleteNote),
                            if (i != _notes.length - 1) const SizedBox(height: 12),
                          ],
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : _cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Messaging',
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Open the popup to preview the conversation thread.',
                                style: TextStyle(color: textSecondary),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _openMessagingPopup,
                                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                                  label: const Text('Open messages'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuardianNote {
  final String name;
  final String time;
  final String note;
  final String tag;

  const _GuardianNote({
    required this.name,
    required this.time,
    required this.note,
    required this.tag,
  });
}

class _HeaderCard extends StatelessWidget {
  final Color surface;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onAddNote;
  final VoidCallback onOpenMessaging;

  const _HeaderCard({
    required this.surface,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.onAddNote,
    required this.onOpenMessaging,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xffE91E63).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.groups_2_rounded, color: Color(0xffE91E63)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Guardian oversight',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Notes and chat previews for family review.',
                  style: TextStyle(color: textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            onPressed: onAddNote,
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: 'Add note',
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: onOpenMessaging,
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            tooltip: 'Messaging',
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color textPrimary;
  final Color textSecondary;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: textSecondary)),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  final _GuardianNote note;
  final VoidCallback onDelete;

  const _NoteCard({required this.note, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffECE9F3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  note.name,
                  style: const TextStyle(
                    color: Color(0xff111827),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                note.time,
                style: const TextStyle(
                  color: Color(0xff6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xffFDE7F0),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              note.tag,
              style: const TextStyle(
                color: Color(0xffBE185D),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  note.note,
                  style: const TextStyle(
                    color: Color(0xff374151),
                    height: 1.5,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: const Color(0xffDC2626),
                tooltip: 'Delete note',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final bool isIncoming;
  final String sender;
  final String message;
  final String time;
  final Color surface;
  final Color surfaceAlt;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;

  const _ChatBubble({
    required this.isIncoming,
    required this.sender,
    required this.message,
    required this.time,
    required this.surface,
    required this.surfaceAlt,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isIncoming ? surface : surfaceAlt;
    final alignment = isIncoming ? Alignment.centerLeft : Alignment.centerRight;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
      bottomLeft: Radius.circular(isIncoming ? 6 : 22),
      bottomRight: Radius.circular(isIncoming ? 22 : 6),
    );

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: radius,
            border: Border.all(
              color: isIncoming ? const Color(0xffECE9F3) : accent.withValues(alpha: 0.18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isIncoming ? Icons.person_outline_rounded : Icons.chat_bubble_outline_rounded,
                    size: 16,
                    color: accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sender,
                      style: TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    time,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: TextStyle(
                  color: textPrimary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
