import 'package:flutter/material.dart';
import '../register_types.dart';

class Step4ValuesPreferences extends StatelessWidget {
  final ExtendedRegistrationFormData formData;
  final Map<String, String> errors;
  final VoidCallback onChanged;

  const Step4ValuesPreferences({
    super.key,
    required this.formData,
    required this.errors,
    required this.onChanged,
  });

  InputDecoration _decoration(BuildContext context, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: isDark ? const Color(0xff202531) : const Color(0xfff8f8fc),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? Colors.white10 : const Color(0xffe7d8df),
        ),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: Color(0xffde1c51), width: 1.4),
      ),
    );
  }

  Widget _shell(BuildContext context, {required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff171a22) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xfff0d9e3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _dropdown({
    required BuildContext context,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$value'),
      initialValue: value.isEmpty ? null : value,
      decoration: _decoration(context, label),
      items: items
          .map(
            (item) => DropdownMenuItem<String>(value: item, child: Text(item)),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _shell(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Values & Preferences',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            'These details help us improve your match quality.',
            style: TextStyle(
              fontSize: 13.5,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black54,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),

          _dropdown(
            context: context,
            label: 'Intentions',
            value: formData.intentions,
            items: const [
              'Marriage as soon as possible',
              'Open to marriage in 3 months',
              'Open to marriage in 6 months',
              'Open to marriage in 12 months',
              'Looking to know someone seriously first',
              'Open to family discussion',
              'Taking time to assess compatibility',
            ],
            onChanged: (value) {
              formData.intentions = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),

          _dropdown(
            context: context,
            label: 'Religious Practice',
            value: formData.religiousPractice,
            items: const [
              'Very practicing',
              'Moderately practicing',
              'Working on improving',
              'Cultural Muslim',
            ],
            onChanged: (value) {
              formData.religiousPractice = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),

          _dropdown(
            context: context,
            label: 'Hijab / Niqab Preference',
            value: formData.hijabNiqabPreference,
            items: const [
              'Wears hijab',
              'Wears niqab',
              'Does not wear hijab',
              'Open to discussion',
            ],
            onChanged: (value) {
              formData.hijabNiqabPreference = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),

          _dropdown(
            context: context,
            label: 'Living Arrangement After Marriage',
            value: formData.livingArrangement,
            items: const [
              'Joint family living',
              'Separate / nuclear family',
              'Open to discussion',
            ],
            onChanged: (value) {
              formData.livingArrangement = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),

          _dropdown(
            context: context,
            label: 'Working After Marriage',
            value: formData.workingAfterMarriage,
            items: const [
              'Will continue working',
              'Will stop after marriage',
              'Open to discussion with partner',
            ],
            onChanged: (value) {
              formData.workingAfterMarriage = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),

          _dropdown(
            context: context,
            label: 'Dowry Stance',
            value: formData.dowryStance,
            items: const [
              'Completely against dowry',
              'Family may expect',
              'Open to Mehr only',
            ],
            onChanged: (value) {
              formData.dowryStance = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),

          _dropdown(
            context: context,
            label: 'Family Involvement Level',
            value: formData.familyInvolvementLevel,
            items: const [
              'Highly involved',
              'Moderately involved',
              'Minimal involvement',
            ],
            onChanged: (value) {
              formData.familyInvolvementLevel = value ?? '';
              onChanged();
            },
          ),
        ],
      ),
    );
  }
}
