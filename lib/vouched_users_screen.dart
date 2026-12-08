import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'vouch_api_service.dart';

class VouchedUsersScreen extends StatefulWidget {
  const VouchedUsersScreen({super.key});

  @override
  State<VouchedUsersScreen> createState() => _VouchedUsersScreenState();
}

class _VouchedUsersScreenState extends State<VouchedUsersScreen> {
  static const _forest = Color(0xff173B3A);
  static const _coral = Color(0xffE65C63);

  final _api = VouchApiService();
  final Set<int> _updatingIds = {};
  List<VouchUser> _vouches = [];
  bool _loading = true;
  bool _generatingLink = false;
  bool _sharing = false;
  String? _loadError;
  String? _shareError;
  String? _shareLink;

  @override
  void initState() {
    super.initState();
    _loadVouches();
  }

  Future<void> _loadVouches({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final vouches = await _api.fetchVouches();
      if (!mounted) return;
      setState(() {
        _vouches = vouches;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createAndShareLink() async {
    if (_generatingLink || _sharing) return;
    setState(() {
      _generatingLink = true;
      _shareError = null;
    });
    try {
      final link = await _api.createVouchLink();
      if (!mounted) return;
      setState(() => _shareLink = link);
      await _shareLinkText(link);
    } catch (error) {
      if (mounted) setState(() => _shareError = error.toString());
    } finally {
      if (mounted) setState(() => _generatingLink = false);
    }
  }

  Future<void> _shareExistingLink() async {
    final link = _shareLink;
    if (link == null || _sharing) return;
    await _shareLinkText(link);
  }

  Future<void> _shareLinkText(String link) async {
    setState(() => _sharing = true);
    try {
      await SharePlus.instance.share(
        ShareParams(
          title: 'Vouch request',
          text: 'Please vouch for my profile using this link: $link',
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() => _shareError = 'Could not open sharing: $error');
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _copyLink() async {
    final link = _shareLink;
    if (link == null) return;
    try {
      await Clipboard.setData(ClipboardData(text: link));
      _showMessage('Vouch link copied.');
    } catch (error) {
      _showMessage('Could not copy the link: $error');
    }
  }

  Future<void> _shareTo(String target) async {
    final link = _shareLink;
    if (link == null) return;
    if (target == 'Instagram') {
      try {
        await Clipboard.setData(ClipboardData(text: link));
        _showMessage('Link copied. Paste it into Instagram to share.');
      } catch (error) {
        _showMessage('Could not copy the link: $error');
      }
      return;
    }

    const message = 'Please vouch for my profile using this link:';
    final destination = switch (target) {
      'WhatsApp' => Uri.https('wa.me', '/', {'text': '$message $link'}),
      'Telegram' => Uri.https('t.me', '/share/url', {
        'url': link,
        'text': message,
      }),
      'X' => Uri.https('twitter.com', '/intent/tweet', {
        'text': '$message $link',
      }),
      'Facebook' => Uri.https('www.facebook.com', '/sharer/sharer.php', {
        'u': link,
      }),
      'Email' => Uri(
        scheme: 'mailto',
        queryParameters: {'subject': 'Vouch request', 'body': '$message $link'},
      ),
      _ => null,
    };
    if (destination == null) return;
    try {
      if (!await launchUrl(destination, mode: LaunchMode.externalApplication)) {
        _showMessage('Could not open $target.');
      }
    } catch (error) {
      _showMessage('Could not open $target: $error');
    }
  }

  Future<void> _decide(VouchUser user, String decision) async {
    if (_updatingIds.contains(user.id)) return;
    setState(() => _updatingIds.add(user.id));
    try {
      await _api.decideVouch(id: user.id, decision: decision);
      if (!mounted) return;
      setState(() {
        _vouches = _vouches
            .map(
              (item) => item.id == user.id ? item.withDecision(decision) : item,
            )
            .toList();
      });
      _showMessage(
        '${user.name} marked ${decision == 'accepted' ? 'accepted' : 'rejected'}.',
      );
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _updatingIds.remove(user.id));
    }
  }

  Future<void> _openProfile(String? value) async {
    if (value == null || value.trim().isEmpty) return;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showMessage('Could not open this profile link.');
    }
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
        ? const Color(0xff101918)
        : const Color(0xffF5F8F5);
    final surface = isDark ? const Color(0xff1A2523) : Colors.white;
    final text = isDark ? const Color(0xffF1F5F1) : const Color(0xff1B302F);
    final muted = isDark ? const Color(0xffAAB8B3) : const Color(0xff667773);
    final accepted = _vouches
        .where((item) => item.decision == 'accepted')
        .length;
    final pending = _vouches.where((item) => item.decision == 'pending').length;
    final rejected = _vouches
        .where((item) => item.decision == 'rejected')
        .length;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: text,
        title: Text(
          'Vouched Users',
          style: TextStyle(color: text, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh vouches',
            onPressed: _loading ? null : () => _loadVouches(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadVouches(showLoading: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            _hero(isDark),
            const SizedBox(height: 16),
            _shareCard(surface, text, muted, isDark),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Vouch requests',
                    style: TextStyle(
                      color: text,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${_vouches.length} total',
                  style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _countChip(
                  '$accepted accepted',
                  const Color(0xff28734A),
                  const Color(0xffE5F4EB),
                ),
                _countChip(
                  '$pending pending',
                  const Color(0xff996A13),
                  const Color(0xffFFF2D9),
                ),
                _countChip(
                  '$rejected rejected',
                  const Color(0xffB33F48),
                  const Color(0xffFBE8E5),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_loading && _vouches.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_loadError != null && _vouches.isEmpty)
              _messagePanel(
                surface,
                text,
                muted,
                _loadError!,
                onRetry: () => _loadVouches(),
              )
            else if (_vouches.isEmpty)
              _messagePanel(
                surface,
                text,
                muted,
                'No vouch requests yet. Share your link to get started.',
                icon: Icons.verified_user_outlined,
              )
            else
              for (final user in _vouches) ...[
                _vouchCard(user, surface, text, muted, isDark),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  Widget _hero(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff21413D) : _forest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trust, shared.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Invite people who know you well.',
                  style: TextStyle(color: Color(0xffD2E0DA), height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.ios_share_rounded, color: Color(0xffF18A83)),
        ],
      ),
    );
  }

  Widget _shareCard(Color surface, Color text, Color muted, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffE2EAE5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your invite link',
            style: TextStyle(
              color: text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Anyone with the link can submit a vouch for your profile.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _generatingLink || _sharing
                  ? null
                  : _shareLink == null
                  ? _createAndShareLink
                  : _shareExistingLink,
              style: FilledButton.styleFrom(
                backgroundColor: _coral,
                foregroundColor: Colors.white,
              ),
              icon: _generatingLink || _sharing
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _shareLink == null
                          ? Icons.link_rounded
                          : Icons.share_rounded,
                    ),
              label: Text(
                _generatingLink
                    ? 'Creating link...'
                    : _sharing
                    ? 'Opening share sheet...'
                    : _shareLink == null
                    ? 'Create and share link'
                    : 'Share link again',
              ),
            ),
          ),
          if (_shareLink != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xff111A18)
                    : const Color(0xffF5F8F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      _shareLink!,
                      style: TextStyle(color: text, fontSize: 12),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy link',
                    onPressed: _copyLink,
                    icon: const Icon(Icons.copy_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Share with',
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            Wrap(
              spacing: 4,
              runSpacing: 0,
              children: [
                _shareTarget('WhatsApp', Icons.chat_bubble_outline_rounded),
                _shareTarget('Instagram', Icons.photo_camera_outlined),
                _shareTarget('Telegram', Icons.send_rounded),
                _shareTarget('X', Icons.alternate_email_rounded),
                _shareTarget('Facebook', Icons.facebook_rounded),
                _shareTarget('Email', Icons.email_outlined),
              ],
            ),
          ],
          if (_shareError != null) ...[
            const SizedBox(height: 10),
            Text(
              _shareError!,
              style: const TextStyle(color: Color(0xffC2414B)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _countChip(String label, Color foreground, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _shareTarget(String label, IconData icon) {
    return TextButton.icon(
      onPressed: () => _shareTo(label),
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: _forest,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  Widget _messagePanel(
    Color surface,
    Color text,
    Color muted,
    String message, {
    IconData icon = Icons.info_outline_rounded,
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
              label: Text('Try again', style: TextStyle(color: muted)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _vouchCard(
    VouchUser user,
    Color surface,
    Color text,
    Color muted,
    bool isDark,
  ) {
    final pending = user.decision == 'pending';
    final updating = _updatingIds.contains(user.id);
    final statusColor = switch (user.decision) {
      'accepted' => const Color(0xff28734A),
      'rejected' => const Color(0xffB33F48),
      _ => const Color(0xff996A13),
    };
    final statusBackground = switch (user.decision) {
      'accepted' => const Color(0xffE5F4EB),
      'rejected' => const Color(0xffFBE8E5),
      _ => const Color(0xffFFF2D9),
    };
    final photo = user.picture;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffE2EAE5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xffE7F1EC),
                foregroundImage: photo == null ? null : NetworkImage(photo),
                child: photo == null
                    ? const Icon(Icons.person_outline_rounded, color: _forest)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.email ?? 'No email',
                      style: TextStyle(color: muted, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _countChip(
                user.decision[0].toUpperCase() + user.decision.substring(1),
                statusColor,
                statusBackground,
              ),
            ],
          ),
          if (user.link != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _openProfile(user.link),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('View Facebook profile'),
                style: TextButton.styleFrom(
                  foregroundColor: _forest,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
          if (pending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: updating
                        ? null
                        : () => _decide(user, 'rejected'),
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xffB33F48),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: updating
                        ? null
                        : () => _decide(user, 'accepted'),
                    icon: updating
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: const Text('Accept'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xff28734A),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
