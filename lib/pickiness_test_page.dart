import 'dart:math' as math;

import 'package:flutter/material.dart';

const Color kPickinessAccent = Color(0xffE91E63);

class PickinessTestPage extends StatefulWidget {
  const PickinessTestPage({super.key});

  @override
  State<PickinessTestPage> createState() => _PickinessTestPageState();
}

class _PickinessTestPageState extends State<PickinessTestPage> {
  static const _surfaceBorder = Color(0xffECE9F3);

  String _country = 'India';
  String _city = 'Mumbai';
  String _gender = 'Male';
  String _seeking = 'Female';
  int _age = 28;
  int _minAge = 23;
  int _maxAge = 30;
  int _income = 50000;
  int _minHeight = 152;
  int _maxHeight = 178;
  double _religiosity = 0.72;
  String _religion = 'Muslim';
  String _education = 'Bachelor';
  final Set<String> _bodyTypes = <String>{'Average', 'Athletic'};

  static const List<String> _countries = ['India', 'UAE', 'Saudi Arabia'];
  static const Map<String, List<String>> _cities = {
    'India': ['Mumbai', 'Delhi', 'Bangalore'],
    'UAE': ['Dubai', 'Abu Dhabi'],
    'Saudi Arabia': ['Riyadh', 'Jeddah'],
  };

  static const List<String> _bodyTypeOptions = ['Slim', 'Average', 'Athletic', 'Curvy/Stocky', 'Overweight'];
  static const List<String> _religionOptions = ['Any', 'Muslim', 'Hindu', 'Christian', 'Other'];
  static const List<String> _educationOptions = ['School', 'Diploma', 'Bachelor', 'Master', 'PhD'];

  double get _pickinessScore {
    final ageSpan = math.max(1, _maxAge - _minAge);
    final idealAgeSpan = 10;
    final agePenalty = (ageSpan - idealAgeSpan).abs() * 2.5;
    final heightSpan = math.max(0, _maxHeight - _minHeight);
    final bodyPenalty = _bodyTypes.isEmpty ? 8 : math.max(0, 5 - _bodyTypes.length) * 2;
    final religionPenalty = _religion == 'Any' ? 0 : 10;
    final educationPenalty = _education == 'School' ? 2 : 0;
    final religiosityPenalty = ((_religiosity * 100) - 65).abs() / 3.2;
    final incomePenalty = _income >= 100000 ? 10 : _income >= 50000 ? 6 : 2;

    final score = 34 + agePenalty + (heightSpan / 5) + bodyPenalty + religionPenalty + educationPenalty + religiosityPenalty + incomePenalty;
    return score.clamp(0, 100).toDouble();
  }

  double get _estimatedMatches {
    final pool = 12000 - ((_pickinessScore * 90).round());
    return math.max(180, pool).toDouble();
  }

  double get _profileAppeal {
    final educationBoost = _education == 'PhD' || _education == 'Master' ? 12 : _education == 'Bachelor' ? 8 : 4;
    final bodyBoost = _bodyTypes.isEmpty ? 6 : 14;
    final ageBoost = _age >= 24 && _age <= 33 ? 14 : 8;
    final religiosityBoost = (_religiosity * 100) >= 70 ? 16 : 10;
    final incomeBoost = _income >= 100000 ? 16 : _income >= 60000 ? 12 : 8;
    return (educationBoost + bodyBoost + ageBoost + religiosityBoost + incomeBoost).clamp(0, 100).toDouble();
  }

  String get _pickinessLabel {
    if (_pickinessScore < 40) return 'Flexible';
    if (_pickinessScore < 70) return 'Selective';
    if (_pickinessScore < 90) return 'Picky';
    return 'Very picky';
  }

  String get _appealLabel {
    if (_profileAppeal < 40) return 'Needs work';
    if (_profileAppeal < 60) return 'Decent appeal';
    if (_profileAppeal < 80) return 'Strong appeal';
    return 'Very strong appeal';
  }

  void _toggleBodyType(String value) {
    setState(() {
      if (_bodyTypes.contains(value)) {
        _bodyTypes.remove(value);
      } else {
        _bodyTypes.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xff0F172A) : const Color(0xffFFF8FB);
    final surface = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    final surfaceMuted = isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xffFCFCFD);
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          tooltip: 'Previous',
        ),
        title: Text(
          'Pickiness Test',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            _HeroCard(
              isDark: isDark,
              background: surface,
              borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : _surfaceBorder,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            const SizedBox(height: 18),
            _ResultsCard(
              isDark: isDark,
              background: surface,
              borderColor: isDark ? Colors.white.withValues(alpha: 0.08) : _surfaceBorder,
              accent: kPickinessAccent,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              pickinessScore: _pickinessScore,
              pickinessLabel: _pickinessLabel,
              estimatedMatches: _estimatedMatches,
              profileAppeal: _profileAppeal,
              appealLabel: _appealLabel,
            ),
            const SizedBox(height: 18),
            _SectionCard(
              title: 'Your Details',
              subtitle: 'Used to estimate your search pool and profile appeal.',
              child: Column(
                children: [
                  _DropdownRow(
                    label: 'Country',
                    value: _country,
                    items: _countries,
                    onChanged: (value) {
                      setState(() {
                        _country = value;
                        _city = _cities[value]!.first;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _DropdownRow(
                    label: 'City',
                    value: _city,
                    items: _cities[_country]!,
                    onChanged: (value) => setState(() => _city = value),
                  ),
                  const SizedBox(height: 12),
                  _DropdownRow(
                    label: 'Gender',
                    value: _gender,
                    items: const ['Male', 'Female'],
                    onChanged: (value) {
                      setState(() {
                        _gender = value;
                        _seeking = value == 'Male' ? 'Female' : 'Male';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _DropdownRow(
                    label: 'Looking for',
                    value: _seeking,
                    items: const ['Male', 'Female'],
                    onChanged: (value) => setState(() => _seeking = value),
                  ),
                  const SizedBox(height: 12),
                  _NumberField(
                    label: 'Age',
                    value: _age,
                    min: 18,
                    max: 60,
                    onChanged: (value) => setState(() => _age = value),
                  ),
                  const SizedBox(height: 12),
                  _NumberField(
                    label: 'Monthly income',
                    value: _income,
                    min: 0,
                    max: 500000,
                    step: 5000,
                    onChanged: (value) => setState(() => _income = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionCard(
              title: 'Your Standards',
              subtitle: 'Sharper filters usually lower your estimated match pool.',
              child: Column(
                children: [
                  _RangeRow(
                    label: 'Preferred age range',
                    minLabel: '$_minAge',
                    maxLabel: '$_maxAge',
                    minValue: _minAge.toDouble(),
                    maxValue: _maxAge.toDouble(),
                    onMinChanged: (value) => setState(() {
                      _minAge = value.round();
                      if (_minAge > _maxAge) {
                        _maxAge = _minAge;
                      }
                    }),
                    onMaxChanged: (value) => setState(() {
                      _maxAge = value.round();
                      if (_maxAge < _minAge) {
                        _minAge = _maxAge;
                      }
                    }),
                    min: 18,
                    max: 60,
                  ),
                  const SizedBox(height: 12),
                  _RangeRow(
                    label: 'Preferred height range',
                    minLabel: '$_minHeight cm',
                    maxLabel: '$_maxHeight cm',
                    minValue: _minHeight.toDouble(),
                    maxValue: _maxHeight.toDouble(),
                    onMinChanged: (value) => setState(() {
                      _minHeight = value.round();
                      if (_minHeight > _maxHeight) {
                        _maxHeight = _minHeight;
                      }
                    }),
                    onMaxChanged: (value) => setState(() {
                      _maxHeight = value.round();
                      if (_maxHeight < _minHeight) {
                        _minHeight = _maxHeight;
                      }
                    }),
                    min: 120,
                    max: 220,
                  ),
                  const SizedBox(height: 12),
                  _SliderRow(
                    label: 'Religiosity',
                    value: _religiosity,
                    displayValue: '${(_religiosity * 100).round()}%',
                    onChanged: (value) => setState(() => _religiosity = value),
                  ),
                  const SizedBox(height: 12),
                  _DropdownRow(
                    label: 'Religion preference',
                    value: _religion,
                    items: _religionOptions,
                    onChanged: (value) => setState(() => _religion = value),
                  ),
                  const SizedBox(height: 12),
                  _DropdownRow(
                    label: 'Education',
                    value: _education,
                    items: _educationOptions,
                    onChanged: (value) => setState(() => _education = value),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Body type preferences',
                      style: TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _bodyTypeOptions.map((value) {
                      final selected = _bodyTypes.contains(value);
                      return FilterChip(
                        selected: selected,
                        label: Text(value),
                        onSelected: (_) => _toggleBodyType(value),
                        selectedColor: kPickinessAccent.withValues(alpha: 0.16),
                        checkmarkColor: kPickinessAccent,
                        labelStyle: TextStyle(
                          color: selected ? kPickinessAccent : textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                        side: BorderSide(color: selected ? kPickinessAccent : _surfaceBorder),
                        backgroundColor: surfaceMuted,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionCard(
              title: 'Quick Notes',
              subtitle: 'A few practical takeaways from the current setup.',
              child: Column(
                children: [
                  _NoteTile(
                    icon: Icons.filter_alt_outlined,
                    title: 'Tighter age and height windows lower the pool fastest.',
                    accent: kPickinessAccent,
                  ),
                  const SizedBox(height: 10),
                  _NoteTile(
                    icon: Icons.auto_awesome_outlined,
                    title: 'Balanced standards usually keep both match count and appeal healthy.',
                    accent: const Color(0xff2563EB),
                  ),
                  const SizedBox(height: 10),
                  _NoteTile(
                    icon: Icons.lock_outline,
                    title: 'This page is self-contained and can be wired to live data later.',
                    accent: const Color(0xffD97706),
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

class _HeroCard extends StatelessWidget {
  final bool isDark;
  final Color background;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;

  const _HeroCard({
    required this.isDark,
    required this.background,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.06),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xffFCE7F3), Color(0xffF3E8FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.tune_rounded, color: kPickinessAccent, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pickiness Test',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Estimate how strict your preferences are, how much of the local pool remains, and how your profile might read to others.',
                  style: TextStyle(
                    color: textSecondary,
                    height: 1.5,
                    fontSize: 14.5,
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

class _ResultsCard extends StatelessWidget {
  final bool isDark;
  final Color background;
  final Color borderColor;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final double pickinessScore;
  final String pickinessLabel;
  final double estimatedMatches;
  final double profileAppeal;
  final String appealLabel;

  const _ResultsCard({
    required this.isDark,
    required this.background,
    required this.borderColor,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.pickinessScore,
    required this.pickinessLabel,
    required this.estimatedMatches,
    required this.profileAppeal,
    required this.appealLabel,
  });

  Color _scoreColor(double score) {
    if (score < 40) return const Color(0xff16A34A);
    if (score < 70) return const Color(0xff2563EB);
    if (score < 90) return const Color(0xffD97706);
    return const Color(0xffDC2626);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live snapshot',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _MetricCard(
                label: 'Pickiness score',
                value: pickinessScore.round().toString(),
                subtitle: pickinessLabel,
                accent: accent,
                borderColor: borderColor,
                background: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xffFFF7FB),
              ),
              _MetricCard(
                label: 'Estimated matches',
                value: estimatedMatches.round().toString(),
                subtitle: 'Approx. reachable pool',
                accent: const Color(0xff2563EB),
                borderColor: borderColor,
                background: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xffF5F9FF),
              ),
              _MetricCard(
                label: 'Profile appeal',
                value: profileAppeal.round().toString(),
                subtitle: appealLabel,
                accent: _scoreColor(profileAppeal),
                borderColor: borderColor,
                background: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xffF8FAFC),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'These numbers are intentionally simple estimates. The page is designed to feel useful as a product feature even before it is wired to your backend.',
            style: TextStyle(color: textSecondary, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color accent;
  final Color borderColor;
  final Color background;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
    required this.borderColor,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 156,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: accent, fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12, height: 1.3)),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    final border = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffECE9F3);
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: textSecondary, height: 1.45)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _DropdownRow extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _DropdownRow({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final border = isDark ? Colors.white.withValues(alpha: 0.10) : const Color(0xffD7DCE3);

    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                onChanged: (next) {
                  if (next != null) onChanged(next);
                },
                items: items
                    .map((item) => DropdownMenuItem<String>(value: item, child: Text(item)))
                    .toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  const _NumberField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final border = isDark ? Colors.white.withValues(alpha: 0.10) : const Color(0xffD7DCE3);

    return Row(
      children: [
        SizedBox(width: 110, child: Text(label, style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700))),
        Expanded(
          child: Row(
            children: [
              IconButton(
                onPressed: value > min ? () => onChanged((value - step).clamp(min, max)) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Text('$value', style: TextStyle(color: textPrimary, fontWeight: FontWeight.w800)),
                ),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged((value + step).clamp(min, max)) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RangeRow extends StatelessWidget {
  final String label;
  final String minLabel;
  final String maxLabel;
  final double minValue;
  final double maxValue;
  final double min;
  final double max;
  final ValueChanged<double> onMinChanged;
  final ValueChanged<double> onMaxChanged;

  const _RangeRow({
    required this.label,
    required this.minLabel,
    required this.maxLabel,
    required this.minValue,
    required this.maxValue,
    required this.min,
    required this.max,
    required this.onMinChanged,
    required this.onMaxChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(minLabel), Text(maxLabel)],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(activeTrackColor: kPickinessAccent, thumbColor: kPickinessAccent),
          child: RangeSlider(
            min: min,
            max: max,
            values: RangeValues(minValue, maxValue),
            onChanged: (values) {
              onMinChanged(values.start);
              onMaxChanged(values.end);
            },
          ),
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final String displayValue;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.displayValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700)),
            Text(displayValue, style: TextStyle(color: kPickinessAccent, fontWeight: FontWeight.w800)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(activeTrackColor: kPickinessAccent, thumbColor: kPickinessAccent),
          child: Slider(value: value, min: 0, max: 1, onChanged: onChanged),
        ),
      ],
    );
  }
}

class _NoteTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accent;

  const _NoteTile({
    required this.icon,
    required this.title,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final bg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xffFCFCFD);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: textPrimary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
