import 'package:flutter/material.dart';

import 'interest_message_dialog.dart';
import 'member_profile_api_service.dart';
import 'member_profile_page.dart';
import 'messaging_page.dart';

class RecentlyVisitedProfilesScreen extends StatefulWidget {
  const RecentlyVisitedProfilesScreen({super.key});

  @override
  State<RecentlyVisitedProfilesScreen> createState() =>
      _RecentlyVisitedProfilesScreenState();
}

class _RecentlyVisitedProfilesScreenState
    extends State<RecentlyVisitedProfilesScreen> {
  static const _accent = Color(0xffD23F70);

  final _api = MemberProfileApiService();
  List<Map<String, dynamic>> _profiles = [];
  bool _loading = true;
  String? _error;
  String? _sendingInterestTo;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final response = await _api.fetchRecentlyVisited();
      final raw = response['profiles'];
      final profiles = raw is List
          ? raw
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .where((item) => _profileValue(item, 'matri_id').isNotEmpty)
                .toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _profiles = profiles;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _expressInterest(Map<String, dynamic> profile) async {
    final id = _profileValue(profile, 'matri_id');
    if (id.isEmpty || _hasSentInterest(profile) || _sendingInterestTo != null) {
      return;
    }
    final message = await showInterestMessageDialog(context);
    if (message == null || !mounted) return;

    setState(() => _sendingInterestTo = id);
    try {
      await _api.sendInterest(matriId: id, message: message);
      if (!mounted) return;
      setState(() {
        _profiles = _profiles
            .map(
              (item) => _profileValue(item, 'matri_id') == id
                  ? {...item, 'hasSentInterest': true}
                  : item,
            )
            .toList();
      });
      _showMessage('Interest sent successfully.');
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _sendingInterestTo = null);
    }
  }

  void _openProfile(Map<String, dynamic> profile) {
    final id = _profileValue(profile, 'matri_id');
    if (id.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemberProfilePage(matriId: id, initialProfile: profile),
      ),
    );
  }

  void _startChat(Map<String, dynamic> profile) {
    final id = _profileValue(profile, 'matri_id');
    if (id.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MessagingPage(
          initialMatriId: id,
          initialName: _profileValue(profile, 'name', fallback: id),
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

  bool _hasSentInterest(Map<String, dynamic> profile) {
    final value = profile['hasSentInterest'];
    return value == true ||
        const {'1', 'true', 'yes'}.contains(value?.toString().toLowerCase());
  }

  String _profileValue(
    Map<String, dynamic> profile,
    String key, {
    String fallback = '',
  }) {
    final value = profile[key]?.toString().trim();
    return value == null || value.isEmpty || value.toLowerCase() == 'null'
        ? fallback
        : value;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff101719)
        : const Color(0xffF8F5F6);
    final surface = isDark ? const Color(0xff1A2325) : Colors.white;
    final text = isDark ? const Color(0xffF5F5F4) : const Color(0xff20252B);
    final muted = isDark ? const Color(0xffAEB8BB) : const Color(0xff68747A);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xffE9E1E4);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: text,
        title: Text(
          'Recently Visited',
          style: TextStyle(color: text, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh history',
            onPressed: _loading ? null : () => _loadProfiles(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadProfiles(showLoading: false),
        color: _accent,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 28),
          children: [
            _historyHeader(_profiles.length, surface, text, muted, isDark),
            const SizedBox(height: 17),
            if (_loading && _profiles.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _profiles.isEmpty)
              _messagePanel(
                surface: surface,
                text: text,
                muted: muted,
                message: _error!,
                onRetry: () => _loadProfiles(),
              )
            else if (_profiles.isEmpty)
              _messagePanel(
                surface: surface,
                text: text,
                muted: muted,
                message:
                    'No profiles to show yet. Profiles you view will appear here.',
                icon: Icons.history_rounded,
              )
            else ...[
              if (_loading) const LinearProgressIndicator(minHeight: 2),
              if (_error != null) ...[
                _inlineError(_error!, onRetry: () => _loadProfiles()),
                const SizedBox(height: 10),
              ],
              for (final profile in _profiles) ...[
                _VisitedProfileCard(
                  profile: profile,
                  isDark: isDark,
                  surface: surface,
                  border: border,
                  text: text,
                  muted: muted,
                  sendingInterestTo: _sendingInterestTo,
                  hasSentInterest: _hasSentInterest(profile),
                  onOpen: () => _openProfile(profile),
                  onInterest: () => _expressInterest(profile),
                  onChat: () => _startChat(profile),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _historyHeader(
    int count,
    Color surface,
    Color text,
    Color muted,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffE9DDE2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.history_rounded, color: _accent),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your viewing history',
                  style: TextStyle(
                    color: text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$count ${count == 1 ? 'profile' : 'profiles'} recently viewed',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _messagePanel({
    required Color surface,
    required Color text,
    required Color muted,
    required String message,
    IconData icon = Icons.info_outline_rounded,
    VoidCallback? onRetry,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: muted),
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
              style: TextButton.styleFrom(foregroundColor: _accent),
            ),
          ],
        ],
      ),
    );
  }

  Widget _inlineError(String message, {required VoidCallback onRetry}) {
    return Material(
      color: const Color(0xffFCE8E8),
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        dense: true,
        leading: const Icon(
          Icons.error_outline_rounded,
          color: Color(0xffB33F48),
        ),
        title: Text(message, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          tooltip: 'Retry',
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ),
    );
  }
}

class _VisitedProfileCard extends StatelessWidget {
  const _VisitedProfileCard({
    required this.profile,
    required this.isDark,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.sendingInterestTo,
    required this.hasSentInterest,
    required this.onOpen,
    required this.onInterest,
    required this.onChat,
  });

  final Map<String, dynamic> profile;
  final bool isDark;
  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final String? sendingInterestTo;
  final bool hasSentInterest;
  final VoidCallback onOpen;
  final VoidCallback onInterest;
  final VoidCallback onChat;

  String _value(String key, {String fallback = 'Not specified'}) {
    final value = profile[key]?.toString().trim();
    return value == null || value.isEmpty || value.toLowerCase() == 'null'
        ? fallback
        : value;
  }

  @override
  Widget build(BuildContext context) {
    final matriId = _value('matri_id', fallback: '');
    final name = _value('name', fallback: 'Member');
    final image = _value('image', fallback: '');
    final isSending = sendingInterestTo == matriId;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 86,
                      height: 100,
                      child: image.isEmpty
                          ? _photoFallback(isDark)
                          : Image.network(
                              image,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _photoFallback(isDark),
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
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: text,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          matriId,
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                        const SizedBox(height: 9),
                        _detailLine(
                          Icons.cake_outlined,
                          'Age ${_value('age')}',
                        ),
                        _detailLine(Icons.book_outlined, _value('religion')),
                        _detailLine(Icons.straighten_rounded, _value('height')),
                        _detailLine(
                          Icons.location_on_outlined,
                          _value('location'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 14, color: muted),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Joined ${_value('registeredOn')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ),
                  _statusChip(),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: hasSentInterest || isSending
                          ? null
                          : onInterest,
                      icon: isSending
                          ? const SizedBox.square(
                              dimension: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              hasSentInterest
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.favorite_border_rounded,
                              size: 17,
                            ),
                      label: Text(
                        hasSentInterest ? 'Interest sent' : 'Express interest',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: hasSentInterest
                            ? const Color(0xff16845B)
                            : _VisitedProfileCardAccent.color,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onChat,
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 17,
                      ),
                      label: const Text('Start chat'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _VisitedProfileCardAccent.color,
                        visualDensity: VisualDensity.compact,
                      ),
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

  Widget _detailLine(IconData icon, String value) => Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Row(
      children: [
        Icon(icon, size: 14, color: muted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ),
      ],
    ),
  );

  Widget _photoFallback(bool isDark) => ColoredBox(
    color: isDark ? const Color(0xff2B3538) : const Color(0xffF1E9EC),
    child: Icon(
      Icons.person_outline_rounded,
      size: 36,
      color: isDark ? Colors.white54 : const Color(0xff9A858C),
    ),
  );

  Widget _statusChip() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: hasSentInterest
          ? const Color(0xffE5F4EB)
          : const Color(0xffFCE8EF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      hasSentInterest ? 'Interest sent' : 'Recently viewed',
      style: TextStyle(
        color: hasSentInterest
            ? const Color(0xff28734A)
            : _VisitedProfileCardAccent.color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _VisitedProfileCardAccent {
  static const color = Color(0xffD23F70);
}
