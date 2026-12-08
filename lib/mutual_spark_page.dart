import 'package:flutter/material.dart';

import 'member_profile_api_service.dart';
import 'member_profile_page.dart';
import 'messaging_page.dart';

const _mutualSparkAccent = Color(0xffD23F70);

enum _SparkView { dashboard, sparks }

class MutualSparkPage extends StatefulWidget {
  const MutualSparkPage({super.key, this.api});

  final MemberProfileApiService? api;

  @override
  State<MutualSparkPage> createState() => _MutualSparkPageState();
}

class _MutualSparkPageState extends State<MutualSparkPage> {
  static const _accent = Color(0xffD23F70);
  static const _accentAlt = Color(0xff397E8D);
  static const _pageSize = 50;

  late final MemberProfileApiService _api =
      widget.api ?? MemberProfileApiService();
  List<Map<String, dynamic>> _sparks = [];
  _SparkView _view = _SparkView.dashboard;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _page = 1;
  int _total = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSparks();
  }

  Future<void> _loadSparks({bool loadMore = false}) async {
    if (loadMore) {
      if (_loadingMore || !_hasMore || _loading) return;
      setState(() => _loadingMore = true);
    } else {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    final requestedPage = loadMore ? _page + 1 : 1;
    try {
      final response = await _api.fetchMutualSparks(
        page: requestedPage,
        limit: _pageSize,
      );
      final rawSparks = response['sparks'];
      final pageSparks = rawSparks is List
          ? rawSparks
                .whereType<Map>()
                .map((spark) => Map<String, dynamic>.from(spark))
                .toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        if (loadMore) {
          final existingIds = _sparks.map(_sparkId).toSet();
          _sparks = [
            ..._sparks,
            ...pageSparks.where(
              (spark) => !existingIds.contains(_sparkId(spark)),
            ),
          ];
        } else {
          _sparks = pageSparks;
        }
        _page = requestedPage;
        _total =
            int.tryParse(response['total']?.toString() ?? '') ?? _sparks.length;
        _hasMore = response['hasMore'] == true;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _hideSpark(Map<String, dynamic> spark) async {
    final otherId = _otherId(spark);
    if (otherId.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hide this Mutual Spark?'),
        content: const Text(
          'This connection will be removed from your Mutual Sparks list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hide spark'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final previous = List<Map<String, dynamic>>.from(_sparks);
    setState(() {
      _sparks = _sparks
          .where((item) => _sparkId(item) != _sparkId(spark))
          .toList();
      _total = (_total - 1).clamp(0, _total);
    });
    try {
      await _api.hideMutualSpark(otherId: otherId);
      _showMessage('Mutual Spark hidden.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sparks = previous;
        _total++;
      });
      _showMessage(error.toString());
    }
  }

  Future<void> _startChat(Map<String, dynamic> spark) async {
    final otherId = _otherId(spark);
    if (otherId.isEmpty) {
      _showMessage('This profile is missing its member ID.');
      return;
    }
    try {
      await _api.convertMutualSparkToChat(otherId: otherId);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MessagingPage(
            initialMatriId: otherId,
            initialName: _displayName(_otherUser(spark), otherId),
          ),
        ),
      );
    } catch (error) {
      _showMessage(error.toString());
    }
  }

  void _viewProfile(Map<String, dynamic> spark) {
    final other = _otherUser(spark);
    final id = _otherId(spark);
    if (id.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemberProfilePage(
          matriId: id,
          initialProfile: {
            ...other,
            'matri_id': id,
            'name': _displayName(other, id),
          },
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> spark) {
    final other = _otherUser(spark);
    final id = _otherId(spark);
    final name = _displayName(other, id);
    final image = _api.normalizePhotoUrl(other['photo_url']);
    final location = _location(other);
    final age = other['age']?.toString();
    final occupation = _string(other['occupation']);
    final activatedAt = DateTime.tryParse(_string(spark['spark_activated_at']));

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(22, 22, 16, 8),
        contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
        title: Row(
          children: [
            _avatar(image, name, 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(id, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow(Icons.location_on_outlined, location),
            if (age != null && age != 'null')
              _detailRow(Icons.cake_outlined, 'Age $age'),
            if (occupation.isNotEmpty)
              _detailRow(Icons.work_outline_rounded, occupation),
            _detailRow(
              Icons.bolt_rounded,
              activatedAt == null
                  ? 'Mutual interest is active'
                  : 'Sparked ${_formatDate(activatedAt)}',
            ),
            const SizedBox(height: 8),
            Text(
              'Both of you have expressed interest. Continue at a pace that feels comfortable.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _hideSpark(spark);
            },
            child: const Text('Hide'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _viewProfile(spark);
            },
            child: const Text('View profile'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _startChat(spark);
            },
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
            label: const Text('Start chat'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Map<String, dynamic> _otherUser(Map<String, dynamic> spark) {
    final value = spark['other_user'];
    return value is Map ? Map<String, dynamic>.from(value) : {};
  }

  String _otherId(Map<String, dynamic> spark) {
    final other = _otherUser(spark);
    return _string(other['matri_id'], fallback: _string(spark['user_b_id']));
  }

  String _sparkId(Map<String, dynamic> spark) =>
      _string(spark['id'], fallback: _otherId(spark));

  String _string(dynamic value, {String fallback = ''}) {
    final result = value?.toString().trim();
    return result == null || result.isEmpty || result.toLowerCase() == 'null'
        ? fallback
        : result;
  }

  String _displayName(Map<String, dynamic> user, String fallback) {
    final name = [
      _string(user['f_name']),
      _string(user['l_name']),
    ].where((part) => part.isNotEmpty).join(' ');
    return name.isEmpty ? fallback : name;
  }

  String _location(Map<String, dynamic> user) {
    final values = [user['city'], user['state'], user['country']]
        .map((value) => _string(value))
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();
    return values.isEmpty ? 'Location unavailable' : values.join(', ');
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff111719)
        : const Color(0xffF7F7F5);
    final text = isDark ? const Color(0xffF5F5F3) : const Color(0xff202629);
    final muted = isDark ? const Color(0xffB2BCBE) : const Color(0xff667276);
    final surface = isDark ? const Color(0xff1B2426) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xffE4E6E2);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: text,
        title: Text(
          'Mutual Sparks',
          style: TextStyle(color: text, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh sparks',
            onPressed: _loading ? null : () => _loadSparks(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSparks,
        color: _accent,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<_SparkView>(
                      segments: const [
                        ButtonSegment(
                          value: _SparkView.dashboard,
                          label: Text('Dashboard'),
                          icon: Icon(Icons.dashboard_outlined),
                        ),
                        ButtonSegment(
                          value: _SparkView.sparks,
                          label: Text('Sparks'),
                          icon: Icon(Icons.auto_awesome_outlined),
                        ),
                      ],
                      selected: {_view},
                      onSelectionChanged: (selected) =>
                          setState(() => _view = selected.first),
                    ),
                    const SizedBox(height: 20),
                    if (_view == _SparkView.dashboard)
                      _buildDashboard(surface, border, text, muted, isDark)
                    else
                      _buildSparkList(surface, border, text, muted, isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard(
    Color surface,
    Color border,
    Color text,
    Color muted,
    bool isDark,
  ) {
    final preview = _sparks.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your Mutual Sparks',
                style: TextStyle(
                  color: text,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _countBadge(_total),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Connections where interest goes both ways.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        _MutualSparkInfoCard(
          isDark: isDark,
          onSeeSparks: () => setState(() => _view = _SparkView.sparks),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent sparks',
                style: TextStyle(
                  color: text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (_total > 0)
              TextButton(
                onPressed: () => setState(() => _view = _SparkView.sparks),
                child: const Text('View all'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loading && _sparks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null && _sparks.isEmpty)
          _statePanel(
            surface: surface,
            border: border,
            text: text,
            muted: muted,
            message: _error!,
            retry: _loadSparks,
          )
        else if (_sparks.isEmpty)
          _statePanel(
            surface: surface,
            border: border,
            text: text,
            muted: muted,
            message:
                'No Mutual Sparks yet. When both people express interest, the connection will appear here.',
            icon: Icons.auto_awesome_outlined,
          )
        else
          for (final spark in preview) ...[
            _sparkCard(spark, surface, border, text, muted, isDark),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _buildSparkList(
    Color surface,
    Color border,
    Color text,
    Color muted,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Mutual Sparks',
                style: TextStyle(
                  color: text,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _countBadge(_total),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Every profile here has expressed interest in you, and you in them.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 16),
        if (_loading && _sparks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null && _sparks.isEmpty)
          _statePanel(
            surface: surface,
            border: border,
            text: text,
            muted: muted,
            message: _error!,
            retry: _loadSparks,
          )
        else if (_sparks.isEmpty)
          _statePanel(
            surface: surface,
            border: border,
            text: text,
            muted: muted,
            message: 'Your two-way connections will appear here.',
            icon: Icons.favorite_border_rounded,
          )
        else ...[
          if (_error != null) ...[
            _statePanel(
              surface: surface,
              border: border,
              text: text,
              muted: muted,
              message: _error!,
              retry: _loadSparks,
            ),
            const SizedBox(height: 10),
          ],
          for (final spark in _sparks) ...[
            _sparkCard(spark, surface, border, text, muted, isDark),
            const SizedBox(height: 10),
          ],
          if (_hasMore)
            Center(
              child: OutlinedButton.icon(
                onPressed: _loadingMore
                    ? null
                    : () => _loadSparks(loadMore: true),
                icon: _loadingMore
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.expand_more_rounded),
                label: Text(_loadingMore ? 'Loading' : 'Load more'),
              ),
            ),
        ],
      ],
    );
  }

  Widget _sparkCard(
    Map<String, dynamic> spark,
    Color surface,
    Color border,
    Color text,
    Color muted,
    bool isDark,
  ) {
    final other = _otherUser(spark);
    final id = _otherId(spark);
    final name = _displayName(other, id);
    final image = _api.normalizePhotoUrl(other['photo_url']);
    final age = _string(other['age']);
    final occupation = _string(other['occupation']);
    final location = _location(other);
    final verified = other['verified'] == true || other['verified'] == 1;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _showDetails(spark),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _avatar(image, name, 58),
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
                              color: text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (verified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            color: Color(0xff27815A),
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (age.isNotEmpty) 'Age $age',
                        if (occupation.isNotEmpty) occupation,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'More actions for $name',
                onPressed: () => _showDetails(spark),
                icon: Icon(Icons.chevron_right_rounded, color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countBadge(int count) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: _accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      '$count',
      style: const TextStyle(color: _accent, fontWeight: FontWeight.w800),
    ),
  );

  Widget _statePanel({
    required Color surface,
    required Color border,
    required Color text,
    required Color muted,
    required String message,
    IconData icon = Icons.info_outline_rounded,
    Future<void> Function()? retry,
  }) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border),
    ),
    child: Column(
      children: [
        Icon(icon, size: 30, color: muted),
        const SizedBox(height: 9),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: text, height: 1.4),
        ),
        if (retry != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ],
    ),
  );

  Widget _detailRow(IconData icon, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        Icon(icon, size: 17, color: _accentAlt),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
      ],
    ),
  );

  Widget _avatar(String? image, String name, double size) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.28),
    child: SizedBox(
      width: size,
      height: size,
      child: image == null
          ? _avatarFallback(name, size)
          : Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _avatarFallback(name, size),
            ),
    ),
  );

  Widget _avatarFallback(String name, double size) => ColoredBox(
    color: _accent.withValues(alpha: 0.12),
    child: Center(
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          color: _accent,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _MutualSparkInfoCard extends StatelessWidget {
  const _MutualSparkInfoCard({required this.isDark, required this.onSeeSparks});

  final bool isDark;
  final VoidCallback onSeeSparks;

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? const Color(0xff1B2426) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xffE4E6E2);
    final text = isDark ? const Color(0xffF5F5F3) : const Color(0xff263034);
    final muted = isDark ? const Color(0xffD1D8D8) : const Color(0xff59666A);

    return Container(
      constraints: const BoxConstraints(maxWidth: 384),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xffD23F70), Color(0xff397E8D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mutual Spark',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Shown only when both express interest.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          _infoPill(Icons.handshake_rounded, 'Two-way'),
                          _infoPill(Icons.shield_outlined, 'Trust-first'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : const Color(0xffF8F3F4),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How it works',
                        style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _step(1, 'Send interest to a profile.', muted),
                      const SizedBox(height: 9),
                      _step(
                        2,
                        'If they send interest back, you get a Spark.',
                        muted,
                      ),
                      const SizedBox(height: 9),
                      _step(
                        3,
                        'View profile and continue respectfully.',
                        muted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                FilledButton.icon(
                  onPressed: onSeeSparks,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('See Mutual Sparks'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _mutualSparkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Private · Respectful · Dignified',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xff6B7478),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoPill(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 14),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _step(int number, String text, Color color) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 23,
        height: 23,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: _mutualSparkAccent,
          shape: BoxShape.circle,
        ),
        child: Text(
          '$number',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          text,
          style: TextStyle(color: color, fontSize: 12, height: 1.4),
        ),
      ),
    ],
  );
}
