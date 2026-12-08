import 'package:flutter/material.dart';

import 'member_profile_api_service.dart';
import 'member_profile_page.dart';

const Color kShortlistAccent = Color(0xffE91E63);

class ShortlistLivePage extends StatefulWidget {
  const ShortlistLivePage({super.key});

  @override
  State<ShortlistLivePage> createState() => _ShortlistLivePageState();
}

class _ShortlistLivePageState extends State<ShortlistLivePage> {
  static const _pageSize = 20;

  final _api = MemberProfileApiService();
  List<Map<String, dynamic>> _profiles = [];
  int _page = 1;
  int _total = 0;
  bool _isLoading = true;
  String? _error;

  int get _pageCount => (_total / _pageSize).ceil();

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _api.fetchShortlist(_page);
      final rawProfiles = response['profiles'];
      final profiles = rawProfiles is List
          ? rawProfiles
                .whereType<Map>()
                .map((profile) => Map<String, dynamic>.from(profile))
                .where((profile) => _profileName(profile).isNotEmpty)
                .toList()
          : <Map<String, dynamic>>[];
      final rawTotal = response['total'];
      final total = rawTotal is num
          ? rawTotal.toInt()
          : int.tryParse('$rawTotal') ?? profiles.length;

      if (!mounted) return;
      setState(() {
        _profiles = profiles;
        _total = total;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _removeProfile(Map<String, dynamic> profile) async {
    final matriId = _profileValue(profile, const ['matri_id', 'matriId']);
    if (matriId.isEmpty) return;

    try {
      await _api.toggleShortlist(matriId);
      if (!mounted) return;
      final loadPreviousPage = _profiles.length == 1 && _page > 1;
      setState(() {
        _profiles.removeWhere(
          (item) =>
              _profileValue(item, const ['matri_id', 'matriId']) == matriId,
        );
        if (_total > 0) _total--;
        if (loadPreviousPage) _page--;
      });
      if (loadPreviousPage) await _loadProfiles();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile removed from your shortlist.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove profile: $error')),
      );
    }
  }

  void _openProfile(Map<String, dynamic> profile) {
    final matriId = _profileValue(profile, const ['matri_id', 'matriId']);
    if (matriId.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MemberProfilePage(matriId: matriId, initialProfile: profile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff0F172A)
        : const Color(0xffFFF8FB);
    final surface = isDark ? const Color(0xff182235) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.09)
        : const Color(0xffECE9F3);
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Shortlisted Profiles',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.w800),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: RefreshIndicator(
        onRefresh: _loadProfiles,
        color: kShortlistAccent,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Your shortlist',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (!_isLoading && _error == null)
                  Text(
                    '$_total ${_total == 1 ? 'profile' : 'profiles'}',
                    style: TextStyle(
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (_isLoading && _profiles.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 64),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ShortlistMessageState(
                icon: Icons.cloud_off_outlined,
                title: 'Could not load your shortlist',
                message: _error!,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                onRetry: _loadProfiles,
              )
            else if (_profiles.isEmpty)
              _ShortlistMessageState(
                icon: Icons.bookmark_border_rounded,
                title: 'Your shortlist is empty',
                message: 'Profiles you save will appear here.',
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              )
            else ...[
              for (final profile in _profiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ShortlistProfileCard(
                    profile: profile,
                    surface: surface,
                    border: border,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    onOpen: () => _openProfile(profile),
                    onRemove: () => _removeProfile(profile),
                  ),
                ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _page > 1
                        ? () {
                            setState(() => _page--);
                            _loadProfiles();
                          }
                        : null,
                    tooltip: 'Previous page',
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(
                    'Page $_page of $_pageCount',
                    style: TextStyle(
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: _page < _pageCount
                        ? () {
                            setState(() => _page++);
                            _loadProfiles();
                          }
                        : null,
                    tooltip: 'Next page',
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ],
            if (_isLoading && _profiles.isNotEmpty)
              const LinearProgressIndicator(minHeight: 2),
          ],
        ),
      ),
    );
  }
}

String _profileValue(Map<String, dynamic> profile, List<String> keys) {
  for (final key in keys) {
    final value = profile[key];
    if (value != null && '$value'.trim().isNotEmpty) return '$value'.trim();
  }
  return '';
}

String _profileName(Map<String, dynamic> profile) =>
    _profileValue(profile, const ['name', 'full_name', 'fullname']);

String _profileInitials(String name) => name
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part[0].toUpperCase())
    .join();

class _ShortlistProfileCard extends StatelessWidget {
  const _ShortlistProfileCard({
    required this.profile,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.onOpen,
    required this.onRemove,
  });

  final Map<String, dynamic> profile;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final name = _profileName(profile);
    final matriId = _profileValue(profile, const ['matri_id', 'matriId']);
    final age = _profileValue(profile, const ['age']);
    final height = _profileValue(profile, const ['height']);
    final gender = _profileValue(profile, const ['gender']);
    final city = _profileValue(profile, const ['city_name', 'city']);
    final state = _profileValue(profile, const ['state_name', 'state']);
    final occupation = _profileValue(profile, const [
      'occupation_name',
      'occupation',
    ]);
    final location = [
      city,
      state,
    ].where((value) => value.isNotEmpty).join(', ');
    final facts = [
      if (age.isNotEmpty) '$age yrs',
      if (height.isNotEmpty) height,
      if (gender.isNotEmpty) gender,
    ];
    final verification = _profileValue(profile, const [
      'is_verified',
      'verified',
      'verification_status',
    ]).toLowerCase();
    final isVerified =
        verification == '1' ||
        verification == 'true' ||
        verification == 'verified';

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: kShortlistAccent.withValues(alpha: 0.12),
                    child: Text(
                      _profileInitials(name),
                      style: const TextStyle(
                        color: kShortlistAccent,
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
                                name,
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
                                color: Color(0xff168A68),
                                size: 17,
                              ),
                            ],
                          ],
                        ),
                        if (matriId.isNotEmpty)
                          Text(
                            'ID: $matriId',
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    tooltip: 'Remove from shortlist',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.bookmark_remove_outlined,
                      color: kShortlistAccent,
                    ),
                  ),
                ],
              ),
              if (facts.isNotEmpty ||
                  location.isNotEmpty ||
                  occupation.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 7,
                  children: [
                    for (final fact in facts)
                      _ProfileFact(
                        icon: Icons.person_outline_rounded,
                        text: fact,
                        color: textSecondary,
                      ),
                    if (location.isNotEmpty)
                      _ProfileFact(
                        icon: Icons.location_on_outlined,
                        text: location,
                        color: textSecondary,
                      ),
                    if (occupation.isNotEmpty)
                      _ProfileFact(
                        icon: Icons.work_outline_rounded,
                        text: occupation,
                        color: textSecondary,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: const Text('View profile'),
                  style: TextButton.styleFrom(
                    foregroundColor: kShortlistAccent,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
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

class _ProfileFact extends StatelessWidget {
  const _ProfileFact({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: color),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          style: TextStyle(color: color, fontSize: 12),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

class _ShortlistMessageState extends StatelessWidget {
  const _ShortlistMessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.textPrimary,
    required this.textSecondary,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 58, horizontal: 20),
    child: Column(
      children: [
        Icon(icon, color: kShortlistAccent, size: 42),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: textSecondary, height: 1.4),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ],
    ),
  );
}
