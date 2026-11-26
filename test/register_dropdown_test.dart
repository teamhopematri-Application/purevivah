import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/register/register_types.dart';
import 'package:flutter_app/register/widgets/step2_match_preferences.dart';

void main() {
  test('DropdownOption parses location API field names', () {
    expect(
      DropdownOption.fromJson({
        'state_id': 4023,
        'state_name': 'Andaman and Nicobar Islands',
      }),
      isA<DropdownOption>()
          .having((option) => option.id, 'id', '4023')
          .having(
            (option) => option.name,
            'name',
            'Andaman and Nicobar Islands',
          ),
    );
    expect(
      DropdownOption.fromJson({
        'city_id': 57837,
        'city_name': 'Bamboo Flat',
      }).name,
      'Bamboo Flat',
    );
  });

  testWidgets('registration preference dropdowns save their selections', (
    tester,
  ) async {
    final formData = ExtendedRegistrationFormData();
    final countries = [DropdownOption(id: '101', name: 'India')];
    final states = [DropdownOption(id: '4017', name: 'Andhra Pradesh')];
    final cities = [DropdownOption(id: '57837', name: 'Bamboo Flat')];
    final education = [DropdownOption(id: '87', name: 'Any Education')];
    final sects = [DropdownOption(id: '1094', name: 'Muslim - Ansari')];
    final occupations = [DropdownOption(id: '98', name: 'Any Occupation')];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => Step2MatchPreferences(
                formData: formData,
                countryList: countries,
                availableStateOptions: states,
                availableCityOptions: cities,
                educationList: education,
                sectList: sects,
                occupationList: occupations,
                marriageTimelineOptions: const ['Within 3 months'],
                maritalStatusOptions: const ['Never married'],
                addPreferredCountry: (value) {
                  setState(() => formData.preferredCountries.add(value));
                },
                addPreferredState: (value) {
                  setState(() => formData.preferredStates.add(value));
                },
                addPreferredCity: (value) {
                  setState(() => formData.preferredCities.add(value));
                },
                addOccupationPreference: (value) {
                  setState(() => formData.occupationPreferences.add(value));
                },
                addSectPreference: (value) {
                  setState(() => formData.sectPreferences.add(value));
                },
                removePreferredCountry: (value) {
                  setState(() => formData.preferredCountries.remove(value));
                },
                removePreferredState: (value) {
                  setState(() => formData.preferredStates.remove(value));
                },
                removePreferredCity: (value) {
                  setState(() => formData.preferredCities.remove(value));
                },
                removeOccupationPreference: (value) {
                  setState(() => formData.occupationPreferences.remove(value));
                },
                removeSectPreference: (value) {
                  setState(() => formData.sectPreferences.remove(value));
                },
                onChanged: () => setState(() {}),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Minimum Age'));
    await tester.tap(find.text('Minimum Age'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('22').last);
    await tester.pumpAndSettle();
    expect(formData.preferredMinAge, '22');

    await tester.ensureVisible(find.text('Add Country'));
    await tester.tap(find.text('Add Country'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('India').last);
    await tester.pumpAndSettle();
    expect(formData.preferredCountries, contains('101'));

    await tester.ensureVisible(find.text('Add State'));
    await tester.tap(find.text('Add State'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Andhra Pradesh').last);
    await tester.pumpAndSettle();
    expect(formData.preferredStates, contains('4017'));

    await tester.ensureVisible(find.text('Add City'));
    await tester.tap(find.text('Add City'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bamboo Flat').last);
    await tester.pumpAndSettle();
    expect(formData.preferredCities, contains('57837'));
  });
}
