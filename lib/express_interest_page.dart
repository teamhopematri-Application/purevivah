import 'package:flutter/material.dart';

import 'member_profile_api_service.dart';
import 'member_profile_page.dart';
import 'search_page.dart';

const _interestAccent = Color(0xffE91E63);

class ExpressInterestPage extends StatefulWidget {
  const ExpressInterestPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<ExpressInterestPage> createState() => _ExpressInterestPageState();
}

class _ExpressInterestPageState extends State<ExpressInterestPage> {
  static const _pageSize = 20;

  final _api = MemberProfileApiService();
  List<Map<String, dynamic>> _profiles = [];
  int _activeTab = 0;
  int _page = 1;
  int _total = 0;
  int _requestId = 0;
  bool _loading = true;
  String? _error;

  int get _pageCount => (_total / _pageSize).ceil().clamp(1, 1 << 31).toInt();

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab.clamp(0, 1).toInt();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    final requestId = ++_requestId;
    final tab = _activeTab;
    final page = _page;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = tab == 0
          ? await _api.fetchInterestsSent(page)
          : await _api.fetchInterestsReceived(page);
      final rawProfiles = response['profiles'];
      final profiles = rawProfiles is List
          ? rawProfiles
                .whereType<Map>()
                .map((profile) => Map<String, dynamic>.from(profile))
                .where(_hasDisplayName)
                .toList()
          : <Map<String, dynamic>>[];
      final rawTotal = response['total'];
      final total = rawTotal is num
          ? rawTotal.toInt()
          : int.tryParse('$rawTotal') ?? profiles.length;

      if (!mounted || requestId != _requestId) return;
      setState(() {
        _profiles = profiles;
        _total = total;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  bool _hasDisplayName(Map<String, dynamic> profile) {
    final firstName = _interestProfileValue(profile, const [
      'f_name',
      'firstName',
      'first_name',
      'fname',
    ]);
    final lastName = _interestProfileValue(profile, const [
      'l_name',
      'lastName',
      'last_name',
      'lname',
    ]);
    return firstName.isNotEmpty && firstName != '0' && lastName.isNotEmpty;
  }

  void _selectTab(int tab) {
    if (tab == _activeTab) return;
    setState(() {
      _activeTab = tab;
      _page = 1;
      _profiles = [];
    });
    _loadProfiles();
  }

  Future<void> _goToPage(int page) async {
    if (_loading || page < 1 || page > _pageCount || page == _page) return;
    setState(() => _page = page);
    await _loadProfiles();
  }

  void _openProfile(Map<String, dynamic> profile) {
    final matriId = _interestProfileValue(profile, const [
      'matri_id',
      'matriId',
    ]);
    if (matriId.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MemberProfilePage(matriId: matriId, initialProfile: profile),
      ),
    );
  }

  void _searchMore() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SearchPage()));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff0B1220)
        : const Color(0xffFFF8FB);
    final surface = isDark ? const Color(0xff13131C) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff64748B);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xffF1DDEA);
    final pageTitle = _activeTab == 0 ? 'Interest Sent' : 'Interest Received';
    final subtitle = _activeTab == 0
        ? 'People you have expressed interest to'
        : 'People who have shown interest in you';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          pageTitle,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.w800),
        ),
        iconTheme: IconThemeData(color: textPrimary),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadProfiles,
            tooltip: 'Refresh interests',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadProfiles,
        color: _interestAccent,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Text(
              subtitle,
              style: TextStyle(color: textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            _InterestTabs(
              activeTab: _activeTab,
              isDark: isDark,
              onChanged: _selectTab,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _InterestSummary(
                    title: 'Total',
                    value: '$_total',
                    icon: Icons.trending_up_rounded,
                    isDark: isDark,
                    surface: surface,
                    border: border,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InterestSummary(
                    title: 'Showing',
                    value: _activeTab == 0 ? 'Sent Interests' : 'Received',
                    icon: _activeTab == 0
                        ? Icons.arrow_forward_rounded
                        : Icons.favorite_border_rounded,
                    isDark: isDark,
                    surface: surface,
                    border: border,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading && _profiles.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 58),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _InterestMessageState(
                icon: Icons.cloud_off_outlined,
                title: 'Could not load interests',
                message: _error!,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                onRetry: _loadProfiles,
              )
            else if (_profiles.isEmpty)
              _InterestMessageState(
                icon: Icons.favorite_border_rounded,
                title: 'No interests found',
                message: _activeTab == 0
                    ? 'You have not sent any interests yet.'
                    : 'You have not received any interests yet.',
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                onRetry: _searchMore,
                actionLabel: 'Explore profiles',
              )
            else ...[
              for (final profile in _profiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _InterestProfileCard(
                    profile: profile,
                    isSent: _activeTab == 0,
                    isDark: isDark,
                    surface: surface,
                    border: border,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    onOpen: () => _openProfile(profile),
                    onSearch: _searchMore,
                  ),
                ),
              if (_pageCount > 1)
                _InterestPagination(
                  page: _page,
                  pageCount: _pageCount,
                  isDark: isDark,
                  onPrevious: () => _goToPage(_page - 1),
                  onNext: () => _goToPage(_page + 1),
                ),
            ],
            if (_loading && _profiles.isNotEmpty)
              const LinearProgressIndicator(minHeight: 2),
          ],
        ),
      ),
    );
  }
}

String _interestProfileValue(Map<String, dynamic> profile, List<String> keys) {
  for (final key in keys) {
    final value = profile[key];
    if (value != null && '$value'.trim().isNotEmpty) return '$value'.trim();
  }
  return '';
}

String _interestInitials(String name) => name
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part[0].toUpperCase())
    .join();

class _InterestTabs extends StatelessWidget {
  const _InterestTabs({
    required this.activeTab,
    required this.isDark,
    required this.onChanged,
  });

  final int activeTab;
  final bool isDark;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final inactive = isDark ? Colors.white70 : const Color(0xff475569);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.045)
            : const Color(0xffFFF0F6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffF4D9E5),
        ),
      ),
      child: Row(
        children: [
          _InterestTabButton(
            label: 'Sent',
            icon: Icons.arrow_forward_rounded,
            selected: activeTab == 0,
            inactiveColor: inactive,
            onTap: () => onChanged(0),
          ),
          _InterestTabButton(
            label: 'Received',
            icon: Icons.favorite_border_rounded,
            selected: activeTab == 1,
            inactiveColor: inactive,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _InterestTabButton extends StatelessWidget {
  const _InterestTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.inactiveColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: selected ? _interestAccent : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : inactiveColor,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : inactiveColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _InterestSummary extends StatelessWidget {
  const _InterestSummary({
    required this.title,
    required this.value,
    required this.icon,
    required this.isDark,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool isDark;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 76),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _interestAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: _interestAccent, size: 20),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: TextStyle(color: textSecondary, fontSize: 11)),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _InterestProfileCard extends StatelessWidget {
  const _InterestProfileCard({
    required this.profile,
    required this.isSent,
    required this.isDark,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.onOpen,
    required this.onSearch,
  });

  final Map<String, dynamic> profile;
  final bool isSent;
  final bool isDark;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onOpen;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final firstName = _interestProfileValue(profile, const [
      'f_name',
      'firstName',
      'first_name',
      'fname',
    ]);
    final lastName = _interestProfileValue(profile, const [
      'l_name',
      'lastName',
      'last_name',
      'lname',
    ]);
    final name = '$firstName $lastName'.trim();
    final matriId = _interestProfileValue(profile, const [
      'matri_id',
      'matriId',
    ]);
    final age = _interestProfileValue(profile, const ['age']);
    final height = _interestProfileValue(profile, const ['height']);
    final gender = _interestProfileValue(profile, const ['gender']);
    final city = _interestProfileValue(profile, const ['city_name', 'city']);
    final state = _interestProfileValue(profile, const ['state_name', 'state']);
    final education = _interestProfileValue(profile, const [
      'highest_edu',
      'education',
    ]);
    final occupation = _interestProfileValue(profile, const [
      'occupation_name',
      'occupation',
    ]);
    final verified = _interestProfileValue(profile, const [
      'is_mobile_verified',
      'verified',
    ]).toLowerCase();
    final isVerified = verified == '1' || verified == 'true';
    final location = [
      city,
      state,
    ].where((value) => value.isNotEmpty).join(', ');
    final details = [
      if (location.isNotEmpty) (Icons.location_on_outlined, location),
      if (education.isNotEmpty || occupation.isNotEmpty)
        (
          Icons.work_outline_rounded,
          [
            education,
            occupation,
          ].where((value) => value.isNotEmpty).join(' • '),
        ),
      if (height.isNotEmpty || gender.isNotEmpty)
        (
          Icons.straighten_rounded,
          [height, gender].where((value) => value.isNotEmpty).join(' • '),
        ),
    ];

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: _interestAccent.withValues(alpha: 0.12),
                    child: Text(
                      _interestInitials(name),
                      style: const TextStyle(
                        color: _interestAccent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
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
                                age.isEmpty ? firstName : '$firstName, $age',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (isVerified) ...[
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xff10B981),
                                size: 17,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          lastName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: textSecondary, fontSize: 12),
                        ),
                        if (matriId.isNotEmpty)
                          Text(
                            matriId,
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _VerificationBadge(verified: isVerified, isDark: isDark),
                ],
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final detail in details)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(detail.$1, size: 16, color: textSecondary),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            detail.$2,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xff334155),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _interestAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isSent ? 'Sent interest' : 'Received interest',
                      style: const TextStyle(
                        color: _interestAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.visibility_outlined, size: 17),
                    label: const Text('View profile'),
                    style: TextButton.styleFrom(
                      foregroundColor: _interestAccent,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    onPressed: onSearch,
                    tooltip: 'Search more profiles',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.person_search_outlined,
                      color: _interestAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  const _VerificationBadge({required this.verified, required this.isDark});

  final bool verified;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = verified ? const Color(0xff168A68) : const Color(0xffB7791F);
    final text = verified ? 'Verified' : 'Pending';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _InterestPagination extends StatelessWidget {
  const _InterestPagination({
    required this.page,
    required this.pageCount,
    required this.isDark,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int pageCount;
  final bool isDark;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          onPressed: page > 1 ? onPrevious : null,
          tooltip: 'Previous page',
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        const SizedBox(width: 8),
        Text(
          'Page $page of $pageCount',
          style: TextStyle(
            color: isDark ? Colors.white70 : const Color(0xff64748B),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          onPressed: page < pageCount ? onNext : null,
          tooltip: 'Next page',
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );
}

class _InterestMessageState extends StatelessWidget {
  const _InterestMessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.textPrimary,
    required this.textSecondary,
    this.onRetry,
    this.actionLabel,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback? onRetry;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 18),
    child: Column(
      children: [
        Icon(icon, size: 48, color: _interestAccent),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: textSecondary, height: 1.4),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: _interestAccent,
              foregroundColor: Colors.white,
            ),
            icon: Icon(
              actionLabel == null
                  ? Icons.refresh_rounded
                  : Icons.auto_awesome_rounded,
            ),
            label: Text(actionLabel ?? 'Try again'),
          ),
        ],
      ],
    ),
  );
}
