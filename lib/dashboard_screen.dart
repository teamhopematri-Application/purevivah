import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'widgets/app_top_bar.dart';
import 'widgets/bottom_nav_bar.dart';
import 'guardian_management_page.dart';
import 'profile_status_page.dart';
import 'no_dowry_pledge_page.dart';
import 'vouched_users_page.dart';
import 'shortlisted_profiles_page.dart';
import 'recently_visited_profiles_page.dart';
import 'pickiness_test_page.dart';
import 'mutual_spark_preview_page.dart';
import 'my_profile_page.dart';
import 'forum_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color primary = Color(0xffE91E63);
  static const Color background = Color(0xffFFF8FB);
  static const Color cardBorder = Color(0xffECE9F3);
  static const Color textDark = Color(0xff111827);
  static const Color textMuted = Color(0xff6B7280);

  final AuthService _authService = AuthService();

  bool _loading = true;
  Map<String, dynamic> _profile = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    final data = await _authService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _profile = data;
      _loading = false;
    });
  }

  String _displayName() {
    final first = (_profile['firstName'] ?? '').toString().trim();
    final last = (_profile['lastName'] ?? '').toString().trim();
    final name = ('$first $last').trim();
    if (name.isNotEmpty) return name;
    final email = (_profile['email'] ?? '').toString().trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Member';
  }

  String? _photoUrl() {
    final raw = (_profile['photo1'] ?? '').toString().trim();
    return raw.isEmpty ? null : raw;
  }

  String _matriId() => (_profile['matriId'] ?? '—').toString();
  String _gender() => (_profile['gender'] ?? '—').toString();
  String _age() => (_profile['age'] ?? '—').toString();
  String _religion() => (_profile['religion'] ?? '—').toString();

  void _comingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon')),
    );
  }

  void _openVouchedUsers() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const VouchedUsersPage(),
      ),
    );
  }

  void _openGuardianManagement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const GuardianManagementPage(),
      ),
    );
  }

  void _openProfileStatus() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProfileStatusPage(),
      ),
    );
  }

  void _openNoDowryPledge() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const NoDowryPledgePage(),
      ),
    );
  }

  void _openShortlistedProfiles() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ShortlistedProfilesPage(),
      ),
    );
  }

  void _openRecentlyVisitedProfiles() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const RecentlyVisitedProfilesPage(),
      ),
    );
  }

  void _openMyProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MyProfilePage(profile: _profile),
      ),
    );
  }

  void _openPickinessTest() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PickinessTestPage(),
      ),
    );
  }

  void _openMutualSparkPreview() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const MutualSparkPreviewPage(),
      ),
    );
  }

  void _openForumPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ForumPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0F172A) : background,
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              onRefresh: _loadProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTopBar(
                      title: 'Dashboard',
                      isDark: isDark,
                      name: _displayName(),
                      matriId: _matriId(),
                      photoUrl: _photoUrl(),
                      onNotificationTap: _comingSoon,
                    ),
                    const SizedBox(height: 18),
                    if (_loading)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.08) : cardBorder,
                          ),
                        ),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    else ...[
                      _buildWelcomeCard(context, isDark),
                      const SizedBox(height: 16),
                      _buildStatsRow(isDark),
                      const SizedBox(height: 16),
                      _buildPlanCard(isDark),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'TrueNikah Features',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _FeatureTile(
                      icon: Icons.group_outlined,
                      iconBg: const Color(0xffEEE7FF),
                      iconColor: const Color(0xff7C3AED),
                      title: 'Guardian Management',
                      subtitle: 'View guardian notes and son chats',
                      onTap: _openGuardianManagement,
                    ),
                    const SizedBox(height: 12),
                    _FeatureTile(
                      icon: Icons.verified_outlined,
                      iconBg: const Color(0xffD9FBE9),
                      iconColor: const Color(0xff16A34A),
                      title: 'Vouched Members',
                      subtitle: 'Share vouch links and review requests.',
                      onTap: _openVouchedUsers,
                    ),
                    const SizedBox(height: 12),
                    _FeatureTile(
                      icon: Icons.security_outlined,
                      iconBg: const Color(0xffFFE8EE),
                      iconColor: const Color(0xffE11D48),
                      title: 'Profile Status',
                      subtitle: 'Red flags and green flags',
                      onTap: _openProfileStatus,
                    ),
                    const SizedBox(height: 12),
                    _FeatureTile(
                      icon: Icons.handshake_outlined,
                      iconBg: const Color(0xffFCE7F3),
                      iconColor: const Color(0xffDB2777),
                      title: 'No Dowry Pledge',
                      subtitle: 'Public pledge and badge',
                      onTap: _openNoDowryPledge,
                    ),
                    const SizedBox(height: 12),
                    _FeatureTile(
                      icon: Icons.workspace_premium_outlined,
                      iconBg: const Color(0xffFFF1D6),
                      iconColor: const Color(0xffD97706),
                      title: 'Recently Visited',
                      subtitle: 'Profiles you viewed recently',
                      onTap: _openRecentlyVisitedProfiles,
                    ),
                    const SizedBox(height: 18),
                    _FeatureTile(
                      icon: Icons.tune_outlined,
                      iconBg: const Color(0xffFDE7F0),
                      iconColor: const Color(0xffE91E63),
                      title: 'Pickiness Test',
                      subtitle: 'Estimate match pool and appeal',
                      onTap: _openPickinessTest,
                    ),
                    const SizedBox(height: 12),
                    _FeatureTile(
                      icon: Icons.auto_awesome_outlined,
                      iconBg: const Color(0xffE0F2FE),
                      iconColor: const Color(0xff2563EB),
                      title: 'Mutual Spark',
                      subtitle: 'Preview matched profiles HM14 and HM2611',
                      onTap: _openMutualSparkPreview,
                    ),
                    const SizedBox(height: 12),
                    _FeatureTile(
                      icon: Icons.forum_outlined,
                      iconBg: const Color(0xffFCE7F3),
                      iconColor: const Color(0xffDB2777),
                      title: 'Forum',
                      subtitle: 'Browse posts, replies, and live community threads',
                      onTap: _openForumPage,
                    ),
                    const SizedBox(height: 12),
                    _SectionTitle(
                      title: 'Recent Activity',
                      actionText: 'View all',
                      onActionTap: _comingSoon,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    _ActivityCard(
                      title: 'Profile updated',
                      subtitle: 'You edited your photo and bio 2 hours ago.',
                      time: '2h ago',
                      icon: Icons.edit_note,
                      iconColor: const Color(0xffE91E63),
                      iconBg: const Color(0xffFDE7F0),
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _ActivityCard(
                      title: 'New match suggestion',
                      subtitle: '3 profiles matched your preferences today.',
                      time: 'Today',
                      icon: Icons.favorite_border,
                      iconColor: const Color(0xff7C3AED),
                      iconBg: const Color(0xffEEE7FF),
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),
                    _ActivityCard(
                      title: 'Privacy setting saved',
                      subtitle: 'Your visibility preferences were updated successfully.',
                      time: 'Yesterday',
                      icon: Icons.shield_outlined,
                      iconColor: const Color(0xff16A34A),
                      iconBg: const Color(0xffDCFCE7),
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: BottomNavBar(
                isDark: isDark,
                currentIndex: 2,
                onTap: (_) => _comingSoon(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'WELCOME',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      image: _photoUrl() != null
                          ? DecorationImage(
                              fit: BoxFit.cover,
                              image: NetworkImage(_photoUrl()!),
                            )
                          : null,
                    ),
                    child: _photoUrl() == null
                        ? Center(
                            child: Text(
                              _displayName()
                                  .split(' ')
                                  .where((e) => e.isNotEmpty)
                                  .map((e) => e[0])
                                  .take(2)
                                  .join()
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assalamualaikum',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _displayName(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _openMyProfile,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          minimumSize: const Size(0, 34),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 16, color: primary),
                        label: const Text(
                          'Edit profile',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _MiniInfo(label: 'ID', value: _matriId()),
              _MiniInfo(label: 'GENDER', value: _gender()),
              _MiniInfo(label: 'AGE', value: _age()),
              _MiniInfo(label: 'RELIGION', value: _religion()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: '0',
            label: 'Views',
            icon: Icons.visibility_outlined,
            iconColor: Color(0xff2563EB),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: '9',
            label: 'Shortlist',
            icon: Icons.star_border,
            iconColor: Color(0xffF59E0B),
            onTap: _openShortlistedProfiles,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: '1',
            label: 'Interests',
            icon: Icons.favorite_border,
            iconColor: Color(0xffEC4899),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: '24',
            label: 'Matches',
            icon: Icons.auto_awesome_outlined,
            iconColor: Color(0xffA855F7),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.10) : const Color(0xffE5E7EB),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.grey.shade700,
                  Colors.grey.shade500,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.star_border, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Free Plan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'You are on free plan',
                  style: TextStyle(
                    fontSize: 13,
                    color: textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff6B7280), Color(0xff9CA3AF)],
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: TextButton.icon(
              onPressed: _comingSoon,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                foregroundColor: Colors.white,
              ),
              icon: const Text(
                'Upgrade',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              label: const Icon(Icons.arrow_forward, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final String label;
  final String value;

  const _MiniInfo({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
        ),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffECE9F3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xff111827),
              height: 1.0,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff374151),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) {
      return card;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: card,
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffECE9F3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xff111827),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: isDark ? Colors.white70 : const Color(0xff6B7280),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.chevron_right,
              color: isDark ? Colors.white54 : const Color(0xff9CA3AF),
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool isDark;

  const _ActivityCard({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffECE9F3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xff111827),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : const Color(0xff6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white54 : const Color(0xff9CA3AF),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String actionText;
  final VoidCallback onActionTap;
  final bool isDark;

  const _SectionTitle({
    required this.title,
    required this.actionText,
    required this.onActionTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xff111827),
          ),
        ),
        TextButton(
          onPressed: onActionTap,
          child: Text(
            actionText,
            style: const TextStyle(
              color: Color(0xffE91E63),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}