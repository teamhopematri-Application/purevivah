import 'package:flutter/material.dart';

import 'member_profile_page.dart';
import 'profile_status_api_service.dart';

class ProfileStatusScreen extends StatefulWidget {
  const ProfileStatusScreen({super.key});

  @override
  State<ProfileStatusScreen> createState() => _ProfileStatusScreenState();
}

class _ProfileStatusScreenState extends State<ProfileStatusScreen> {
  static const _pink = Color(0xffE91E63);
  static const _green = Color(0xff16845B);
  static const _red = Color(0xffC8404D);
  static const _purple = Color(0xff7252A6);

  final _api = ProfileStatusApiService();
  ProfileStatusSnapshot? _snapshot;
  String? _loadError;
  String? _loadingDetailsId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final snapshot = await _api.fetchProfiles();
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _viewDetails(ProfileStatusProfile profile) async {
    if (_loadingDetailsId != null) return;
    setState(() => _loadingDetailsId = profile.matriId);
    try {
      final details = await _api.fetchDetails(profile.matriId);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => _ProfileDetailsDialog(
          profile: profile,
          details: details,
          onVisitProfile: () => _visitProfile(profile),
        ),
      );
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _loadingDetailsId = null);
    }
  }

  void _visitProfile(ProfileStatusProfile profile) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemberProfilePage(
          matriId: profile.matriId,
          initialProfile: {'matriId': profile.matriId, 'name': profile.name},
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff111918)
        : const Color(0xffFFF8FB);
    final surface = isDark ? const Color(0xff1B2523) : Colors.white;
    final text = isDark ? const Color(0xffF5F5F4) : const Color(0xff20252B);
    final muted = isDark ? const Color(0xffABB5B2) : const Color(0xff6B7280);
    final snapshot = _snapshot;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: text,
        title: Text(
          'Profile Status',
          style: TextStyle(color: text, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh profile status',
            onPressed: _loading ? null : () => _load(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(showLoading: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            Text(
              'Your reviews at a glance',
              style: TextStyle(color: muted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (snapshot != null) ...[
              _totalsPanel(snapshot.totals, surface, text, isDark),
              const SizedBox(height: 22),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Profiles to review',
                    style: TextStyle(
                      color: text,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (snapshot != null)
                  Text(
                    '${snapshot.profiles.length} profiles',
                    style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading && snapshot == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 44),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_loadError != null && snapshot == null)
              _emptyPanel(
                surface: surface,
                text: text,
                muted: muted,
                message: _loadError!,
                onRetry: () => _load(),
              )
            else if (snapshot?.profiles.isEmpty ?? true)
              _emptyPanel(
                surface: surface,
                text: text,
                muted: muted,
                message: 'No profiles to review yet.',
              )
            else ...[
              if (_loading) const LinearProgressIndicator(minHeight: 2),
              for (final profile in snapshot!.profiles) ...[
                _profileCard(
                  profile: profile,
                  surface: surface,
                  text: text,
                  muted: muted,
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              _reminder(snapshot.totals, surface, isDark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _totalsPanel(
    ProfileStatusTotals totals,
    Color surface,
    Color text,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffF0DDE4),
        ),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _totalChip('Green', totals.green, _green, const Color(0xffE5F4EB)),
          _totalChip('Red', totals.red, _red, const Color(0xffFBE8E5)),
          _totalChip('Notes', totals.notes, _purple, const Color(0xffF0EAF8)),
          _totalChip(
            'Interactions',
            totals.interactions,
            _pink,
            const Color(0xffFCE8EF),
          ),
        ],
      ),
    );
  }

  Widget _totalChip(String label, int value, Color foreground, Color fill) {
    return Container(
      constraints: const BoxConstraints(minWidth: 118),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '$value',
            style: TextStyle(
              color: foreground,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileCard({
    required ProfileStatusProfile profile,
    required Color surface,
    required Color text,
    required Color muted,
    required bool isDark,
  }) {
    final loadingDetails = _loadingDetailsId == profile.matriId;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffECE9F3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: isDark
                    ? const Color(0xff31403D)
                    : const Color(0xffFCE8EF),
                child: Text(
                  profile.name.trim().isEmpty
                      ? '?'
                      : profile.name.trim().characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: _pink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: text,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.matriId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _neutralBadge(isDark),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _metric('Red flags', profile.redFlags, _red, width),
                  _metric('Green flags', profile.greenFlags, _green, width),
                  _metric('Notes', profile.notes, _purple, width),
                  _metric(
                    'Interactions',
                    profile.interactions,
                    const Color(0xff3D6CA8),
                    width,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 16, color: muted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  profile.lastUpdate.isEmpty ? 'Recent' : profile.lastUpdate,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
              TextButton.icon(
                onPressed: loadingDetails ? null : () => _viewDetails(profile),
                icon: loadingDetails
                    ? const SizedBox.square(
                        dimension: 15,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.visibility_outlined, size: 17),
                label: const Text('View details'),
                style: TextButton.styleFrom(foregroundColor: _pink),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, int value, Color color, double width) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _neutralBadge(bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: isDark
          ? Colors.white.withValues(alpha: 0.09)
          : const Color(0xffEFF1F2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      'Neutral',
      style: TextStyle(
        color: isDark ? const Color(0xffD1D6D4) : const Color(0xff5D666B),
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _reminder(ProfileStatusTotals totals, Color surface, bool isDark) {
    final foreground = isDark
        ? const Color(0xffF5D99A)
        : const Color(0xff8C5D12);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff3A3020) : const Color(0xffFFF5DF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? const Color(0xff65522E) : const Color(0xffF2DDAF),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: foreground, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Profile review totals: Green ${totals.green}, Red ${totals.red}, Notes ${totals.notes}.',
              style: TextStyle(color: foreground, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyPanel({
    required Color surface,
    required Color text,
    required Color muted,
    required String message,
    VoidCallback? onRetry,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.manage_search_rounded, size: 34, color: muted),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: text),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
              style: TextButton.styleFrom(foregroundColor: _pink),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileDetailsDialog extends StatelessWidget {
  const _ProfileDetailsDialog({
    required this.profile,
    required this.details,
    required this.onVisitProfile,
  });

  final ProfileStatusProfile profile;
  final ProfileStatusDetails details;
  final VoidCallback onVisitProfile;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = isDark ? Colors.white : const Color(0xff20252B);
    final muted = isDark ? Colors.white70 : const Color(0xff6B7280);
    final surface = isDark ? const Color(0xff17201E) : const Color(0xffFCFCFD);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: isDark ? const Color(0xff111918) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 720, maxHeight: maxHeight),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 16, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profile details',
                          style: TextStyle(
                            color: text,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${profile.name} · ${profile.matriId}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close details',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: text),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 19),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onVisitProfile,
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Visit profile'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xff2563A6),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(19, 8, 19, 18),
                children: [
                  _ReviewDetailsSection(
                    title: 'Green Flags',
                    subtitle: 'Positive signals tied to this member',
                    entries: details.greenFlags,
                    accent: const Color(0xff16845B),
                    icon: Icons.check_circle_outline_rounded,
                    emptyText: 'No green flags.',
                    surface: surface,
                    text: text,
                    muted: muted,
                  ),
                  const SizedBox(height: 14),
                  _ReviewDetailsSection(
                    title: 'Red Flags',
                    subtitle: 'Areas that need attention',
                    entries: details.redFlags,
                    accent: const Color(0xffC8404D),
                    icon: Icons.flag_outlined,
                    emptyText: 'No red flags.',
                    surface: surface,
                    text: text,
                    muted: muted,
                  ),
                  const SizedBox(height: 14),
                  _ReviewDetailsSection(
                    title: 'Notes',
                    subtitle: 'Private internal notes for this member',
                    entries: details.notes,
                    accent: const Color(0xff7252A6),
                    icon: Icons.notes_rounded,
                    emptyText: 'No notes.',
                    surface: surface,
                    text: text,
                    muted: muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewDetailsSection extends StatelessWidget {
  const _ReviewDetailsSection({
    required this.title,
    required this.subtitle,
    required this.entries,
    required this.accent,
    required this.icon,
    required this.emptyText,
    required this.surface,
    required this.text,
    required this.muted,
  });

  final String title;
  final String subtitle;
  final List<ProfileReviewEntry> entries;
  final Color accent;
  final IconData icon;
  final String emptyText;
  final Color surface;
  final Color text;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$title (${entries.length})',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(subtitle, style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            Text(emptyText, style: TextStyle(color: muted, fontSize: 13))
          else
            for (final entry in entries) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 7),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.comments.isEmpty
                          ? 'No comment provided.'
                          : entry.comments,
                      style: TextStyle(color: text, fontSize: 13, height: 1.35),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatTimeAgo(entry.date),
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

String _formatTimeAgo(String rawDate) {
  final date = DateTime.tryParse(rawDate);
  if (date == null) return 'Date unavailable';
  final difference = DateTime.now().difference(date);
  if (difference.isNegative || difference.inMinutes < 60) return 'Just now';
  if (difference.inHours < 24) {
    final hours = difference.inHours;
    return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
  }
  final days = difference.inDays;
  return '$days ${days == 1 ? 'day' : 'days'} ago';
}
