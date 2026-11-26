import 'package:flutter/material.dart';

const Color kRecentlyVisitedAccent = Color(0xff2563EB);

class RecentlyVisitedProfilesPage extends StatelessWidget {
  const RecentlyVisitedProfilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xff0F172A) : const Color(0xffF5F9FF);
    final surface = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    final surfaceMuted = isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xffF8FBFF);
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
          'Recently Visited Profiles',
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
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD9E6FB)),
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
                        colors: [Color(0xffDBEAFE), Color(0xffE0F2FE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      color: kRecentlyVisitedAccent,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Recent activity',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Profiles you recently viewed are shown here for quick follow-up.',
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
            _VisitedProfileCard(
              isDark: isDark,
              background: surface,
              borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD9E6FB),
              accent: kRecentlyVisitedAccent,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              matriId: 'HM2611',
              name: 'Vlaunchu portal',
              age: '26',
              gender: 'Male',
              location: 'Bangalore, Karnataka, India',
            ),
            const SizedBox(height: 12),
            _VisitedProfileCard(
              isDark: isDark,
              background: surface,
              borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffD9E6FB),
              accent: kRecentlyVisitedAccent,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              matriId: 'HM12',
              name: 'Test vlaunch',
              age: '22',
              gender: 'Male',
              location: 'Bangalore, Karnataka, India',
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceMuted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'This page is static for now and can be connected to live visit history later without changing the layout.',
                style: TextStyle(color: textSecondary, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisitedProfileCard extends StatelessWidget {
  final bool isDark;
  final Color background;
  final Color borderColor;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final String matriId;
  final String name;
  final String age;
  final String gender;
  final String location;

  const _VisitedProfileCard({
    required this.isDark,
    required this.background,
    required this.borderColor,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.matriId,
    required this.name,
    required this.age,
    required this.gender,
    required this.location,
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
                    colors: [Color(0xffDBEAFE), Color(0xffE0F2FE)],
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
                      'Recently viewed profile',
                      style: TextStyle(color: textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.history_rounded, color: accent),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HistoryChip(label: 'Age $age', background: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffDBEAFE), textColor: accent),
              _HistoryChip(label: gender, background: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffE0F2FE), textColor: const Color(0xff0369A1)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            location,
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

class _HistoryChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color textColor;

  const _HistoryChip({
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