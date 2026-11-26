import 'package:flutter/material.dart';
import '../register_types.dart';

class Step2MatchPreferences extends StatelessWidget {
  final ExtendedRegistrationFormData formData;
  final List<DropdownOption> countryList;
  final List<DropdownOption> availableStateOptions;
  final List<DropdownOption> availableCityOptions;
  final List<DropdownOption> educationList;
  final List<DropdownOption> sectList;
  final List<DropdownOption> occupationList;
  final List<String> marriageTimelineOptions;
  final List<String> maritalStatusOptions;

  final void Function(String value) addPreferredCountry;
  final void Function(String value) addPreferredState;
  final void Function(String value) addPreferredCity;
  final void Function(String value) addOccupationPreference;
  final void Function(String value) addSectPreference;

  final void Function(String value) removePreferredCountry;
  final void Function(String value) removePreferredState;
  final void Function(String value) removePreferredCity;
  final void Function(String value) removeOccupationPreference;
  final void Function(String value) removeSectPreference;
  final VoidCallback onChanged;

  const Step2MatchPreferences({
    super.key,
    required this.formData,
    required this.countryList,
    required this.availableStateOptions,
    required this.availableCityOptions,
    required this.educationList,
    required this.sectList,
    required this.occupationList,
    required this.marriageTimelineOptions,
    required this.maritalStatusOptions,
    required this.addPreferredCountry,
    required this.addPreferredState,
    required this.addPreferredCity,
    required this.addOccupationPreference,
    required this.addSectPreference,
    required this.removePreferredCountry,
    required this.removePreferredState,
    required this.removePreferredCity,
    required this.removeOccupationPreference,
    required this.removeSectPreference,
    required this.onChanged,
  });

  InputDecoration _decoration(BuildContext context, {String? label}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: isDark ? const Color(0xff202531) : const Color(0xfff8f8fc),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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

  Widget _shell(
    BuildContext context, {
    required String title,
    String? subtitle,
    required Widget child,
  }) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  String _nameById(List<DropdownOption> list, String id) {
    return list
        .firstWhere(
          (item) => item.id == id,
          orElse: () => DropdownOption(id: id, name: id),
        )
        .name;
  }

  Widget _chipList({
    required List<String> ids,
    required List<DropdownOption> lookup,
    required void Function(String value) onDelete,
  }) {
    if (ids.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ids.map((id) {
        return InputChip(
          label: Text(_nameById(lookup, id)),
          onDeleted: () => onDelete(id),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _shell(
      context,
      title: 'Match Preferences',
      subtitle:
          'Set your preferred match filters. These are optional and can be skipped.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Preferred Age Range',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(
                    'preferred-min-age-${formData.preferredMinAge}',
                  ),
                  initialValue: formData.preferredMinAge.isEmpty
                      ? null
                      : formData.preferredMinAge,
                  decoration: _decoration(context, label: 'Minimum Age'),
                  items: List.generate(43, (index) => index + 18)
                      .map(
                        (age) => DropdownMenuItem<String>(
                          value: age.toString(),
                          child: Text(age.toString()),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    formData.preferredMinAge = value ?? '';
                    onChanged();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(
                    'preferred-max-age-${formData.preferredMaxAge}',
                  ),
                  initialValue: formData.preferredMaxAge.isEmpty
                      ? null
                      : formData.preferredMaxAge,
                  decoration: _decoration(context, label: 'Maximum Age'),
                  items: List.generate(43, (index) => index + 18)
                      .map(
                        (age) => DropdownMenuItem<String>(
                          value: age.toString(),
                          child: Text(age.toString()),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    formData.preferredMaxAge = value ?? '';
                    onChanged();
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),
          const Text(
            'Preferred Location',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            key: ValueKey(
              'preferred-country-${formData.preferredCountries.length}',
            ),
            initialValue: null,
            decoration: _decoration(context, label: 'Add Country'),
            items: countryList
                .map(
                  (country) => DropdownMenuItem<String>(
                    value: country.id,
                    child: Text(country.name),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) addPreferredCountry(value);
            },
          ),
          const SizedBox(height: 10),
          _chipList(
            ids: formData.preferredCountries,
            lookup: countryList,
            onDelete: removePreferredCountry,
          ),

          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('preferred-state-${formData.preferredStates.length}'),
            initialValue: null,
            decoration: _decoration(context, label: 'Add State'),
            items: availableStateOptions
                .map(
                  (state) => DropdownMenuItem<String>(
                    value: state.id,
                    child: Text(state.name),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) addPreferredState(value);
            },
          ),
          const SizedBox(height: 10),
          _chipList(
            ids: formData.preferredStates,
            lookup: availableStateOptions,
            onDelete: removePreferredState,
          ),

          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('preferred-city-${formData.preferredCities.length}'),
            initialValue: null,
            decoration: _decoration(context, label: 'Add City'),
            items: availableCityOptions
                .map(
                  (city) => DropdownMenuItem<String>(
                    value: city.id,
                    child: Text(city.name),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) addPreferredCity(value);
            },
          ),
          const SizedBox(height: 10),
          _chipList(
            ids: formData.preferredCities,
            lookup: availableCityOptions,
            onDelete: removePreferredCity,
          ),

          const SizedBox(height: 22),
          const Text(
            'Additional Preferences',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            key: ValueKey('preferred-education-${formData.minimumEducation}'),
            initialValue: formData.minimumEducation.isEmpty
                ? null
                : formData.minimumEducation,
            decoration: _decoration(context, label: 'Minimum Education'),
            items: educationList
                .map(
                  (education) => DropdownMenuItem<String>(
                    value: education.id,
                    child: Text(education.name),
                  ),
                )
                .toList(),
            onChanged: (value) {
              formData.minimumEducation = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('preferred-timeline-${formData.marriageTimeline}'),
            initialValue: formData.marriageTimeline.isEmpty
                ? null
                : formData.marriageTimeline,
            decoration: _decoration(context, label: 'Marriage Timeline'),
            items: marriageTimelineOptions
                .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                .toList(),
            onChanged: (value) {
              formData.marriageTimeline = value ?? '';
              onChanged();
            },
          ),

          const SizedBox(height: 12),
          const Text(
            'Marital Status Preference',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: maritalStatusOptions.map((status) {
              final selected = formData.maritalStatusPreference.contains(
                status,
              );
              return ChoiceChip(
                label: Text(status),
                selected: selected,
                onSelected: (_) {
                  if (selected) {
                    formData.maritalStatusPreference.remove(status);
                  } else {
                    formData.maritalStatusPreference.add(status);
                  }
                  onChanged();
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey('preferred-sect-${formData.sectPreferences.length}'),
            initialValue: null,
            decoration: _decoration(
              context,
              label: 'Subcategory / Sect Preference',
            ),
            items: sectList
                .map(
                  (sect) => DropdownMenuItem<String>(
                    value: sect.id,
                    child: Text(sect.name),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) addSectPreference(value);
            },
          ),
          const SizedBox(height: 10),
          _chipList(
            ids: formData.sectPreferences,
            lookup: sectList,
            onDelete: removeSectPreference,
          ),

          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(
              'preferred-occupation-${formData.occupationPreferences.length}',
            ),
            initialValue: null,
            decoration: _decoration(context, label: 'Occupation Preference'),
            items: occupationList
                .map(
                  (occupation) => DropdownMenuItem<String>(
                    value: occupation.id,
                    child: Text(occupation.name),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) addOccupationPreference(value);
            },
          ),
          const SizedBox(height: 10),
          _chipList(
            ids: formData.occupationPreferences,
            lookup: occupationList,
            onDelete: removeOccupationPreference,
          ),
        ],
      ),
    );
  }
}
