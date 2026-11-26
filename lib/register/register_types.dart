import 'package:flutter/material.dart';

enum VisibilityLevel { visible, blur, hidden, request }

Map<String, String> serializeVisibilitySettings(
  Map<String, VisibilityLevel> settings,
) {
  return settings.map((key, value) => MapEntry(key, value.name));
}

class DropdownOption {
  final String id;
  final String name;

  DropdownOption({required this.id, required this.name});

  factory DropdownOption.fromJson(Map<String, dynamic> json) {
    final id =
        json['id'] ?? json['country_id'] ?? json['state_id'] ?? json['city_id'];
    final name =
        json['name'] ??
        json['country_name'] ??
        json['state_name'] ??
        json['city_name'];

    if (id == null || name == null || name.toString().trim().isEmpty) {
      throw const FormatException('Dropdown item is missing its id or name');
    }

    return DropdownOption(id: id.toString(), name: name.toString());
  }
}

class PrivacyOption {
  final String keyName;
  final String field;
  final List<VisibilityLevel> options;

  PrivacyOption({
    required this.keyName,
    required this.field,
    required this.options,
  });
}

class VisibilityLabel {
  final String label;
  final IconData icon;
  final String colorClass;

  VisibilityLabel({
    required this.label,
    required this.icon,
    required this.colorClass,
  });
}

class SeriousIntentTag {
  final int id;
  final String slug;
  final String label;
  final int? sortOrder;

  SeriousIntentTag({
    required this.id,
    required this.slug,
    required this.label,
    this.sortOrder,
  });

  factory SeriousIntentTag.fromJson(Map<String, dynamic> json) {
    return SeriousIntentTag(
      id: int.tryParse(json['id'].toString()) ?? 0,
      slug: (json['slug'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      sortOrder: json['sort_order'] == null
          ? null
          : int.tryParse(json['sort_order'].toString()),
    );
  }
}

class StepOneMiniStep {
  final String key;
  final int stepNumber;
  final String title;
  final String heading;
  final String description;

  StepOneMiniStep({
    required this.key,
    required this.stepNumber,
    required this.title,
    required this.heading,
    required this.description,
  });
}

class ExtendedRegistrationFormData {
  String firstName;
  String lastName;
  String email;
  String contactNumber;
  String dateOfBirth;
  String country;
  String state;
  String city;
  String occupation;
  String maritalStatus;
  String profileCreatedBy;
  String password;
  String confirmPassword;
  String height;
  String gender;
  String religion;

  String preferredMinAge;
  String preferredMaxAge;
  String preferredLocation;
  List<String> preferredCountries;
  List<String> preferredStates;
  List<String> preferredCities;
  String minimumEducation;
  String marriageTimeline;
  List<String> maritalStatusPreference;
  List<String> sectPreferences;
  List<String> occupationPreferences;

  Map<String, VisibilityLevel> privacySettings;

  String intentions;
  String religiousPractice;
  String hijabNiqabPreference;
  String livingArrangement;
  String workingAfterMarriage;
  String dowryStance;
  String familyInvolvementLevel;

  ExtendedRegistrationFormData({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.contactNumber = '',
    this.dateOfBirth = '',
    this.country = '',
    this.state = '',
    this.city = '',
    this.occupation = '',
    this.maritalStatus = '',
    this.profileCreatedBy = '',
    this.password = '',
    this.confirmPassword = '',
    this.height = '',
    this.gender = '',
    this.religion = '',
    this.preferredMinAge = '',
    this.preferredMaxAge = '',
    this.preferredLocation = '',
    List<String>? preferredCountries,
    List<String>? preferredStates,
    List<String>? preferredCities,
    this.minimumEducation = '',
    this.marriageTimeline = '',
    List<String>? maritalStatusPreference,
    List<String>? sectPreferences,
    List<String>? occupationPreferences,
    Map<String, VisibilityLevel>? privacySettings,
    this.intentions = '',
    this.religiousPractice = '',
    this.hijabNiqabPreference = '',
    this.livingArrangement = '',
    this.workingAfterMarriage = '',
    this.dowryStance = '',
    this.familyInvolvementLevel = '',
  }) : preferredCountries = preferredCountries ?? [],
       preferredStates = preferredStates ?? [],
       preferredCities = preferredCities ?? [],
       maritalStatusPreference = maritalStatusPreference ?? [],
       sectPreferences = sectPreferences ?? [],
       occupationPreferences = occupationPreferences ?? [],
       privacySettings =
           privacySettings ??
           {
             'profilePhoto': VisibilityLevel.blur,
             'fullNameVisibility': VisibilityLevel.visible,
             'phoneNumberVisibility': VisibilityLevel.hidden,
             'familyDetailsVisibility': VisibilityLevel.request,
             'incomeVisibility': VisibilityLevel.hidden,
             'exactLocationVisibility': VisibilityLevel.visible,
             'workplaceVisibility': VisibilityLevel.request,
           };
}

class ExtendedFormErrors {
  final Map<String, String> values;

  ExtendedFormErrors([Map<String, String>? initial]) : values = initial ?? {};

  String? operator [](String key) => values[key];
  void operator []=(String key, String value) => values[key] = value;
  bool get hasErrors => values.isNotEmpty;
  void clear() => values.clear();
}
