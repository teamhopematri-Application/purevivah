import 'package:flutter/material.dart';

const Color kMutualSparkAccent = Color(0xff2563EB);
const Color kMutualSparkAccentAlt = Color(0xffE91E63);

class MutualSparkPreviewPage extends StatelessWidget {
  const MutualSparkPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xff0F172A) : const Color(0xffF5F9FF);
    final surface = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    final surfaceMuted = isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xffF8FBFF);
    final border = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD9E6FB);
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
          'Mutual Spark',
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
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.06),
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
                        colors: [Color(0xffDBEAFE), Color(0xffFCE7F3)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: kMutualSparkAccent, size: 30),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Matched profiles preview',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Two profiles are paired here as a product preview: HM14 Ayesha Siddiqua and HM2611 Vlaunchu portal.',
                    style: TextStyle(
                      color: textSecondary,
                      height: 1.5,
                      fontSize: 14.5,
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
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Match summary',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          label: 'Mutual fit',
                          value: '82/100',
                          subtitle: 'Strong compatibility preview',
                          accent: kMutualSparkAccent,
                          background: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xffF5F9FF),
                          border: border,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          label: 'Shared values',
                          value: 'High',
                          subtitle: 'Faith and family-forward',
                          accent: kMutualSparkAccentAlt,
                          background: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xffFFF7FB),
                          border: border,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _ProfileCard(
              isDark: isDark,
              background: surface,
              border: border,
              accent: kMutualSparkAccentAlt,
              title: 'HM14',
              name: 'Ayesha Siddiqua',
              gender: 'Female',
              age: '22',
              location: 'Preview profile',
              tag: 'Matched member',
              details:
                  'Ayesha Siddiqua is shown here as the female profile in this Mutual Spark preview.',
            ),
            const SizedBox(height: 12),
            _ProfileCard(
              isDark: isDark,
              background: surface,
              border: border,
              accent: kMutualSparkAccent,
              title: 'HM2611',
              name: 'Vlaunchu portal',
              gender: 'Male',
              age: '26',
              location: 'Preview profile',
              tag: 'Matched member',
              details:
                  'Vlaunchu portal is shown here as the male profile in this Mutual Spark preview.',
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceMuted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'This page is intentionally static for now and can be wired to live mutual-match data later without changing the layout.',
                style: TextStyle(color: textSecondary, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color accent;
  final Color background;
  final Color border;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
    required this.background,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: accent, fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12, height: 1.3)),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final bool isDark;
  final Color background;
  final Color border;
  final Color accent;
  final String title;
  final String name;
  final String gender;
  final String age;
  final String location;
  final String tag;
  final String details;

  const _ProfileCard({
    required this.isDark,
    required this.background,
    required this.border,
    required this.accent,
    required this.title,
    required this.name,
    required this.gender,
    required this.age,
    required this.location,
    required this.tag,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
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
                    colors: [Color(0xffDBEAFE), Color(0xffFCE7F3)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    title,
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
                      location,
                      style: TextStyle(color: textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.favorite_rounded, color: accent),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(label: 'Age $age', background: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffDBEAFE), textColor: accent),
              _Chip(label: gender, background: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffE0F2FE), textColor: const Color(0xff0369A1)),
              _Chip(label: tag, background: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffFCE7F3), textColor: kMutualSparkAccentAlt),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            details,
            style: TextStyle(
              color: textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.left,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color background;
  final Color textColor;

  const _Chip({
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
