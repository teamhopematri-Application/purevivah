import 'package:flutter/material.dart';

const Color kPrimary = Color(0xffE91E63);
const Color kBackground = Color(0xffFFF8FB);
const Color kCardBorder = Color(0xffF1DDEA);
const Color kTextDark = Color(0xff111827);
const Color kTextMuted = Color(0xff6B7280);

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  int selectedBottomIndex = 1;

  final List<SearchProfile> profiles = [
    SearchProfile(
      name: 'Yaser',
      age: 36,
      id: 'HM2510',
      location: 'Ahmedabad, India',
      profession: 'NANA',
      height: '5 10 ft',
      gender: 'Male',
      match: 70,
    ),
    SearchProfile(
      name: 'Salman',
      age: 23,
      id: 'HM43',
      location: 'Bangalore, India',
      profession: 'NANA',
      height: '5 Ft 2 In',
      gender: 'Male',
      match: 77,
    ),
    SearchProfile(
      name: 'Aminah',
      age: 28,
      id: 'HM51',
      location: 'Kuala Lumpur',
      profession: 'Teacher',
      height: '5 Ft 4 In',
      gender: 'Female',
      match: 82,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0F172A) : kBackground,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 118),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopCard(isDark),
                  const SizedBox(height: 16),
                  _buildResultsHeader(isDark),
                  const SizedBox(height: 14),
                  ...profiles.map(
                    (profile) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _ProfileCard(
                        profile: profile,
                        isDark: isDark,
                        onSendInterest: () {},
                        onStartChat: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomNavBar(
                isDark: isDark,
                currentIndex: selectedBottomIndex,
                onTap: (index) => setState(() => selectedBottomIndex = index),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xffFF4D8D), Color(0xffE91E63)],
                  ),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Discover Your Match',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: kPrimary,
                  side: const BorderSide(color: Color(0xffF6CDE0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text(
                  'Edit Filters',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Search Matches',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : kTextDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Find your right match with advanced filters',
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.white70 : kTextMuted,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _filterChip('Quick', Icons.trending_up_rounded, true, isDark),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: 0.36,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : const Color(0xffE5E7EB),
              valueColor: const AlwaysStoppedAnimation<Color>(kPrimary),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Use filters to refine your search.',
            style: TextStyle(
              color: isDark ? Colors.white60 : kTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String text, IconData icon, bool selected, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? kPrimary : (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? kPrimary.withValues(alpha: 0.20)
                : (isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : (isDark ? Colors.white70 : kTextMuted),
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : (isDark ? Colors.white70 : kTextDark),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsHeader(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${profiles.length} Matches Found',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : kTextDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Curated results based on your selected filters',
                style: TextStyle(
                  color: isDark ? Colors.white70 : kTextMuted,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
            ),
          ),
          child: TextButton.icon(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              foregroundColor: kPrimary,
            ),
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text(
              'Edit',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final SearchProfile profile;
  final bool isDark;
  final VoidCallback onSendInterest;
  final VoidCallback onStartChat;

  const _ProfileCard({
    required this.profile,
    required this.isDark,
    required this.onSendInterest,
    required this.onStartChat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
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
                      color: const Color(0xffFCE7F3),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.person,
                        color: Color(0xff4C1D95),
                        size: 54,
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
                        '${profile.match}% Match',
                        style: const TextStyle(
                          color: Color(0xff047857),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${profile.name}, ${profile.age}',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : kTextDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.id,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : kTextMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _infoRow(Icons.location_on_outlined, profile.location, isDark),
                    const SizedBox(height: 4),
                    _infoRow(Icons.work_outline, profile.profession, isDark),
                    const SizedBox(height: 4),
                    _infoRow(Icons.straighten, '${profile.height} • ${profile.gender}', isDark),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onSendInterest,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimary,
                    side: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.16)
                          : const Color(0xffF7C8DB),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: const Icon(Icons.send_outlined, size: 18),
                  label: const Text(
                    'Send Interest',
                    style: TextStyle(fontWeight: FontWeight.w800),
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
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: onStartChat,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text(
                      'Start Chat',
                      style: TextStyle(fontWeight: FontWeight.w800),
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
        Icon(icon, size: 17, color: isDark ? Colors.white54 : const Color(0xff667085)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : const Color(0xff344054),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final bool isDark;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.isDark,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = const [
      _BottomItem(icon: Icons.favorite_border, label: 'Matches'),
      _BottomItem(icon: Icons.search, label: 'Search'),
      _BottomItem(icon: Icons.home_rounded, label: 'Home'),
      _BottomItem(icon: Icons.chat_bubble_outline, label: 'Chat', badge: '0'),
      _BottomItem(icon: Icons.notifications_none, label: 'Activities'),
    ];

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = currentIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: selected ? 54 : 44,
                        height: selected ? 54 : 44,
                        decoration: BoxDecoration(
                          color: selected ? kPrimary.withValues(alpha: 0.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          border: selected ? Border.all(color: kPrimary.withValues(alpha: 0.20)) : null,
                        ),
                        child: Icon(
                          item.icon,
                          size: selected ? 27 : 24,
                          color: selected
                              ? kPrimary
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
                          ? kPrimary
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

class _BottomItem {
  final IconData icon;
  final String label;
  final String? badge;
  const _BottomItem({required this.icon, required this.label, this.badge});
}

class SearchProfile {
  final String name;
  final int age;
  final String id;
  final String location;
  final String profession;
  final String height;
  final String gender;
  final int match;

  SearchProfile({
    required this.name,
    required this.age,
    required this.id,
    required this.location,
    required this.profession,
    required this.height,
    required this.gender,
    required this.match,
  });
}