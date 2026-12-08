import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'auth_service.dart';
import 'login_screen.dart';
import 'profile_api_service.dart';

const _profilePrimary = Color(0xffE91E63);
const _profileMuted = Color(0xff65717D);
const _profileBorder = Color(0xffE7E9EC);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.profile});

  final Map<String, dynamic> profile;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileApiService _api = ProfileApiService();
  final ImagePicker _imagePicker = ImagePicker();
  late Map<String, dynamic> _profile;
  Map<String, dynamic> _preferences = {};
  Map<String, dynamic> _privacy = {};
  Map<String, dynamic> _verification = {};
  Map<String, dynamic> _profileOptions = {};
  Map<String, dynamic> _preferenceOptions = {};
  List<String?> _photos = List<String?>.filled(6, null);
  String? _galleryError;
  String? _loadError;
  bool _loading = true;
  bool _saving = false;
  bool _deletingAccount = false;

  @override
  void initState() {
    super.initState();
    _profile = Map<String, dynamic>.from(widget.profile);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final profile = await _api.fetchProfile();
      final results = await Future.wait<Object?>([
        _api.fetchPreferences().catchError((_) => null),
        _api.fetchPrivacySettings().catchError((_) => <String, dynamic>{}),
        _api.fetchVerification().catchError((_) => <String, dynamic>{}),
        _api.fetchDropdownOptions().catchError((_) => <String, dynamic>{}),
        _api.fetchPreferenceOptions().catchError((_) => <String, dynamic>{}),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _preferences = (results[0] as Map<String, dynamic>?) ?? {};
        _privacy = (results[1] as Map<String, dynamic>?) ?? {};
        _verification = (results[2] as Map<String, dynamic>?) ?? {};
        _profileOptions = (results[3] as Map<String, dynamic>?) ?? {};
        _preferenceOptions = (results[4] as Map<String, dynamic>?) ?? {};
        _loading = false;
      });
      await _loadGallery();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadGallery() async {
    final matriId = _string(_profile['matriId']);
    if (matriId.isEmpty) return;
    try {
      final photos = await _api.fetchGallery(matriId);
      if (!mounted) return;
      setState(() {
        _photos = photos;
        _galleryError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _galleryError = error.toString());
    }
  }

  String _string(dynamic value) => value?.toString().trim() ?? '';

  bool _truthy(dynamic value) {
    if (value is bool) return value;
    final text = _string(value).toLowerCase();
    return text == '1' || text == 'true' || text == 'yes';
  }

  String _display(dynamic value) {
    final text = _string(value);
    return text.isEmpty || text == 'null' ? 'Not provided' : text;
  }

  Future<void> _editProfileField({
    required String label,
    required String key,
    String? updateKey,
    String? optionKey,
    String? idKey,
    bool multiline = false,
  }) async {
    final options = optionKey == null
        ? <Map<String, dynamic>>[]
        : _optionList(_profileOptions[optionKey]);
    final controller = TextEditingController(text: _string(_profile[key]));
    var selected = _string(idKey == null ? _profile[key] : _profile[idKey]);
    final result = await showDialog<Object?>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit $label'),
          content: options.isNotEmpty
              ? DropdownButtonFormField<String>(
                  initialValue:
                      options.any((item) => _string(item['value']) == selected)
                      ? selected
                      : null,
                  isExpanded: true,
                  items: options
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: _string(item['value']),
                          child: Text(
                            _string(item['label']),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setDialogState(() => selected = value ?? ''),
                  decoration: const InputDecoration(labelText: 'Select value'),
                )
              : TextField(
                  controller: controller,
                  autofocus: true,
                  maxLines: multiline ? 5 : 1,
                  decoration: InputDecoration(labelText: label),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                options.isNotEmpty ? selected : controller.text.trim(),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;
    final value = result.toString();
    final payload = <String, dynamic>{updateKey ?? key: value};
    if (idKey != null) payload[updateKey ?? idKey] = value;
    await _saveProfile(payload);
  }

  Future<void> _saveProfile(Map<String, dynamic> values) async {
    setState(() => _saving = true);
    try {
      await _api.updateProfile(values);
      final updated = await _api.fetchProfile();
      if (!mounted) return;
      setState(() => _profile = updated);
      _message('Profile updated.');
    } catch (error) {
      _message(error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<Map<String, dynamic>> _optionList(dynamic value) => value is List
      ? value
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList()
      : <Map<String, dynamic>>[];

  Future<void> _editPreference({
    required String label,
    required String key,
    String? optionKey,
    bool multiple = false,
  }) async {
    final options = optionKey == null
        ? <Map<String, dynamic>>[]
        : _optionList(_preferenceOptions[optionKey]);
    dynamic value;
    if (options.isEmpty) {
      final controller = TextEditingController(
        text: _string(_preferences[key]),
      );
      value = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Edit $label'),
          content: TextField(
            controller: controller,
            keyboardType: key == 'age' || key == 'toAge'
                ? TextInputType.number
                : TextInputType.text,
            maxLines: key == 'expectations' ? 4 : 1,
            decoration: InputDecoration(labelText: label),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        ),
      );
      controller.dispose();
    } else if (multiple) {
      final current = _string(_preferences[key])
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toSet();
      value = await showDialog<List<String>>(
        context: context,
        builder: (context) {
          final selected = Set<String>.from(current);
          return StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: Text(label),
              content: SizedBox(
                width: 360,
                child: ListView(
                  shrinkWrap: true,
                  children: options.map((item) {
                    final optionValue = _string(item['value']);
                    return CheckboxListTile(
                      value: selected.contains(optionValue),
                      title: Text(_string(item['label'])),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (checked) => setDialogState(() {
                        if (checked == true) {
                          selected.add(optionValue);
                        } else {
                          selected.remove(optionValue);
                        }
                      }),
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, selected.toList()),
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        },
      );
    } else {
      final current = _string(_preferences[key]);
      value = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(label),
          children: [
            ...options.map((item) {
              final optionValue = _string(item['value']);
              return ListTile(
                leading: Icon(
                  current == optionValue
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(_string(item['label'])),
                onTap: () => Navigator.pop(context, optionValue),
              );
            }),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
    }
    if (value == null || !mounted) return;
    try {
      final updated = await _api.updatePreferences({key: value});
      if (!mounted) return;
      setState(() => _preferences = updated ?? {..._preferences, key: value});
      _message('Partner preference updated.');
    } catch (error) {
      _message(error.toString());
    }
  }

  Future<void> _updatePrivacy(String section, String key, bool value) async {
    final currentSection = _privacy[section] is Map
        ? Map<String, dynamic>.from(_privacy[section] as Map)
        : <String, dynamic>{};
    final updatedSection = {...currentSection, key: value};
    try {
      final updated = await _api.updatePrivacySettings({
        section: updatedSection,
      });
      if (!mounted) return;
      setState(() => _privacy = updated);
    } catch (error) {
      _message(error.toString());
    }
  }

  Future<void> _changePhone() async {
    final countryController = TextEditingController(text: '+91');
    final phoneController = TextEditingController();
    final phone = await showDialog<(String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change phone number'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: countryController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Country code'),
            ),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'New phone number'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              countryController.text.trim(),
              phoneController.text.trim(),
            )),
            child: const Text('Send code'),
          ),
        ],
      ),
    );
    countryController.dispose();
    phoneController.dispose();
    if (phone == null || phone.$2.isEmpty || !mounted) return;
    try {
      await _api.requestPhoneChange(countryCode: phone.$1, phone: phone.$2);
      if (!mounted) return;
      final otpController = TextEditingController();
      final otp = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Verify new number'),
          content: TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Verification code'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, otpController.text.trim()),
              child: const Text('Verify'),
            ),
          ],
        ),
      );
      otpController.dispose();
      if (otp == null || otp.isEmpty || !mounted) return;
      await _api.verifyPhoneChange(otp);
      await _load();
      if (mounted) _message('Phone number verified and updated.');
    } catch (error) {
      _message(error.toString());
    }
  }

  Future<void> _changeEmail() async {
    final controller = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change email address'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'New email address'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Send verification'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (email == null || email.isEmpty || !mounted) return;
    try {
      await _api.requestEmailChange(email);
      _message('Verification link sent to $email.');
    } catch (error) {
      _message(error.toString());
    }
  }

  Future<void> _pickPhoto(int slot) async {
    final matriId = _string(_profile['matriId']);
    if (matriId.isEmpty) return;
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 86,
      );
      if (image == null) return;
      await _api.uploadPhoto(matriId: matriId, slotIndex: slot, image: image);
      await _loadGallery();
      if (mounted) _message('Photo uploaded.');
    } catch (error) {
      _message(error.toString());
    }
  }

  Future<void> _deletePhoto(int slot) async {
    final matriId = _string(_profile['matriId']);
    if (matriId.isEmpty) return;
    try {
      await _api.deletePhoto(matriId: matriId, slotIndex: slot);
      await _loadGallery();
      if (mounted) _message('Photo removed.');
    } catch (error) {
      _message(error.toString());
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete your account?'),
        content: const Text(
          'This permanently deletes your account and associated profile data. '
          'It cannot be undone. Deleting your account does not cancel active '
          'Apple App Store or Google Play subscriptions; cancel those separately '
          'in your store settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingAccount = true);
    try {
      await _api.deleteAccount();
      await AuthService().clearAuth();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (error) {
      _message(error.toString());
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: _profilePrimary)),
      );
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Profile')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 42,
                  color: _profileMuted,
                ),
                const SizedBox(height: 12),
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final name = _display(_profile['name']);
    final verifiedLevels = (_verification['levels'] as List?) ?? const [];
    final currentLevel =
        int.tryParse(_string(_verification['currentLevel'])) ?? 0;
    final maxLevel =
        int.tryParse(_string(_verification['maxLevel'])) ??
        verifiedLevels.length;
    final progress = maxLevel == 0
        ? 0.0
        : (currentLevel / maxLevel).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xff101820)
          : const Color(0xffF7F8F8),
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _load,
            tooltip: 'Refresh profile',
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _PageSection(
            child: Row(
              children: [
                _ProfileAvatar(name: name, photo: _photos.first),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'ID ${_display(_profile['matriId'])}',
                        style: const TextStyle(color: _profileMuted),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          _ProfileTag(_display(_profile['gender'])),
                          _ProfileTag('Age ${_display(_profile['age'])}'),
                          _ProfileTag(_display(_profile['religion'])),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Photo gallery',
            subtitle: 'Add or remove profile photos.',
            trailing: IconButton(
              onPressed: _loadGallery,
              tooltip: 'Refresh photos',
              icon: const Icon(Icons.refresh, size: 20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_galleryError != null) ...[
                  Text(
                    _galleryError!,
                    style: const TextStyle(color: _profileMuted),
                  ),
                  const SizedBox(height: 8),
                ],
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 9,
                    crossAxisSpacing: 9,
                  ),
                  itemBuilder: (context, index) => _PhotoSlot(
                    photo: _photos[index],
                    isMain: index == 0,
                    onAdd: () => _pickPhoto(index),
                    onDelete: _photos[index] == null
                        ? null
                        : () => _deletePhoto(index),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Profile details',
            subtitle: 'Keep your information current for better matches.',
            trailing: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            child: Column(
              children: [
                _editRow('Name', 'name'),
                _editRow('About me', 'about', multiline: true),
                _editRow(
                  'Education',
                  'education',
                  optionKey: 'educations',
                  idKey: 'educationId',
                  updateKey: 'educationId',
                ),
                _editRow(
                  'Profession',
                  'profession',
                  optionKey: 'occupations',
                  idKey: 'professionId',
                  updateKey: 'professionId',
                ),
                _editRow(
                  'Marital status',
                  'maritalStatus',
                  optionKey: 'maritalStatus',
                ),
                _editRow(
                  'Height',
                  'height',
                  optionKey: 'heights',
                  idKey: 'heightId',
                  updateKey: 'heightId',
                ),
                _editRow(
                  'Religion',
                  'religion',
                  optionKey: 'religions',
                  idKey: 'religionId',
                  updateKey: 'religionId',
                ),
                _editRow(
                  'Mother tongue',
                  'motherTongue',
                  optionKey: 'motherTongues',
                  idKey: 'motherTongueId',
                  updateKey: 'motherTongueId',
                ),
                _readRow(
                  'Location',
                  [
                    _profile['city'],
                    _profile['state'],
                    _profile['country'],
                  ].where((value) => _string(value).isNotEmpty).join(', '),
                ),
                _editRow('Diet', 'dietHabits'),
                _editRow('Smoking', 'smokeHabits'),
                _editRow('Drinking', 'drinkingHabits'),
                _editRow('Family type', 'familyType'),
                _editRow('Family status', 'familyStatus'),
                _editRow('Family value', 'familyValue'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Partner preferences',
            subtitle: 'Choose the qualities you are looking for.',
            child: Column(
              children: [
                _preferenceRow('Age from', 'age'),
                _preferenceRow('Age to', 'toAge'),
                _preferenceRow(
                  'Marital status',
                  'maritalStatus',
                  optionKey: 'maritalStatus',
                ),
                _preferenceRow(
                  'Physical status',
                  'physicalStatus',
                  optionKey: 'physicalStatus',
                ),
                _preferenceRow(
                  'Education',
                  'education',
                  optionKey: 'educations',
                  multiple: true,
                ),
                _preferenceRow(
                  'Profession',
                  'occupation',
                  optionKey: 'occupations',
                  multiple: true,
                ),
                _preferenceRow(
                  'Employment',
                  'employedIn',
                  optionKey: 'employedIn',
                ),
                _preferenceRow(
                  'Diet',
                  'eatingHabits',
                  optionKey: 'eatingHabits',
                ),
                _preferenceRow(
                  'Smoking',
                  'smokingHabits',
                  optionKey: 'smokingHabits',
                ),
                _preferenceRow(
                  'Drinking',
                  'drinkHabits',
                  optionKey: 'drinkHabits',
                ),
                _preferenceRow(
                  'Country',
                  'country',
                  optionKey: 'countries',
                  multiple: true,
                ),
                _preferenceRow(
                  'Religion',
                  'religion',
                  optionKey: 'religions',
                  multiple: true,
                ),
                _preferenceRow('Expectations', 'expectations'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Verification',
            subtitle: 'Current level $currentLevel of $maxLevel',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                  color: _profilePrimary,
                ),
                const SizedBox(height: 12),
                if (verifiedLevels.isEmpty)
                  const Text('Verification status is unavailable.')
                else
                  ...verifiedLevels.map((item) {
                    final level = item is Map
                        ? Map<String, dynamic>.from(item)
                        : <String, dynamic>{};
                    final isVerified =
                        _string(level['status']).toLowerCase() == 'verified';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isVerified
                            ? Icons.verified_rounded
                            : Icons.radio_button_unchecked,
                        color: isVerified
                            ? const Color(0xff2E8B57)
                            : _profileMuted,
                      ),
                      title: Text(
                        'Level ${level['level']}: ${_display(level['title'])}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        (level['details'] as List? ?? const []).join(' · '),
                      ),
                      trailing: Text(
                        isVerified ? 'Verified' : 'Pending',
                        style: TextStyle(
                          color: isVerified
                              ? const Color(0xff2E8B57)
                              : _profileMuted,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Privacy',
            subtitle: 'Control which parts of your profile are visible.',
            child: Column(
              children: [
                _privacyToggle('Profile visible', 'profile', 'profileVisible'),
                _privacyToggle('Photos visible', 'photos', 'photoVisible'),
                _privacyToggle('Show phone', 'contact', 'showPhone'),
                _privacyToggle('Show email', 'contact', 'showEmail'),
                _privacyToggle('Family details', 'advanced', 'showFamily'),
                _privacyToggle('Hobbies', 'advanced', 'showHobbies'),
                _privacyToggle(
                  'Partner preferences',
                  'advanced',
                  'showPreferences',
                ),
                _privacyToggle('Location', 'advanced', 'showLocation'),
                _privacyToggle('Community', 'advanced', 'showCommunity'),
                _privacyToggle('Lifestyle', 'advanced', 'showLifestyle'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Contact details',
            subtitle: 'Changes take effect only after verification.',
            child: Column(
              children: [
                _readRow('Phone', _profile['phone'] ?? _profile['contact_no']),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _changePhone,
                    icon: const Icon(Icons.phone_android),
                    label: const Text('Change phone'),
                  ),
                ),
                _readRow('Email', _profile['email'] ?? _profile['email_id']),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _changeEmail,
                    icon: const Icon(Icons.email_outlined),
                    label: const Text('Change email'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Delete account',
            subtitle: 'Permanently remove your account and profile data.',
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _deletingAccount ? null : _deleteAccount,
                icon: _deletingAccount
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_forever_outlined),
                label: Text(
                  _deletingAccount ? 'Deleting account...' : 'Delete account',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xffB42318),
                  side: const BorderSide(color: Color(0xffD92D20)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editRow(
    String label,
    String key, {
    String? optionKey,
    String? idKey,
    String? updateKey,
    bool multiline = false,
  }) {
    final value = _display(_profile[key]);
    return _ValueRow(
      label: label,
      value: value,
      editable: !_saving,
      onEdit: () => _editProfileField(
        label: label,
        key: key,
        optionKey: optionKey,
        idKey: idKey,
        updateKey: updateKey,
        multiline: multiline,
      ),
    );
  }

  Widget _readRow(String label, dynamic value) =>
      _ValueRow(label: label, value: _display(value));

  Widget _preferenceRow(
    String label,
    String key, {
    String? optionKey,
    bool multiple = false,
  }) {
    final value = _preferences[key];
    final displayKey = switch (key) {
      'education' => 'educationNames',
      'occupation' => 'occupationNames',
      'country' => 'countryNames',
      'religion' => 'religionNames',
      _ => key,
    };
    return _ValueRow(
      label: label,
      value: _display(_preferences[displayKey] ?? value),
      editable: true,
      onEdit: () => _editPreference(
        label: label,
        key: key,
        optionKey: optionKey,
        multiple: multiple,
      ),
    );
  }

  Widget _privacyToggle(String label, String section, String key) {
    final values = _privacy[section] is Map
        ? _privacy[section] as Map
        : const {};
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 14)),
      value: _truthy(values[key]),
      activeTrackColor: _profilePrimary,
      onChanged: (value) => _updatePrivacy(section, key, value),
    );
  }
}

class _PageSection extends StatelessWidget {
  const _PageSection({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _profileBorder),
    ),
    child: child,
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => _PageSection(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(color: _profileMuted, height: 1.35),
          ),
        ],
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    this.editable = false,
    this.onEdit,
  });
  final String label;
  final String value;
  final bool editable;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 118,
          child: Text(label, style: const TextStyle(color: _profileMuted)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, height: 1.3),
          ),
        ),
        if (editable)
          IconButton(
            onPressed: onEdit,
            tooltip: 'Edit $label',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.edit_outlined,
              size: 18,
              color: _profilePrimary,
            ),
          ),
      ],
    ),
  );
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.name, required this.photo});
  final String name;
  final String? photo;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 39,
    backgroundColor: const Color(0xffFCE4EC),
    backgroundImage: photo == null ? null : NetworkImage(photo!),
    child: photo == null
        ? Text(
            name.isEmpty ? 'M' : name.characters.first.toUpperCase(),
            style: const TextStyle(
              color: _profilePrimary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          )
        : null,
  );
}

class _ProfileTag extends StatelessWidget {
  const _ProfileTag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xffFCE4EC),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: _profilePrimary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({
    required this.photo,
    required this.isMain,
    required this.onAdd,
    this.onDelete,
  });
  final String? photo;
  final bool isMain;
  final VoidCallback onAdd;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (photo != null)
          Image.network(
            photo!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const ColoredBox(
              color: Color(0xffF1F2F3),
              child: Icon(Icons.broken_image_outlined, color: _profileMuted),
            ),
          )
        else
          Material(
            color: const Color(0xffF2F3F4),
            child: InkWell(
              onTap: onAdd,
              child: const Icon(
                Icons.add_photo_alternate_outlined,
                color: _profileMuted,
                size: 28,
              ),
            ),
          ),
        if (photo != null && isMain)
          const Positioned(left: 6, bottom: 6, child: _PhotoLabel()),
        if (onDelete != null)
          Positioned(
            right: 4,
            top: 4,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onDelete,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(5),
                  child: Icon(
                    Icons.delete_outline,
                    size: 17,
                    color: Color(0xffB42318),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _PhotoLabel extends StatelessWidget {
  const _PhotoLabel();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: _profilePrimary,
      borderRadius: BorderRadius.circular(4),
    ),
    child: const Text(
      'Main',
      style: TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
