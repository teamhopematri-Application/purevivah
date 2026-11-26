import 'package:flutter/material.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen>
    with SingleTickerProviderStateMixin {
  static const Color primary = Color(0xffE91E63);
  static const Color bgLight = Color(0xffFFF8FB);
  static const Color border = Color(0xffF1DDEA);
  static const Color textDark = Color(0xff111827);
  static const Color textMuted = Color(0xff6B7280);

  late final TabController _tabController;
  int _currentBottomIndex = 0;

  final List<MatchProfile> oneWayProfiles = [
    MatchProfile(
      name: 'Syed',
      age: 36,
      id: 'HM-9312',
      location: 'Bengaluru, Karnataka, India',
      profession: 'Self-employed Person',
      religion: 'Muslim',
      height: '5 Ft 3 In',
      matchPercent: 91,
      imageUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=500&q=80',
      verified: true,
      oneWay: true,
    ),
    MatchProfile(
      name: 'Raftaar Muzammil',
      age: 32,
      id: 'HM-8841',
      location: 'Bengaluru, Karnataka, India',
      profession: 'Technician',
      religion: 'Muslim',
      height: '5 Ft 2 In',
      matchPercent: 86,
      imageUrl:
          'https://images.unsplash.com/photo-1607346256330-dee7af15f7c5?auto=format&fit=crop&w=500&q=80',
      verified: false,
      oneWay: true,
    ),
    MatchProfile(
      name: 'Arham',
      age: 29,
      id: 'HM-5591',
      location: 'Hyderabad, Telangana, India',
      profession: 'UI Designer',
      religion: 'Muslim',
      height: '5 Ft 8 In',
      matchPercent: 78,
      imageUrl:
          'https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&w=500&q=80',
      verified: true,
      oneWay: true,
    ),
  ];

  final List<MatchProfile> twoWayProfiles = [
    MatchProfile(
      name: 'Areeb',
      age: 31,
      id: 'HM-7742',
      location: 'Chennai, Tamil Nadu, India',
      profession: 'Software Engineer',
      religion: 'Muslim',
      height: '5 Ft 9 In',
      matchPercent: 94,
      imageUrl:
          'https://images.unsplash.com/photo-1546967191-fdfb13ed6b1e?auto=format&fit=crop&w=500&q=80',
      verified: true,
      oneWay: false,
    ),
    MatchProfile(
      name: 'Ibrahim',
      age: 34,
      id: 'HM-6002',
      location: 'Kochi, Kerala, India',
      profession: 'Business Owner',
      religion: 'Muslim',
      height: '5 Ft 10 In',
      matchPercent: 89,
      imageUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=500&q=80',
      verified: true,
      oneWay: false,
    ),
  ];

  List<MatchProfile> get _activeProfiles =>
      _tabController.index == 0 ? oneWayProfiles : twoWayProfiles;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xff0B1220) : bgLight;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        _buildTopBar(isDark),
                        const SizedBox(height: 14),
                        _buildIntroCard(isDark),
                        const SizedBox(height: 14),
                        _buildStatsStrip(isDark),
                        const SizedBox(height: 16),
                        ..._activeProfiles.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _MatchCard(
                                profile: p,
                                isDark: isDark,
                                onSendInterest: () {},
                                onStartChat: () {},
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Improved bottom nav
            Align(
              alignment: Alignment.bottomCenter,
              child: _ImprovedBottomBar(
                isDark: isDark,
                currentIndex: _currentBottomIndex,
                onTap: (index) {
                  setState(() => _currentBottomIndex = index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
    return Row(
      children: [
        Text(
          'Matches',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : textDark,
          ),
        ),
        const Spacer(),
        _glassIconButton(Icons.tune_rounded, isDark),
        const SizedBox(width: 8),
        _glassIconButton(Icons.notifications_none_rounded, isDark, badge: '2'),
      ],
    );
  }

  Widget _glassIconButton(IconData icon, bool isDark, {String? badge}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.10) : border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(icon, color: isDark ? Colors.white : textDark),
        ),
        if (badge != null)
          Positioned(
            right: -3,
            top: -3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xff059669),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIntroCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xffFF4D8D), Color(0xffE91E63)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'One-Way / Two-Way Matches',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Profiles aligned with your preferences',
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark ? Colors.white70 : textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // OPERABLE TWO-WAY TAB
          Container(
            height: 64,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xffFFF3F8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : border,
              ),
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: isDark ? Colors.white70 : const Color(0xff334155),
              indicator: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xffE91E63), Color(0xffF43F7E)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.arrow_forward, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'One Way',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 8),
                      _countBadge(
                        '${oneWayProfiles.length}',
                        active: _tabController.index == 0,
                      ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.favorite_border, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'Two Way',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 8),
                      _countBadge(
                        '${twoWayProfiles.length}',
                        active: _tabController.index == 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _countBadge(String text, {required bool active}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: active ? Colors.white.withValues(alpha: 0.26) : const Color(0xffFCE7F3),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : primary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildStatsStrip(bool isDark) {
    final active = _activeProfiles;
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            isDark: isDark,
            icon: Icons.trending_up_rounded,
            title: 'Total',
            value: '${active.length}',
            gradient: const [Color(0xffFF4D8D), Color(0xffE91E63)],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            isDark: isDark,
            icon: Icons.verified_user_outlined,
            title: 'Showing',
            value: _tabController.index == 0 ? 'Preference\nBased' : 'Mutual\nInterest',
            gradient: const [Color(0xff8B5CF6), Color(0xffD946EF)],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final String value;
  final List<Color> gradient;

  const _StatCard({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.value,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffF1DDEA),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xff64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: isDark ? Colors.white : const Color(0xff111827),
                    height: 1.1,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchProfile profile;
  final bool isDark;
  final VoidCallback onSendInterest;
  final VoidCallback onStartChat;

  const _MatchCard({
    required this.profile,
    required this.isDark,
    required this.onSendInterest,
    required this.onStartChat,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xff111827) : Colors.white;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffF1DDEA),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 126,
                    height: 126,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: NetworkImage(profile.imageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xffECFDF5),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${profile.matchPercent}% Match',
                        style: const TextStyle(
                          color: Color(0xff047857),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${profile.name}, ${profile.age}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : const Color(0xff111827),
                            ),
                          ),
                        ),
                        if (profile.verified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, color: Color(0xff10B981), size: 20),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.id,
                      style: TextStyle(
                        color: isDark ? Colors.white60 : const Color(0xff64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _infoRow(Icons.location_on_outlined, profile.location, isDark),
                    const SizedBox(height: 4),
                    _infoRow(
                      Icons.work_outline,
                      '${profile.profession} • ${profile.religion}',
                      isDark,
                    ),
                    const SizedBox(height: 4),
                    _infoRow(Icons.straighten, profile.height, isDark),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: profile.oneWay
                            ? const Color(0xffFFEAF2)
                            : const Color(0xffEDE9FE),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        profile.oneWay ? '→ One-Way Match' : '↔ Two-Way Match',
                        style: TextStyle(
                          color: profile.oneWay
                              ? const Color(0xffBE185D)
                              : const Color(0xff5B21B6),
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onSendInterest,
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Send Interest'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xffE91E63),
                    side: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.18)
                          : const Color(0xffF2CADC),
                    ),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xffE91E63), Color(0xffF43F7E)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xffE91E63).withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: onStartChat,
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Start Chat'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: isDark ? Colors.white54 : const Color(0xff64748B)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: isDark ? Colors.white70 : const Color(0xff334155),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _ImprovedBottomBar extends StatelessWidget {
  final bool isDark;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _ImprovedBottomBar({
    required this.isDark,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = const [
      _BottomItemData(icon: Icons.favorite_border, label: 'Matches'),
      _BottomItemData(icon: Icons.search, label: 'Search'),
      _BottomItemData(icon: Icons.home_rounded, label: 'Home'),
      _BottomItemData(icon: Icons.chat_bubble_outline, label: 'Chat', badge: '0'),
      _BottomItemData(icon: Icons.notifications_none, label: 'Activities'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.10) : const Color(0xffEEDDE8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = currentIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: selected ? 52 : 44,
                        height: selected ? 52 : 44,
                        decoration: BoxDecoration(
                          gradient: selected
                              ? const LinearGradient(
                                  colors: [Color(0xffFFE4F0), Color(0xffFFD2E6)],
                                )
                              : null,
                          color: selected ? null : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: selected
                              ? Border.all(color: const Color(0xffF9B9D6))
                              : null,
                        ),
                        child: Icon(
                          item.icon,
                          size: selected ? 27 : 24,
                          color: selected
                              ? const Color(0xffE91E63)
                              : (isDark ? Colors.white60 : const Color(0xff667085)),
                        ),
                      ),
                      if (item.badge != null)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xff065F46),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              item.badge!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? const Color(0xffE91E63)
                          : (isDark ? Colors.white70 : const Color(0xff667085)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _BottomItemData {
  final IconData icon;
  final String label;
  final String? badge;
  const _BottomItemData({
    required this.icon,
    required this.label,
    this.badge,
  });
}

class MatchProfile {
  final String name;
  final int age;
  final String id;
  final String location;
  final String profession;
  final String religion;
  final String height;
  final int matchPercent;
  final String imageUrl;
  final bool verified;
  final bool oneWay;

  MatchProfile({
    required this.name,
    required this.age,
    required this.id,
    required this.location,
    required this.profession,
    required this.religion,
    required this.height,
    required this.matchPercent,
    required this.imageUrl,
    required this.verified,
    required this.oneWay,
  });
}