import 'package:flutter/material.dart';

const Color kProfilePrimary = Color(0xffE91E63);
const Color kProfileBackground = Color(0xffFFF8FB);
const Color kProfileCardBorder = Color(0xffECE9F3);
const Color kProfileTextDark = Color(0xff111827);
const Color kProfileTextMuted = Color(0xff6B7280);

class ProfileStatusPage extends StatefulWidget {
  const ProfileStatusPage({super.key});

  @override
  State<ProfileStatusPage> createState() => _ProfileStatusPageState();
}

class _ProfileStatusPageState extends State<ProfileStatusPage> {
  static const _profileId = 'HM2611';
  static const _profileName = 'Vlaunchu portal';

  late List<_ReviewItem> _greenFlags;
  late List<_ReviewItem> _redFlags;
  late List<_ReviewItem> _notes;

  @override
  void initState() {
    super.initState();
    _seedData();
  }

  void _seedData() {
    _greenFlags = [
      const _ReviewItem(
        title: 'Respectful communication',
        subtitle: 'Keeps conversations calm, clear, and considerate.',
        details: 'Updated today',
        accent: Color(0xff16A34A),
        tint: Color(0xffDCFCE7),
        icon: Icons.check_circle_outline_rounded,
      ),
    ];

    _redFlags = [
      const _ReviewItem(
        title: 'Delayed responses',
        subtitle: 'Some replies are coming later than expected during active discussion.',
        details: 'Updated 2 days ago',
        accent: Color(0xffDC2626),
        tint: Color(0xffFEE2E2),
        icon: Icons.priority_high_rounded,
      ),
    ];

    _notes = [
      const _ReviewItem(
        title: 'Guardian note',
        subtitle: 'Temporary test HM144.',
        details: 'Updated today',
        accent: Color(0xff7C3AED),
        tint: Color(0xffEEE7FF),
        icon: Icons.note_alt_outlined,
      ),
    ];
  }

  void _deleteGreen(int index) {
    setState(() => _greenFlags.removeAt(index));
  }

  void _deleteRed(int index) {
    setState(() => _redFlags.removeAt(index));
  }

  void _deleteNote(int index) {
    setState(() => _notes.removeAt(index));
  }

  void _editGreen(int index) {
    _editItem(
      title: 'Edit green flag',
      item: _greenFlags[index],
      onSave: (updated) => setState(() => _greenFlags[index] = updated),
    );
  }

  void _editRed(int index) {
    _editItem(
      title: 'Edit red flag',
      item: _redFlags[index],
      onSave: (updated) => setState(() => _redFlags[index] = updated),
    );
  }

  void _editNote(int index) {
    _editItem(
      title: 'Edit note',
      item: _notes[index],
      onSave: (updated) => setState(() => _notes[index] = updated),
    );
  }

  void _editItem({
    required String title,
    required _ReviewItem item,
    required ValueChanged<_ReviewItem> onSave,
  }) {
    final subtitleController = TextEditingController(text: item.subtitle);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final primaryText = isDark ? Colors.white : kProfileTextDark;
        final secondaryText = isDark ? Colors.white70 : kProfileTextMuted;

        return AlertDialog(
          backgroundColor: isDark ? const Color(0xff111827) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(title, style: TextStyle(color: primaryText, fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: subtitleController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Note',
                    labelStyle: TextStyle(color: secondaryText),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Timestamp: ${item.details}',
                    style: TextStyle(color: secondaryText, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                onSave(
                  _ReviewItem(
                    title: item.title,
                    subtitle: subtitleController.text.trim().isEmpty ? item.subtitle : subtitleController.text.trim(),
                    details: item.details,
                    accent: item.accent,
                    tint: item.tint,
                    icon: item.icon,
                  ),
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _resetData() {
    setState(_seedData);
  }

  void _openReviewPopup() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final primaryText = isDark ? Colors.white : kProfileTextDark;
        final secondaryText = isDark ? Colors.white70 : kProfileTextMuted;
        final background = isDark ? const Color(0xff111827) : Colors.white;
        final cardSurface = isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xffFCFCFD);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 760, maxHeight: 760),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 10, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Review details',
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'HM2611 - Vlaunchu portal',
                              style: TextStyle(color: secondaryText),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: primaryText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileHeroCard(
                          profileId: _profileId,
                          profileName: _profileName,
                          cardSurface: cardSurface,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          onDeleteAll: _resetData,
                        ),
                        const SizedBox(height: 16),
                        _ReviewSection(
                          title: 'Green Flags',
                          subtitle: 'Positive signals tied to this member',
                          accent: const Color(0xff16A34A),
                          items: _greenFlags,
                          emptyLabel: 'No green flags left.',
                          onDeleteItem: _deleteGreen,
                          onEditItem: _editGreen,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          cardSurface: cardSurface,
                        ),
                        const SizedBox(height: 16),
                        _ReviewSection(
                          title: 'Red Flags',
                          subtitle: 'Areas that need attention',
                          accent: const Color(0xffDC2626),
                          items: _redFlags,
                          emptyLabel: 'No red flags left.',
                          onDeleteItem: _deleteRed,
                          onEditItem: _editRed,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          cardSurface: cardSurface,
                        ),
                        const SizedBox(height: 16),
                        _ReviewSection(
                          title: 'Notes',
                          subtitle: 'Private internal notes for this member',
                          accent: const Color(0xff7C3AED),
                          items: _notes,
                          emptyLabel: 'No notes left.',
                          onDeleteItem: _deleteNote,
                          onEditItem: _editNote,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          cardSurface: cardSurface,
                        ),
                      ],
                    ),
                  ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xff0F172A) : kProfileBackground;
    final primaryText = isDark ? Colors.white : kProfileTextDark;
    final secondaryText = isDark ? Colors.white70 : kProfileTextMuted;
    final cardSurface = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                isDark ? const Color(0xff111827) : const Color(0xffFFF6FA),
                background,
              ],
            ),
          ),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                pinned: true,
                centerTitle: false,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded, color: primaryText),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Open popup',
                    onPressed: _openReviewPopup,
                    icon: Icon(Icons.open_in_new_rounded, color: primaryText),
                  ),
                ],
                title: Text(
                  'Profile Status',
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _ProfileHeroCard(
                        profileId: _profileId,
                        profileName: _profileName,
                        cardSurface: cardSurface,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        onDeleteAll: _resetData,
                      ),
                      const SizedBox(height: 16),
                      _StatSummaryCard(
                        greenCount: _greenFlags.length,
                        redCount: _redFlags.length,
                        notesCount: _notes.length,
                        cardSurface: cardSurface,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 18),
                      _ReviewSection(
                        title: 'Green Flags',
                        subtitle: 'Positive signals linked to HM2611',
                        accent: const Color(0xff16A34A),
                        items: _greenFlags,
                        emptyLabel: 'No green flags left.',
                        onDeleteItem: _deleteGreen,
                        onEditItem: _editGreen,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        cardSurface: cardSurface,
                      ),
                      _ReviewSection(
                        title: 'Red Flags',
                        subtitle: 'Attention points linked to HM2611',
                        accent: const Color(0xffDC2626),
                        items: _redFlags,
                        emptyLabel: 'No red flags left.',
                        onDeleteItem: _deleteRed,
                        onEditItem: _editRed,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        cardSurface: cardSurface,
                      ),
                      _ReviewSection(
                        title: 'Notes',
                        subtitle: 'Internal notes linked to HM2611',
                        accent: const Color(0xff7C3AED),
                        items: _notes,
                        emptyLabel: 'No notes left.',
                        onDeleteItem: _deleteNote,
                        onEditItem: _editNote,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        cardSurface: cardSurface,
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cardSurface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : kProfileCardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: kProfilePrimary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.insights_rounded, color: kProfilePrimary, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Review Snapshot',
                                    style: TextStyle(
                                      color: primaryText,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _openReviewPopup,
                                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                                  label: const Text('Open popup'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'All flags and notes below are linked to HM2611 - Vlaunchu portal. Open the popup for a focused review view, or delete individual items from this page.',
                              style: TextStyle(
                                color: secondaryText,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Tip: use delete buttons to remove individual entries, or reset everything from the profile card.',
                        style: TextStyle(color: secondaryText, fontSize: 12),
                      ),
                      const SizedBox(height: 40),
                    ],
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

class _ReviewItem {
  final String title;
  final String subtitle;
  final String details;
  final Color accent;
  final Color tint;
  final IconData icon;

  const _ReviewItem({
    required this.title,
    required this.subtitle,
    required this.details,
    required this.accent,
    required this.tint,
    required this.icon,
  });
}

class _ProfileHeroCard extends StatelessWidget {
  final String profileId;
  final String profileName;
  final Color cardSurface;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onDeleteAll;

  const _ProfileHeroCard({
    required this.profileId,
    required this.profileName,
    required this.cardSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.onDeleteAll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: kProfilePrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.person_rounded, color: kProfilePrimary, size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profileName,
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profileId,
                  style: TextStyle(
                    color: secondaryText,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'All red flags, green flags, and notes shown here are attached to this member.',
                  style: TextStyle(color: secondaryText, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: onDeleteAll,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _StatSummaryCard extends StatelessWidget {
  final int greenCount;
  final int redCount;
  final int notesCount;
  final Color cardSurface;
  final Color primaryText;
  final Color secondaryText;
  final bool isDark;

  const _StatSummaryCard({
    required this.greenCount,
    required this.redCount,
    required this.notesCount,
    required this.cardSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : kProfileCardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryTile(label: 'Green flags', value: '$greenCount', accent: const Color(0xff16A34A)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryTile(label: 'Red flags', value: '$redCount', accent: const Color(0xffDC2626)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryTile(label: 'Notes', value: '$notesCount', accent: kProfilePrimary),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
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
              Text(
                subtitle,
                style: TextStyle(color: textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accent;
  final List<_ReviewItem> items;
  final String emptyLabel;
  final void Function(int index) onDeleteItem;
  final void Function(int index) onEditItem;
  final Color primaryText;
  final Color secondaryText;
  final Color cardSurface;

  const _ReviewSection({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.items,
    required this.emptyLabel,
    required this.onDeleteItem,
    required this.onEditItem,
    required this.primaryText,
    required this.secondaryText,
    required this.cardSurface,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: kProfileCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            title: title,
            subtitle: subtitle,
            icon: items.isNotEmpty ? items.first.icon : Icons.label_outline_rounded,
            accent: accent,
            textPrimary: primaryText,
            textSecondary: secondaryText,
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kProfileCardBorder),
              ),
              child: Text(emptyLabel, style: TextStyle(color: secondaryText)),
            )
          else
            Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _ReviewCard(
                    item: items[i],
                    onDelete: () => onDeleteItem(i),
                    onEdit: () => onEditItem(i),
                  ),
                  if (i != items.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final _ReviewItem item;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _ReviewCard({
    required this.item,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: item.tint),
        boxShadow: [
          BoxShadow(
            color: item.accent.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.tint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(item.icon, color: item.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Color(0xff111827),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: Color(0xff4B5563),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.details,
                  style: TextStyle(
                    color: item.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit item',
          ),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete item',
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _SummaryTile({required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: accent,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
