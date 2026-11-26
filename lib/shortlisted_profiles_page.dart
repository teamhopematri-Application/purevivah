import 'package:flutter/material.dart';

const Color kShortlistAccent = Color(0xffE91E63);

class ShortlistedProfilesPage extends StatefulWidget {
  const ShortlistedProfilesPage({super.key});

  @override
  State<ShortlistedProfilesPage> createState() =>
      _ShortlistedProfilesPageState();
}

class _ShortlistedProfilesPageState extends State<ShortlistedProfilesPage> {
  static const _backgroundLight = Color(0xffFFF8FB);
  static const _backgroundDark = Color(0xff0F172A);
  static const _surfaceBorder = Color(0xffECE9F3);

  final List<_ShortlistAction> _actions = const [
    _ShortlistAction(
      title: 'Review matches',
      subtitle:
          'Open full profile details and compatibility notes when data is available.',
      icon: Icons.person_search_outlined,
    ),
    _ShortlistAction(
      title: 'Send interest',
      subtitle: 'Move a promising profile forward with one clear action.',
      icon: Icons.send_outlined,
    ),
    _ShortlistAction(
      title: 'Manage shortlist',
      subtitle: 'Remove or reorganize profiles as your search progresses.',
      icon: Icons.bookmark_remove_outlined,
    ),
  ];

  void _showComingSoon(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$label will connect to live shortlist data when available.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? _backgroundDark : _backgroundLight;
    final surface = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white;
    final surfaceMuted = isDark
        ? Colors.white.withValues(alpha: 0.03)
        : const Color(0xffFCFCFD);
    final surfaceSoft = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xffF5F3F8);
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          tooltip: 'Previous',
        ),
        title: Text(
          'Shortlisted Profiles',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : _surfaceBorder,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 28,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xffFCE7F3), Color(0xffF3E8FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.bookmark_rounded,
                      color: kShortlistAccent,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Shortlist management',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your shortlisted profiles will appear here with clear actions and concise metadata.',
                    style: TextStyle(
                      color: textSecondary,
                      height: 1.5,
                      fontSize: 14.5,
                    ),
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: surfaceMuted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : _surfaceBorder,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: surfaceSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.info_outline_rounded,
                            color: textSecondary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'This shortlist area is ready to display live entries from your data source.',
                            style: TextStyle(
                              color: textSecondary,
                              height: 1.45,
                            ),
                            textAlign: TextAlign.left,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : _surfaceBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : const Color(0xffFCE7F3),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.science_outlined,
                          color: kShortlistAccent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shortlist card',
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Profile card wired for live shortlist data.',
                              style: TextStyle(color: textSecondary),
                              textAlign: TextAlign.left,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _PreviewProfileCard(
                    isDark: isDark,
                    background: surfaceMuted,
                    borderColor: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : _surfaceBorder,
                    accent: kShortlistAccent,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    matriId: 'HM14',
                    name: 'Ayesha Siddique',
                    note: 'Shortlisted profile',
                    details:
                        'Matri ID: HM14\nStatus: Shortlisted\nAction required: Review profile or send express interest.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'What you can do here',
              style: TextStyle(
                color: textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.15,
              ),
            ),
            const SizedBox(height: 12),
            ..._actions.map(
              (action) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ActionTile(
                  action: action,
                  isDark: isDark,
                  background: surface,
                  borderColor: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : _surfaceBorder,
                  primaryText: textPrimary,
                  secondaryText: textSecondary,
                  accent: kShortlistAccent,
                  onTap: () => _showComingSoon(action.title),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'When shortlist data is connected, each card can show the profile photo, Matri ID, current status, and context-specific actions.',
                style: TextStyle(color: textSecondary, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewProfileCard extends StatelessWidget {
  final bool isDark;
  final Color background;
  final Color borderColor;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final String matriId;
  final String name;
  final String note;
  final String details;
  const _PreviewProfileCard({
    required this.isDark,
    required this.background,
    required this.borderColor,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.matriId,
    required this.name,
    required this.note,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xffFCE7F3), Color(0xffF3E8FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    matriId,
                    style: TextStyle(
                      color: kShortlistAccent,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(note, style: TextStyle(color: textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.bookmark_rounded, color: accent),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            details,
            style: TextStyle(color: textSecondary, height: 1.45),
            textAlign: TextAlign.left,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Tag(
                label: 'Live card',
                background: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xffF3E8FF),
                textColor: accent,
              ),
              const SizedBox(width: 8),
              _Tag(
                label: 'UI preview',
                background: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xffEEF2FF),
                textColor: const Color(0xff4F46E5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.send_outlined, size: 18),
                  label: const Text('Express interest'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.bookmark_remove_outlined, size: 18),
                  label: const Text('Remove'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color background;
  final Color textColor;

  const _Tag({
    required this.label,
    required this.background,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ShortlistAction {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ShortlistAction({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class _ActionTile extends StatelessWidget {
  final _ShortlistAction action;
  final bool isDark;
  final Color background;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;
  final Color accent;
  final VoidCallback onTap;

  const _ActionTile({
    required this.action,
    required this.isDark,
    required this.background,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : const Color(0xffFCE7F3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(action.icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      action.title,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      action.subtitle,
                      style: TextStyle(
                        color: secondaryText,
                        height: 1.35,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right_rounded, color: secondaryText),
            ],
          ),
        ),
      ),
    );
  }
}
