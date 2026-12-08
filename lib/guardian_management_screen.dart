import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_config.dart';
import 'guardian_api_service.dart';

class GuardianManagementScreen extends StatefulWidget {
  const GuardianManagementScreen({super.key});

  @override
  State<GuardianManagementScreen> createState() =>
      _GuardianManagementScreenState();
}

class _GuardianManagementScreenState extends State<GuardianManagementScreen> {
  static const _accent = Color(0xffE65C63);
  static const _ink = Color(0xff173B3A);
  static const _dialCodes = <String>[
    '+1',
    '+44',
    '+61',
    '+91',
    '+92',
    '+94',
    '+49',
    '+33',
    '+39',
    '+34',
    '+971',
    '+966',
    '+20',
    '+27',
    '+81',
    '+82',
    '+86',
    '+55',
    '+52',
  ];

  final _api = GuardianApiService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _relationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _picker = ImagePicker();

  List<Map<String, dynamic>> _guardians = [];
  final Set<int> _removingIds = {};
  bool _loading = true;
  bool _adding = false;
  String? _loadError;
  String _dialCode = '+1';
  XFile? _photo;
  Uint8List? _photoBytes;

  @override
  void initState() {
    super.initState();
    _loadGuardians();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _relationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadGuardians() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final guardians = await _api.fetchGuardians();
      if (!mounted) return;
      setState(() => _guardians = guardians);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from photos'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null) return;

    try {
      final selected = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1400,
      );
      if (selected == null) return;
      final bytes = await selected.readAsBytes();
      if (bytes.length > 3 * 1024 * 1024) {
        _showMessage('Choose an image smaller than 3 MB.');
        return;
      }
      if (!mounted) return;
      setState(() {
        _photo = selected;
        _photoBytes = bytes;
      });
    } catch (error) {
      _showMessage('Could not open that image: $error');
    }
  }

  Future<void> _addGuardian() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _adding = true);
    try {
      final phone = _phoneController.text.trim();
      final result = await _api.addGuardian(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        relation: _relationController.text.trim(),
        contactNo: phone.isEmpty ? null : '$_dialCode $phone',
        photo: _photo,
      );
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _relationController.clear();
      _phoneController.clear();
      setState(() {
        _photo = null;
        _photoBytes = null;
      });
      _showMessage(
        (result['message'] ?? 'Guardian added successfully.').toString(),
      );
      await _loadGuardians();
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _confirmRemove(Map<String, dynamic> guardian) async {
    final id = int.tryParse(guardian['id']?.toString() ?? '');
    if (id == null) {
      _showMessage(
        'This guardian cannot be removed because its ID is missing.',
      );
      return;
    }
    final name = (guardian['name'] ?? 'this guardian').toString();
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove guardian?'),
        content: Text('Remove $name from your guardian list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep guardian'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _accent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldRemove != true) return;

    setState(() => _removingIds.add(id));
    try {
      await _api.removeGuardian(id);
      if (!mounted) return;
      setState(
        () => _guardians.removeWhere(
          (item) => item['id'] == id || item['id']?.toString() == id.toString(),
        ),
      );
      _showMessage('$name was removed.');
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _removingIds.remove(id));
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _photoUrl(dynamic value) {
    final photo = value?.toString().trim() ?? '';
    if (photo.isEmpty) return '';
    final uri = Uri.tryParse(photo);
    if (uri != null && (uri.hasScheme || photo.startsWith('//'))) return photo;
    final base = AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return '$base/${photo.replaceFirst(RegExp(r'^/+'), '')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff101918)
        : const Color(0xffF5F8F5);
    final surface = isDark ? const Color(0xff1A2523) : Colors.white;
    final text = isDark ? const Color(0xffF1F5F1) : const Color(0xff1B302F);
    final muted = isDark ? const Color(0xffAAB8B3) : const Color(0xff667773);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: text,
        title: const Text('Guardian Management'),
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadGuardians,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh guardians',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadGuardians,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          children: [
            _introPanel(isDark),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Your guardians',
                    style: TextStyle(
                      color: text,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${_guardians.length} added',
                  style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading && _guardians.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_loadError != null && _guardians.isEmpty)
              _errorPanel(surface, text, muted)
            else if (_guardians.isEmpty)
              _emptyPanel(surface, text, muted)
            else
              for (final guardian in _guardians) ...[
                _guardianTile(guardian, surface, text, muted, isDark),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 18),
            _addGuardianForm(surface, text, muted, isDark),
          ],
        ),
      ),
    );
  }

  Widget _introPanel(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff21413D) : _ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.diversity_1_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Family, included.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Add trusted people to your journey.',
                  style: TextStyle(color: Color(0xffD2E0DA), height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, color: Color(0xffF18A83)),
        ],
      ),
    );
  }

  Widget _errorPanel(Color surface, Color text, Color muted) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _loadError ?? 'Unable to load guardians.',
            style: TextStyle(color: text),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _loadGuardians,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('Try again', style: TextStyle(color: muted)),
          ),
        ],
      ),
    );
  }

  Widget _emptyPanel(Color surface, Color text, Color muted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accent.withValues(alpha: 0.16)),
      ),
      child: Column(
        children: [
          const Icon(Icons.group_add_outlined, color: _accent, size: 32),
          const SizedBox(height: 10),
          Text(
            'No guardians added yet',
            style: TextStyle(color: text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Add a trusted family member below.',
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget _guardianTile(
    Map<String, dynamic> guardian,
    Color surface,
    Color text,
    Color muted,
    bool isDark,
  ) {
    final name = (guardian['name'] ?? 'Guardian').toString();
    final email = (guardian['email'] ?? '').toString();
    final phone = (guardian['contact_no'] ?? '').toString();
    final relation = (guardian['relation'] ?? '').toString();
    final id = (guardian['guardian_id'] ?? 'GU${guardian['id'] ?? ''}')
        .toString();
    final verified =
        guardian['verify'] == 1 || guardian['verify']?.toString() == '1';
    final imageUrl = _photoUrl(guardian['photo']);
    final numericId = int.tryParse(guardian['id']?.toString() ?? '');
    final isRemoving = numericId != null && _removingIds.contains(numericId);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xffE2EAE5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: const Color(0xffFBE8E5),
            foregroundImage: imageUrl.isEmpty ? null : NetworkImage(imageUrl),
            child: imageUrl.isEmpty
                ? Text(
                    name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: text,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    _tag(
                      id,
                      isDark
                          ? const Color(0xff283532)
                          : const Color(0xffEFF4F0),
                      muted,
                    ),
                  ],
                ),
                if (relation.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    relation,
                    style: const TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    email,
                    style: TextStyle(color: muted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    phone,
                    style: TextStyle(color: muted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                _tag(
                  verified ? 'Verified' : 'Invitation pending',
                  verified ? const Color(0xffE5F4EB) : const Color(0xffFFF2D9),
                  verified ? const Color(0xff28734A) : const Color(0xff996A13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Remove guardian',
            onPressed: isRemoving ? null : () => _confirmRemove(guardian),
            icon: isRemoving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline_rounded),
            color: _accent,
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _addGuardianForm(Color surface, Color text, Color muted, bool isDark) {
    final border = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xffDCE5DF);
    final fill = isDark ? const Color(0xff111A18) : const Color(0xffFBFCFA);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add a guardian',
              style: TextStyle(
                color: text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'They will receive an invitation by email.',
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 16),
            _field(
              controller: _nameController,
              label: 'Full name',
              icon: Icons.person_outline_rounded,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a name.'
                  : null,
              fill: fill,
              border: border,
              text: text,
            ),
            const SizedBox(height: 11),
            _field(
              controller: _emailController,
              label: 'Email address',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty ||
                    !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
              fill: fill,
              border: border,
              text: text,
            ),
            const SizedBox(height: 11),
            _field(
              controller: _relationController,
              label: 'Relation to you',
              icon: Icons.family_restroom_rounded,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter their relation to you.'
                  : null,
              fill: fill,
              border: border,
              text: text,
            ),
            const SizedBox(height: 11),
            LayoutBuilder(
              builder: (context, constraints) {
                final dialCodeField = DropdownButtonFormField<String>(
                  initialValue: _dialCode,
                  isExpanded: true,
                  decoration: _decoration(
                    'Code',
                    Icons.public_rounded,
                    fill,
                    border,
                  ),
                  items: [
                    for (final code in _dialCodes)
                      DropdownMenuItem(value: code, child: Text(code)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _dialCode = value);
                  },
                );
                final phoneField = _field(
                  controller: _phoneController,
                  label: 'Phone (optional)',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  fill: fill,
                  border: border,
                  text: text,
                );

                if (constraints.maxWidth < 340) {
                  return Column(
                    children: [
                      dialCodeField,
                      const SizedBox(height: 11),
                      phoneField,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 112, child: dialCodeField),
                    const SizedBox(width: 9),
                    Expanded(child: phoneField),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            _photoPicker(text, muted, border),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _adding ? null : _addGuardian,
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _adding
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.person_add_alt_1_rounded),
                label: Text(_adding ? 'Sending invitation...' : 'Add guardian'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color fill,
    required Color border,
    required Color text,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: text),
      decoration: _decoration(label, icon, fill, border),
    );
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
    Color fill,
    Color border,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _accent, width: 1.5),
      ),
    );
  }

  Widget _photoPicker(Color text, Color muted, Color border) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 58,
            height: 58,
            color: const Color(0xffFBE8E5),
            child: _photoBytes == null
                ? const Icon(
                    Icons.person_outline_rounded,
                    color: _accent,
                    size: 28,
                  )
                : Image.memory(_photoBytes!, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _photo?.name ?? 'Guardian photo',
                style: TextStyle(color: text, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                'Optional · up to 3 MB',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          onPressed: _choosePhoto,
          tooltip: _photo == null ? 'Choose photo' : 'Change photo',
          icon: Icon(
            _photo == null ? Icons.add_a_photo_outlined : Icons.edit_outlined,
          ),
          style: IconButton.styleFrom(side: BorderSide(color: border)),
        ),
        if (_photo != null)
          IconButton(
            onPressed: () => setState(() {
              _photo = null;
              _photoBytes = null;
            }),
            tooltip: 'Remove photo',
            icon: const Icon(Icons.close_rounded),
          ),
      ],
    );
  }
}
