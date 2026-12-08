import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'pickiness_test_page.dart';

class PickinessTestSummaryPage extends StatelessWidget {
  const PickinessTestSummaryPage({super.key});

  static const _score = 72;
  static const _matchPercent = 8.4;
  static const _filters = [
    ('Minimum Height: 175cm', 'High'),
    ('Income: 1L+ INR/mo', 'Medium'),
    ('Body Type: Athletic Only', 'High'),
  ];
  static const _tips = [
    'Broaden age preference by 2-3 years.',
    'Focus on genuine connections over perfect profile fit.',
    'Be open to different education backgrounds.',
  ];
  static const _quickWin =
      'Widen height range: Including matches from 170cm increases your pool by 40%.';

  Future<void> _openHopeMatri(BuildContext context) async {
    final opened = await launchUrl(
      Uri.https('hopematri.com'),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open HopeMatri.')),
      );
    }
  }

  void _openPreferenceCalculator(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const PickinessTestPage()));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff111719)
        : const Color(0xffF7F7F4);
    final text = isDark ? const Color(0xffF7F7F5) : const Color(0xff202629);
    final muted = isDark ? const Color(0xffB2BCBE) : const Color(0xff647176);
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
          'Pickiness Summary',
          style: TextStyle(color: text, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Adjust preferences',
            onPressed: () => _openPreferenceCalculator(context),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final content = wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 340,
                      child: Column(
                        children: [
                          _scorePanel(
                            isDark: isDark,
                            surface: surface,
                            border: border,
                            text: text,
                            muted: muted,
                          ),
                          const SizedBox(height: 18),
                          _motivationPanel(
                            onDiscover: () => _openHopeMatri(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _detailsColumn(
                        isDark: isDark,
                        surface: surface,
                        border: border,
                        text: text,
                        muted: muted,
                        onDiscover: () => _openHopeMatri(context),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _scorePanel(
                      isDark: isDark,
                      surface: surface,
                      border: border,
                      text: text,
                      muted: muted,
                    ),
                    const SizedBox(height: 18),
                    _detailsColumn(
                      isDark: isDark,
                      surface: surface,
                      border: border,
                      text: text,
                      muted: muted,
                      onDiscover: () => _openHopeMatri(context),
                    ),
                  ],
                );

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          color: Color(0xffC34363),
                          size: 31,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Marriage Pickiness Score',
                            style: TextStyle(
                              color: text,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    content,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _scorePanel({
    required bool isDark,
    required Color surface,
    required Color border,
    required Color text,
    required Color muted,
  }) {
    final tint = _score >= 70
        ? const Color(0xffC34363)
        : const Color(0xff287D61);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 116,
            height: 116,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: _score / 100,
                    strokeWidth: 13,
                    color: tint,
                    backgroundColor: const Color(
                      0xffF3BD55,
                    ).withValues(alpha: isDark ? 0.35 : 0.8),
                  ),
                ),
                Text(
                  '$_score',
                  style: TextStyle(
                    color: text,
                    fontSize: 43,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Quite Selective',
            style: TextStyle(
              color: text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: TextStyle(color: muted, fontSize: 14, height: 1.45),
              children: [
                TextSpan(
                  text: '${(100 - _matchPercent).toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(text: ' filtered out, only '),
                TextSpan(
                  text: '${_matchPercent.toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(text: ' pass your current criteria.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(
                0xffC34363,
              ).withValues(alpha: isDark ? 0.18 : 0.09),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: border),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: Color(0xffC34363),
                ),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Private statistic - shown only to you',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsColumn({
    required bool isDark,
    required Color surface,
    required Color border,
    required Color text,
    required Color muted,
    required VoidCallback onDiscover,
  }) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 650;
            final filters = _filtersPanel(isDark, surface, border, text);
            final quickWin = _quickWinPanel(isDark, border, text, muted);
            return sideBySide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: filters),
                      const SizedBox(width: 16),
                      SizedBox(width: 260, child: quickWin),
                    ],
                  )
                : Column(
                    children: [filters, const SizedBox(height: 16), quickWin],
                  );
          },
        ),
        const SizedBox(height: 18),
        _tipsPanel(isDark, surface, border, text, muted),
        const SizedBox(height: 18),
        _motivationPanel(onDiscover: onDiscover),
      ],
    );
  }

  Widget _filtersPanel(bool isDark, Color surface, Color border, Color text) {
    return _panel(
      surface: surface,
      border: border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list_rounded, color: Color(0xffC34363)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Top 3 Filters Shrinking Your Pool',
                  style: TextStyle(
                    color: text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < _filters.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : const Color(0xffF2F1EE),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: text,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _filters[index].$1,
                    style: TextStyle(
                      color: text,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _impactChip(_filters[index].$2),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _quickWinPanel(bool isDark, Color border, Color text, Color muted) {
    return _panel(
      background: isDark ? const Color(0xff203029) : const Color(0xffEFF6EF),
      border: border,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: Color(0xff32805B),
            size: 25,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quickest Win',
                  style: TextStyle(color: text, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  _quickWin,
                  style: TextStyle(color: muted, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tipsPanel(
    bool isDark,
    Color surface,
    Color border,
    Color text,
    Color muted,
  ) {
    return _panel(
      surface: surface,
      border: border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '3 Fastest Ways to Improve Your Matches',
            style: TextStyle(
              color: text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (final tip in _tips) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Icon(
                      Icons.circle,
                      size: 6,
                      color: Color(0xff3A8BA2),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(color: muted, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Text(
            'Small flexibility = Big opportunity',
            style: TextStyle(
              color: isDark ? const Color(0xff9AD7E2) : const Color(0xff347A8C),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _motivationPanel({required VoidCallback onDiscover}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 23),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xffC34363), Color(0xff367C8C)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(19),
    ),
    child: Column(
      children: [
        const Text(
          'Be Flexible, Be Blessed',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Every filter is a door you close. Open one more; your ideal match might surprise you.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, height: 1.45),
        ),
        const SizedBox(height: 15),
        OutlinedButton.icon(
          onPressed: onDiscover,
          icon: const Icon(Icons.open_in_new_rounded, size: 17),
          label: const Text('Discover HopeMatri Matches'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.65)),
          ),
        ),
      ],
    ),
  );

  Widget _impactChip(String impact) {
    final high = impact == 'High';
    final color = high ? const Color(0xffB64A52) : const Color(0xffAD6A2D);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        '$impact impact',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _panel({
    required Widget child,
    required Color border,
    Color? surface,
    Color? background,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: background ?? surface ?? Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border),
    ),
    child: child,
  );
}
