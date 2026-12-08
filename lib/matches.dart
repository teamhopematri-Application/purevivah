import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'auth_service.dart';
import 'interest_message_dialog.dart';
import 'member_profile_api_service.dart';
import 'member_profile_page.dart';
import 'messaging_page.dart';
import 'notifications_page.dart';
import 'search_page.dart';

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
  static const int _pageSize = 9;

  late final TabController _tabController;
  int _currentBottomIndex = 0;
  final AuthService _authService = AuthService();
  final MemberProfileApiService _memberProfileApi = MemberProfileApiService();
  List<MatchProfile> _activeProfiles = [];
  int _oneWayTotal = 0;
  int _twoWayTotal = 0;
  int _currentPage = 1;
  int _requestId = 0;
  int _lastTabIndex = 0;
  bool _loading = true;
  String? _error;
  String? _sendingInterestId;

  int get _totalMatches =>
      _tabController.index == 0 ? _oneWayTotal : _twoWayTotal;
  int get _totalPages =>
      (_totalMatches / _pageSize).ceil().clamp(1, 1 << 31).toInt();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadMatches();
    _loadOtherTabTotal();
  }

  void _handleTabChange() {
    if (!mounted) return;
    if (_tabController.index != _lastTabIndex) {
      _lastTabIndex = _tabController.index;
      _currentPage = 1;
      _loadMatches();
    }
    setState(() {});
  }

  Future<Map<String, dynamic>> _requestMatches({
    required int tabIndex,
    required int page,
    required int limit,
  }) async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again to view matches.');
    }
    final endpoint = tabIndex == 0 ? 'one-way-matches' : 'two-way-matches';
    final uri = Uri.parse(
      '${AppConfig.apiBaseUrl}/api/$endpoint',
    ).replace(queryParameters: {'page': '$page', 'limit': '$limit'});
    final response = await http
        .get(uri, headers: {'Authorization': 'Bearer $token'})
        .timeout(const Duration(seconds: 15));
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }
    final data = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        (data['message'] ?? 'Could not load matches.').toString(),
      );
    }
    return data;
  }

  Future<void> _loadMatches() async {
    final requestId = ++_requestId;
    final tabIndex = _tabController.index;
    final page = _currentPage;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _requestMatches(
        tabIndex: tabIndex,
        page: page,
        limit: _pageSize,
      );
      final rawMatches = data['matches'];
      final profiles = rawMatches is List
          ? rawMatches
                .whereType<Map>()
                .map(
                  (item) => MatchProfile.fromJson(
                    Map<String, dynamic>.from(item),
                    oneWay: tabIndex == 0,
                  ),
                )
                .toList()
          : <MatchProfile>[];
      final total =
          int.tryParse(data['total']?.toString() ?? '') ?? profiles.length;
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _activeProfiles = profiles;
        if (tabIndex == 0) {
          _oneWayTotal = total;
        } else {
          _twoWayTotal = total;
        }
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _loadOtherTabTotal() async {
    try {
      final data = await _requestMatches(tabIndex: 1, page: 1, limit: 1);
      if (!mounted) return;
      setState(
        () => _twoWayTotal = int.tryParse(data['total']?.toString() ?? '') ?? 0,
      );
    } catch (_) {
      // The active tab still loads independently if the other endpoint is unavailable.
    }
  }

  void _showActionMessage(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$action is not available in the Flutter app yet.'),
      ),
    );
  }

  Future<void> _sendInterest(MatchProfile profile) async {
    if (profile.id == 'Member ID unavailable') {
      _showActionMessage('This profile does not have a Matri ID');
      return;
    }
    final message = await showInterestMessageDialog(context);
    if (message == null || !mounted) return;

    setState(() => _sendingInterestId = profile.id);
    try {
      final response = await _memberProfileApi.sendInterest(
        matriId: profile.id,
        message: message,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message']?.toString() ?? 'Interest sent.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _sendingInterestId = null);
    }
  }

  Future<void> _goToPage(int page) async {
    if (page < 1 || page > _totalPages || page == _currentPage) return;
    setState(() => _currentPage = page);
    await _loadMatches();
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
            RefreshIndicator(
              onRefresh: _loadMatches,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildTopBar(isDark),
                        const SizedBox(height: 14),
                        _buildIntroCard(isDark),
                        const SizedBox(height: 14),
                        _buildStatsStrip(isDark),
                        const SizedBox(height: 16),
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: CircularProgressIndicator(color: primary),
                            ),
                          )
                        else if (_error != null)
                          _buildMessageState(
                            icon: Icons.cloud_off_outlined,
                            title: 'Could not load matches',
                            message: _error!,
                            actionLabel: 'Retry',
                            onAction: _loadMatches,
                          )
                        else if (_activeProfiles.isEmpty)
                          _buildMessageState(
                            icon: Icons.favorite_border_rounded,
                            title: 'No matches found',
                            message:
                                'There are no profiles to show on this page yet.',
                          )
                        else ...[
                          ..._activeProfiles.map(
                            (profile) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _MatchCard(
                                profile: profile,
                                isDark: isDark,
                                onViewProfile: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => MemberProfilePage(
                                      matriId: profile.id,
                                      initialProfile: {
                                        'matri_id': profile.id,
                                        'firstName': profile.name,
                                        'age': profile.age,
                                        'location': profile.location,
                                        'profession': profile.profession,
                                        'religion': profile.religion,
                                        'height': profile.height,
                                        'photo_url': profile.imageUrl,
                                        'verified': profile.verified,
                                      },
                                    ),
                                  ),
                                ),
                                sendingInterest:
                                    _sendingInterestId == profile.id,
                                onSendInterest: () => _sendInterest(profile),
                                onStartChat: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => MessagingPage(
                                      initialMatriId: profile.id,
                                      initialName: profile.name,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_totalPages > 1) _buildPagination(isDark),
                        ],
                      ]),
                    ),
                  ),
                ],
              ),
            ),

            // Improved bottom nav
            Align(
              alignment: Alignment.bottomCenter,
              child: _ImprovedBottomBar(
                isDark: isDark,
                currentIndex: _currentBottomIndex,
                onTap: (index) {
                  if (index == 1) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SearchPage()),
                    );
                  } else if (index == 2) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  } else if (index == 3) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MessagingPage()),
                    );
                  } else if (index == 4) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NotificationsPage(),
                      ),
                    );
                  } else if (index == 0) {
                    setState(() => _currentBottomIndex = index);
                  } else {
                    _showActionMessage('This section is not available yet.');
                  }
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
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Back to dashboard',
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        Text(
          'Matches',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : textDark,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: _loading ? null : _loadMatches,
          tooltip: 'Refresh matches',
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }

  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, size: 42, color: textMuted),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: textMuted),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 14),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ],
      ),
    );
  }

  Widget _buildPagination(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.filledTonal(
            onPressed: _currentPage > 1 && !_loading
                ? () => _goToPage(_currentPage - 1)
                : null,
            tooltip: 'Previous page',
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          const SizedBox(width: 10),
          Text(
            'Page $_currentPage of $_totalPages',
            style: TextStyle(
              color: isDark ? Colors.white70 : textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filledTonal(
            onPressed: _currentPage < _totalPages && !_loading
                ? () => _goToPage(_currentPage + 1)
                : null,
            tooltip: 'Next page',
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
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
              color: isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : const Color(0xffFFF3F8),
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
              unselectedLabelColor: isDark
                  ? Colors.white70
                  : const Color(0xff334155),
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
                        '$_oneWayTotal',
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
                        '$_twoWayTotal',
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
        color: active
            ? Colors.white.withValues(alpha: 0.26)
            : const Color(0xffFCE7F3),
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
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            isDark: isDark,
            icon: Icons.trending_up_rounded,
            title: 'Total',
            value: '$_totalMatches',
            gradient: const [Color(0xffFF4D8D), Color(0xffE91E63)],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            isDark: isDark,
            icon: Icons.verified_user_outlined,
            title: 'Showing',
            value: _tabController.index == 0
                ? 'Preference\nBased'
                : 'Mutual\nInterest',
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
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffF1DDEA),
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
          ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchProfile profile;
  final bool isDark;
  final VoidCallback onViewProfile;
  final VoidCallback onSendInterest;
  final bool sendingInterest;
  final VoidCallback onStartChat;

  const _MatchCard({
    required this.profile,
    required this.isDark,
    required this.onViewProfile,
    required this.onSendInterest,
    required this.sendingInterest,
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
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffF1DDEA),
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      width: 126,
                      height: 126,
                      child: profile.imageUrl == null
                          ? const ColoredBox(
                              color: Color(0xffFCE7F3),
                              child: Icon(
                                Icons.person_outline_rounded,
                                size: 44,
                                color: Color(0xffBE185D),
                              ),
                            )
                          : Image.network(
                              profile.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const ColoredBox(
                                    color: Color(0xffFCE7F3),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      size: 44,
                                      color: Color(0xffBE185D),
                                    ),
                                  ),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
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
                            '${profile.name}${profile.age == null ? '' : ', ${profile.age}'}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xff111827),
                            ),
                          ),
                        ),
                        if (profile.verified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified,
                            color: Color(0xff10B981),
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.id,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white60
                            : const Color(0xff64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _infoRow(
                      Icons.location_on_outlined,
                      profile.location,
                      isDark,
                    ),
                    const SizedBox(height: 4),
                    _infoRow(
                      Icons.work_outline,
                      [
                        profile.profession,
                        profile.religion,
                      ].where((value) => value.isNotEmpty).join(' • '),
                      isDark,
                    ),
                    const SizedBox(height: 4),
                    _infoRow(Icons.straighten, profile.height, isDark),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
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
                  onPressed: sendingInterest ? null : onSendInterest,
                  icon: sendingInterest
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined),
                  label: Text(sendingInterest ? 'Sending...' : 'Send Interest'),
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
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onViewProfile,
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('View profile'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xffE91E63),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: isDark ? Colors.white54 : const Color(0xff64748B),
        ),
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
      _BottomItemData(
        icon: Icons.chat_bubble_outline,
        label: 'Chat',
        badge: '0',
      ),
      _BottomItemData(icon: Icons.notifications_none, label: 'Activities'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : const Color(0xffEEDDE8),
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
                                  colors: [
                                    Color(0xffFFE4F0),
                                    Color(0xffFFD2E6),
                                  ],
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
                              : (isDark
                                    ? Colors.white60
                                    : const Color(0xff667085)),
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
  const _BottomItemData({required this.icon, required this.label, this.badge});
}

class MatchProfile {
  final String name;
  final int? age;
  final String id;
  final String location;
  final String profession;
  final String religion;
  final String height;
  final int matchPercent;
  final String? imageUrl;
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

  factory MatchProfile.fromJson(
    Map<String, dynamic> json, {
    required bool oneWay,
  }) {
    String text(dynamic value) => value?.toString().trim() ?? '';

    final firstName = text(json['firstName'] ?? json['first_name']);
    final lastName = text(json['lastName'] ?? json['last_name']);
    final rawPhoto = text(json['photo_url'] ?? json['photo']);
    final photoUri = Uri.tryParse(rawPhoto);
    final imageUrl = rawPhoto.isEmpty
        ? null
        : photoUri != null && photoUri.hasScheme
        ? rawPhoto
        : '${AppConfig.apiBaseUrl}/${rawPhoto.replaceFirst(RegExp(r'^/+'), '')}';
    final rawAge = json['age'];
    final rawMatchScore = json['matchScore'] ?? json['match_score'];
    final rawVerified = json['verified'];

    return MatchProfile(
      name:
          [
            firstName,
            lastName,
          ].where((part) => part.isNotEmpty).join(' ').isEmpty
          ? 'Member'
          : [firstName, lastName].where((part) => part.isNotEmpty).join(' '),
      age: rawAge == null ? null : int.tryParse(rawAge.toString()),
      id: text(json['matri_id'] ?? json['id']).isEmpty
          ? 'Member ID unavailable'
          : text(json['matri_id'] ?? json['id']),
      location: text(json['location']).isEmpty
          ? 'Location unavailable'
          : text(json['location']),
      profession: text(json['profession']).isEmpty
          ? 'Profession unavailable'
          : text(json['profession']),
      religion: text(json['religion']).isEmpty
          ? 'Religion unavailable'
          : text(json['religion']),
      height: text(json['height']).isEmpty
          ? 'Height unavailable'
          : text(json['height']),
      matchPercent: rawMatchScore is num
          ? rawMatchScore.round()
          : int.tryParse(text(rawMatchScore)) ?? 0,
      imageUrl: imageUrl,
      verified:
          rawVerified == true ||
          text(rawVerified).toLowerCase() == 'true' ||
          text(rawVerified) == '1',
      oneWay: oneWay,
    );
  }
}
