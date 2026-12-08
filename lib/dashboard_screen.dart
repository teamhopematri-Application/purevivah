import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'dowry_api_service.dart';
import 'widgets/app_top_bar.dart';
import 'widgets/bottom_nav_bar.dart';
import 'guardian_management_screen.dart';
import 'profile_status_screen.dart';
import 'no_dowry_pledge_page.dart';
import 'vouched_users_screen.dart';
import 'shortlist_live_page.dart';
import 'recently_visited_profiles_screen.dart';
import 'pickiness_test_summary_page.dart';
import 'mutual_spark_page.dart';
import 'profile_page.dart';
import 'matches.dart';
import 'search_page.dart';
import 'forum_page.dart';
import 'express_interest_page.dart';
import 'messaging_page.dart';
import 'member_profile_api_service.dart';
import 'notifications_page.dart';
import 'membership_api_service.dart';
import 'membership_plans_page.dart';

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
  final MembershipApiService _membershipApi = MembershipApiService();
  final DowryApiService _dowryApiService = DowryApiService();
  final MemberProfileApiService _memberProfileApi = MemberProfileApiService();

  bool _loading = true;
  bool _dowryStatusLoading = true;
  String _dowryStatus = 'none';
  Map<String, dynamic> _profile = {};
  List<Map<String, dynamic>> _recentNotifications = [];
  String _currentPlanName = 'Free Membership';
  String? _currentPlanExpiry;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadRecentNotifications();
    _loadCurrentPlan();
  }

  Future<void> _loadCurrentPlan() async {
    try {
      final response = await _membershipApi.fetchMySubscription();
      final subscription = response['subscription'] is Map
          ? Map<String, dynamic>.from(response['subscription'] as Map)
          : null;
      final plan = response['plan'] is Map
          ? Map<String, dynamic>.from(response['plan'] as Map)
          : null;
      final name = (subscription?['plan_name'] ?? plan?['plan_name'] ?? 'Free')
          .toString();
      final displayName = name.toLowerCase().contains('till nikah')
          ? '10-Year Access'
          : name.toLowerCase() == 'free'
          ? 'Free Membership'
          : name;
      if (!mounted) return;
      setState(() {
        _currentPlanName = displayName;
        _currentPlanExpiry = subscription?['expiry_date']?.toString();
      });
    } catch (error) {
      debugPrint('Could not load current membership plan: $error');
    }
  }

  Future<void> _openMembershipPlans() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MembershipPlansPage()));
    if (mounted) await _loadCurrentPlan();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    final data = await _authService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _profile = data;
      _loading = false;
    });
    if (_gender().trim().toLowerCase() == 'male') {
      await _loadDowryStatus();
    } else if (mounted) {
      setState(() => _dowryStatusLoading = false);
    }
  }

  Future<void> _loadDowryStatus() async {
    try {
      final status = await _dowryApiService.fetchStatus();
      if (mounted) setState(() => _dowryStatus = status.status);
    } catch (error) {
      debugPrint('Could not load No Dowry status: $error');
    } finally {
      if (mounted) setState(() => _dowryStatusLoading = false);
    }
  }

  Future<void> _loadRecentNotifications() async {
    try {
      final response = await _memberProfileApi.fetchNotifications();
      final raw = response['notifications'];
      if (!mounted) return;
      setState(() {
        _recentNotifications = raw is List
            ? raw.whereType<Map>().map(Map<String, dynamic>.from).toList()
            : [];
      });
    } catch (error) {
      debugPrint('Could not load recent notifications: $error');
    }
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Coming soon')));
  }

  void _openVouchedUsers() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const VouchedUsersScreen()));
  }

  void _openGuardianManagement() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const GuardianManagementScreen()));
  }

  void _openProfileStatus() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ProfileStatusScreen()));
  }

  Future<void> _openNoDowryPledge() async {
    final ignored = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const NoDowryPledgePage()),
    );
    if (ignored == true && mounted) {
      setState(() => _dowryStatus = 'ignored');
    }
  }

  void _openShortlistedProfiles() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ShortlistLivePage()));
  }

  void _openExpressInterests() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ExpressInterestPage()));
  }

  void _openRecentlyVisitedProfiles() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RecentlyVisitedProfilesScreen()),
    );
  }

  void _openMyProfile() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ProfilePage(profile: _profile)));
  }

  void _openMatches() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MatchesScreen()));
  }

  void _openSearchPage() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SearchPage()));
  }

  void _openNotifications() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const NotificationsPage()));
  }

  void _openPickinessTest() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const PickinessTestSummaryPage()));
  }

  void _openMutualSparkPreview() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MutualSparkPage()));
  }

  void _openForumPage() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ForumPage()));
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
                      onNotificationTap: _openNotifications,
                    ),
                    const SizedBox(height: 18),
                    if (_loading)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : cardBorder,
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
                      iconBg: const Color(0xffD9FBE9),
                      iconColor: const Color(0xff16845B),
                      title: 'Guardian Management',
                      subtitle: 'Invite and manage trusted family members.',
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
                    if (!_dowryStatusLoading &&
                        _gender().trim().toLowerCase() == 'male' &&
                        _dowryStatus != 'ignored') ...[
                      const SizedBox(height: 12),
                      _FeatureTile(
                        icon: Icons.handshake_outlined,
                        iconBg: const Color(0xffFCE7F3),
                        iconColor: const Color(0xffDB2777),
                        title: 'No Dowry Pledge',
                        subtitle: 'Public pledge and badge',
                        onTap: _openNoDowryPledge,
                      ),
                    ],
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
                      subtitle: 'Your two-way interest connections',
                      onTap: _openMutualSparkPreview,
                    ),
                    const SizedBox(height: 12),
                    _FeatureTile(
                      icon: Icons.forum_outlined,
                      iconBg: const Color(0xffFCE7F3),
                      iconColor: const Color(0xffDB2777),
                      title: 'Forum',
                      subtitle:
                          'Browse posts, replies, and live community threads',
                      onTap: _openForumPage,
                    ),
                    const SizedBox(height: 12),
                    _SectionTitle(
                      title: 'Recent Activity',
                      actionText: 'View all',
                      onActionTap: _openNotifications,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    if (_recentNotifications.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No recent alerts',
                          style: TextStyle(color: Theme.of(context).hintColor),
                        ),
                      )
                    else
                      ..._recentNotifications.take(3).map((notification) {
                        final type = notification['type']?.toString() ?? '';
                        final iconColor = type.contains('interest')
                            ? const Color(0xffD6336C)
                            : type.contains('chat')
                            ? const Color(0xff2563EB)
                            : const Color(0xff0F766E);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ActivityCard(
                            title:
                                notification['message']?.toString() ??
                                'New notification',
                            subtitle: type.replaceAll('_', ' '),
                            time:
                                notification['time']?.toString() ?? 'Recently',
                            icon: type.contains('interest')
                                ? Icons.favorite_border
                                : type.contains('chat')
                                ? Icons.chat_bubble_outline
                                : Icons.notifications_none,
                            iconColor: iconColor,
                            iconBg: iconColor.withValues(alpha: 0.12),
                            isDark: isDark,
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: BottomNavBar(
                isDark: isDark,
                currentIndex: 2,
                onTap: (index) {
                  if (index == 0) {
                    _openMatches();
                  } else if (index == 1) {
                    _openSearchPage();
                  } else if (index == 3) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MessagingPage()),
                    );
                  } else if (index == 4) {
                    _openNotifications();
                  } else if (index != 2) {
                    _comingSoon();
                  }
                },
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
                      style: TextStyle(color: Colors.white, fontSize: 14),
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: const Size(0, 34),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: primary,
                        ),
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
            isDark: isDark,
            value: '0',
            label: 'Profile views',
            icon: Icons.visibility_outlined,
            iconColor: const Color(0xff2563EB),
            onTap: _comingSoon,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            isDark: isDark,
            value: '9',
            label: 'View shortlist',
            icon: Icons.star_border,
            iconColor: const Color(0xffF59E0B),
            onTap: _openShortlistedProfiles,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            isDark: isDark,
            value: '1',
            label: 'View interests',
            icon: Icons.favorite_border,
            iconColor: const Color(0xffEC4899),
            onTap: _openExpressInterests,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            isDark: isDark,
            value: '24',
            label: 'View matches',
            icon: Icons.auto_awesome_outlined,
            iconColor: const Color(0xffA855F7),
            onTap: _openMatches,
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
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : const Color(0xffE5E7EB),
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
                colors: [Colors.grey.shade700, Colors.grey.shade500],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.star_border, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentPlanName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _currentPlanExpiry == null
                      ? 'Your current membership'
                      : 'Active until ${_currentPlanExpiry!}',
                  style: TextStyle(fontSize: 13, color: textMuted),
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
              onPressed: _openMembershipPlans,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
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

  const _MiniInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.white, fontSize: 13),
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
            style: const TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final bool isDark;
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  const _StatCard({
    required this.isDark,
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffECE9F3),
        ),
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
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xff111827),
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Icon(icon, size: 17, color: iconColor),
          const SizedBox(height: 2),
          Tooltip(
            message: label,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              softWrap: true,
              style: TextStyle(
                fontSize: 10,
                height: 1.15,
                color: isDark ? Colors.white70 : const Color(0xff374151),
              ),
            ),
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
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xffECE9F3),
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
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffECE9F3),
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
