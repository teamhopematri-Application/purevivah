import 'package:flutter/material.dart';

class NotificationRecommendationsPage extends StatelessWidget {
  final String? payload;

  const NotificationRecommendationsPage({super.key, this.payload});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgTop = isDark ? const Color(0xFF120A17) : const Color(0xFFFFF3F7);
    final bgMiddle = isDark ? const Color(0xFF1A1022) : const Color(0xFFFFE7EF);
    final bgBottom = isDark ? const Color(0xFF0E0F14) : Colors.white;
    final surface = isDark ? const Color(0xFF1A1B24) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1F1F1F);
    final secondaryText = isDark ? Colors.white70 : const Color(0xFF5B5B5B);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgTop, bgMiddle, bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                pinned: true,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 16),
                  title: Text(
                    'Notifications',
                    style: TextStyle(
                      color: primaryText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  background: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recommended matches for you',
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tailored for your preferences and recent activity.',
                            style: TextStyle(color: secondaryText, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _HeroCard(surface: surface, isDark: isDark),
                      const SizedBox(height: 18),
                      _SectionHeader(
                        title: 'Tailored matches',
                        subtitle: 'Based on your preferences and interest alerts',
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),
                      ..._matches.map(
                        (match) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _MatchCard(match: match, surface: surface, primaryText: primaryText, secondaryText: secondaryText),
                        ),
                      ),
                      if (payload != null) ...[
                        const SizedBox(height: 8),
                        _PayloadInfo(payload: payload!, isDark: isDark),
                      ],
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

class _HeroCard extends StatelessWidget {
  final Color surface;
  final bool isDark;

  const _HeroCard({required this.surface, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 1.1,
              child: Image.network(
                'http://api.truenikaah.com/uploads/HM14/slot-1-1783188817223.png',
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: isDark ? const Color(0xFF2A2031) : const Color(0xFFF6EDF2),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  color: isDark ? const Color(0xFF2A2031) : const Color(0xFFF6EDF2),
                  child: const Center(
                    child: Icon(Icons.image_not_supported_outlined, size: 42),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Ayesha Siddique',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF111827),
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Matri ID: HM14',
            style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF6B7280)),
          ),
          const SizedBox(height: 6),
          Text(
            'Occupation: Not working',
            style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isDark;

  const _SectionHeader({required this.title, required this.subtitle, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  final Map<String, String> match;
  final Color surface;
  final Color primaryText;
  final Color secondaryText;

  const _MatchCard({required this.match, required this.surface, required this.primaryText, required this.secondaryText});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.network(
              match['image']!,
              width: 92,
              height: 112,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 92,
                height: 112,
                color: const Color(0xFFF3F4F6),
                child: const Icon(Icons.person_outline_rounded),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  match['name']!,
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Matri ID: ${match['matriId']}', style: TextStyle(color: secondaryText)),
                const SizedBox(height: 4),
                Text('Occupation: ${match['occupation']}', style: TextStyle(color: secondaryText)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Recommended for you',
                    style: TextStyle(
                      color: Color(0xFFE91E63),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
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
}

class _PayloadInfo extends StatelessWidget {
  final String payload;
  final bool isDark;

  const _PayloadInfo({required this.payload, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'Notification payload: $payload',
        style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF6B7280)),
      ),
    );
  }
}

const List<Map<String, String>> _matches = [
  {
    'name': 'Ayesha Siddique',
    'matriId': 'HM14',
    'occupation': 'Not working',
    'image': 'http://api.truenikaah.com/uploads/HM14/slot-1-1783188817223.png',
  },
  {
    'name': 'Sara Khan',
    'matriId': 'HM22',
    'occupation': 'Teacher',
    'image': 'http://api.truenikaah.com/uploads/HM22/slot-1-1783188817223.png',
  },
  {
    'name': 'Nida Fatima',
    'matriId': 'HM31',
    'occupation': 'Business',
    'image': 'http://api.truenikaah.com/uploads/HM31/slot-1-1783188817223.png',
  },
];