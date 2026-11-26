import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'vouch_service.dart';

class VouchedUsersPage extends StatefulWidget {
  const VouchedUsersPage({super.key});

  @override
  State<VouchedUsersPage> createState() => _VouchedUsersPageState();
}

class _VouchedUsersPageState extends State<VouchedUsersPage> {
  late Future<List<VouchUser>> _usersFuture;
  String? _shareLink;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _usersFuture = VouchService.fetchVouchedUsers();
  }

  Future<void> _reload() async {
    setState(() {
      _usersFuture = VouchService.fetchVouchedUsers();
    });
  }

  Future<void> _shareVouchLink() async {
    setState(() => _isSharing = true);
    try {
      final link = await VouchService.createVouchLink();
      if (!mounted) return;
      setState(() => _shareLink = link);
      await Share.share('Use this vouch link to submit your profile: $link');
    } catch (_) {
      final fallbackLink = VouchService.buildFallbackLink();
      if (!mounted) return;
      setState(() => _shareLink = fallbackLink);
      await Share.share('Use this vouch link to submit your profile: $fallbackLink');
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Future<void> _decide(VouchUser user, bool approved) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      await VouchService.decideVouch(requestId: user.id, approved: approved);
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(approved ? '${user.name} approved' : '${user.name} rejected'),
        ),
      );
      await _reload();
    } catch (error) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Unable to update vouch status: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgTop = isDark ? const Color(0xFF12111A) : const Color(0xFFFFF6F8);
    final bgBottom = isDark ? const Color(0xFF0B1220) : const Color(0xFFFFFFFF);
    final surface = isDark ? const Color(0xFF181A24) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryText = isDark ? Colors.white70 : const Color(0xFF6B7280);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgTop, bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  expandedHeight: 150,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back_ios_new, color: primaryText),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 16),
                    title: Text(
                      'Vouched Users',
                      style: TextStyle(
                        color: primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    background: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Invite and review vouched members',
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Share your vouch link, see incoming requests, and approve the right people.',
                              style: TextStyle(color: secondaryText, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        _ShareCard(
                          surface: surface,
                          isDark: isDark,
                          isSharing: _isSharing,
                          shareLink: _shareLink,
                          onShareTap: _shareVouchLink,
                        ),
                        const SizedBox(height: 18),
                        _SectionHeader(
                          title: 'Requests',
                          subtitle: 'Review vouched profiles coming from your link',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        FutureBuilder<List<VouchUser>>(
                          future: _usersFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return _LoadingCard(surface: surface);
                            }

                            if (snapshot.hasError) {
                              return _EmptyState(
                                surface: surface,
                                isDark: isDark,
                                title: 'Could not load vouched users',
                                subtitle: 'Pull to refresh and try again.',
                                icon: Icons.error_outline,
                              );
                            }

                            final users = snapshot.data ?? const <VouchUser>[];
                            if (users.isEmpty) {
                              return _EmptyState(
                                surface: surface,
                                isDark: isDark,
                                title: 'No vouched users yet',
                                subtitle: 'Share the link above to start collecting requests.',
                                icon: Icons.verified_user_outlined,
                              );
                            }

                            return Column(
                              children: [
                                for (final user in users) ...[
                                  _VouchCard(
                                    user: user,
                                    surface: surface,
                                    primaryText: primaryText,
                                    secondaryText: secondaryText,
                                    onApprove: () => _decide(user, true),
                                    onReject: () => _decide(user, false),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  final Color surface;
  final bool isDark;
  final bool isSharing;
  final String? shareLink;
  final VoidCallback onShareTap;

  const _ShareCard({
    required this.surface,
    required this.isDark,
    required this.isSharing,
    required this.shareLink,
    required this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isDark ? const Color(0xFF34D399) : const Color(0xFF16A34A);
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.ios_share_rounded, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Share vouch link',
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF111827),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Generate a public link and send it to a member.',
                      style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: isSharing ? null : onShareTap,
              icon: isSharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.link_rounded),
              label: Text(isSharing ? 'Generating...' : 'Share link'),
            ),
          ),
          if (shareLink != null) ...[
            const SizedBox(height: 12),
            Text(
              shareLink!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF4B5563),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isDark;

  const _SectionHeader({required this.title, required this.subtitle, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF111827),
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF6B7280)),
        ),
      ],
    );
  }
}

class _VouchCard extends StatelessWidget {
  final VouchUser user;
  final Color surface;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _VouchCard({
    required this.user,
    required this.surface,
    required this.primaryText,
    required this.secondaryText,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: 92,
                  height: 112,
                  color: const Color(0xFFF3F4F6),
                  child: user.photoUrl == null || user.photoUrl!.isEmpty
                      ? const Icon(Icons.person_outline_rounded)
                      : Image.network(
                          user.photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.person_outline_rounded),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _InfoLine(label: 'Matri ID', value: user.matriId, isDark: primaryText == Colors.white),
                    if (user.age != null) _InfoLine(label: 'Age', value: user.age!, isDark: primaryText == Colors.white),
                    if (user.gender != null) _InfoLine(label: 'Gender', value: user.gender!, isDark: primaryText == Colors.white),
                    if (user.city != null) _InfoLine(label: 'City', value: user.city!, isDark: primaryText == Colors.white),
                    if (user.occupation != null) _InfoLine(label: 'Occupation', value: user.occupation!, isDark: primaryText == Colors.white),
                    const SizedBox(height: 6),
                    Text(
                      'Status: ${user.status}',
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: onApprove,
                  child: const Text('Approve'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _InfoLine({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: isDark ? Colors.white70 : const Color(0xFF6B7280),
          fontSize: 12,
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final Color surface;

  const _LoadingCard({required this.surface});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final Color surface;
  final bool isDark;
  final String title;
  final String subtitle;
  final IconData icon;

  const _EmptyState({
    required this.surface,
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: isDark ? Colors.white54 : const Color(0xFF9CA3AF)),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF111827),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}
