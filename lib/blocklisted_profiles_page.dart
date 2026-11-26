import 'package:flutter/material.dart';

const Color kBlocklistAccent = Color(0xff0F766E);

class BlocklistedProfilesPage extends StatelessWidget {
  const BlocklistedProfilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xff0F172A) : const Color(0xffF6FFFB);
    final surface = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    final surfaceMuted = isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xffF7FCFA);
    final surfaceSoft = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffEAF7F4);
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
          'Blocklisted Profiles',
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
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD7F0E8)),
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
                        colors: [Color(0xffCCFBF1), Color(0xffDCFCE7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.block_rounded,
                      color: kBlocklistAccent,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Blocklist management',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Profiles you do not want to see or interact with will be managed here.',
                    style: TextStyle(
                      color: textSecondary,
                      height: 1.5,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: surfaceMuted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xffD7F0E8)),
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
                          child: Icon(Icons.shield_outlined, color: textSecondary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'This page is ready for future blocklist data and can be connected later without changing the layout.',
                            style: TextStyle(color: textSecondary, height: 1.45),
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
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD7F0E8)),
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
                          color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xffCCFBF1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.visibility_off_outlined, color: kBlocklistAccent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Blocked profile',
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Rendered as a managed record for future blocklist data.',
                              style: TextStyle(color: textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _BlocklistCard(
                    isDark: isDark,
                    background: surfaceMuted,
                    borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD7F0E8),
                    accent: kBlocklistAccent,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    matriId: 'BLK-01',
                    name: 'Blocked profile record',
                    note: 'Managed in blocklist',
                    details: 'Matri ID: BLK-01\nStatus: Blocklisted\nVisibility: Hidden from shortlist, search, and recommendations.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Blocklist behavior',
              style: TextStyle(
                color: textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.15,
              ),
            ),
            const SizedBox(height: 12),
            _BehaviorTile(
              title: 'Hide from results',
              subtitle: 'Blocked profiles can be excluded from discovery and shortlist areas.',
              icon: Icons.visibility_off_outlined,
              isDark: isDark,
              background: surface,
              borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD7F0E8),
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              accent: kBlocklistAccent,
            ),
            const SizedBox(height: 12),
            _BehaviorTile(
              title: 'Review later',
              subtitle: 'The layout keeps room for future actions without linking them yet.',
              icon: Icons.timelapse_outlined,
              isDark: isDark,
              background: surface,
              borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD7F0E8),
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              accent: kBlocklistAccent,
            ),
          ],
        ),
      ),
    );
  }
}

class _BlocklistCard extends StatelessWidget {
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

  const _BlocklistCard({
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
                    colors: [Color(0xffCCFBF1), Color(0xffDCFCE7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    matriId,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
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
                    Text(
                      note,
                      style: TextStyle(color: textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.block_rounded, color: accent),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            details,
            style: TextStyle(
              color: textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.left,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BlockTag(label: 'Managed record', background: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffDCFCE7), textColor: accent),
              const SizedBox(width: 8),
              _BlockTag(label: 'No links yet', background: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffE0F2FE), textColor: const Color(0xff0369A1)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BlockTag extends StatelessWidget {
  final String label;
  final Color background;
  final Color textColor;

  const _BlockTag({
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

class _BehaviorTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDark;
  final Color background;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;

  const _BehaviorTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isDark,
    required this.background,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xffCCFBF1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: textSecondary,
                    height: 1.35,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}