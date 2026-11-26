import 'package:flutter/material.dart';
import '../register_types.dart';

class Step3PrivacyPreferences extends StatelessWidget {
  final ExtendedRegistrationFormData formData;
  final List<PrivacyOption> privacyOptions;
  final Map<VisibilityLevel, VisibilityLabel> visibilityLabels;
  final void Function(String field, VisibilityLevel value) updatePrivacySetting;

  const Step3PrivacyPreferences({
    super.key,
    required this.formData,
    required this.privacyOptions,
    required this.visibilityLabels,
    required this.updatePrivacySetting,
  });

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _shell(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Privacy Preferences',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose who can see each part of your profile.',
            style: TextStyle(
              fontSize: 13.5,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black54,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ...privacyOptions.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xff202531)
                      : const Color(0xfffafafa),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white10
                        : const Color(0xffececec),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.field,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: item.options.map((option) {
                        final config = visibilityLabels[option]!;
                        final active =
                            formData.privacySettings[item.keyName] == option;

                        return ChoiceChip(
                          selected: active,
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(config.icon, size: 14),
                              const SizedBox(width: 6),
                              Text(config.label),
                            ],
                          ),
                          onSelected: (_) =>
                              updatePrivacySetting(item.keyName, option),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xff30202a) : const Color(0xfffef2f2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? const Color(0xff68404a)
                    : const Color(0xfffecaca),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield, color: Color(0xffe91e63), size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your hidden details are not shown publicly. You can update these privacy settings later from your profile.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.5,
                      color: isDark ? Colors.white : Color(0xff7f1d1d),
                    ),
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
