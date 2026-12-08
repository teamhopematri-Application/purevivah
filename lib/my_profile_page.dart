import 'package:flutter/material.dart';

const Color kMyProfilePrimary = Color(0xffE91E63);
const Color kMyProfileCardBorder = Color(0xffECE9F3);

class MyProfilePage extends StatefulWidget {
  final Map<String, dynamic> profile;

  const MyProfilePage({super.key, required this.profile});

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  bool isEditing = false;
  int selectedTab = 0;

  String _displayName() {
    final first =
        (widget.profile['firstName'] ?? widget.profile['f_name'] ?? '')
            .toString()
            .trim();
    final last = (widget.profile['lastName'] ?? widget.profile['l_name'] ?? '')
        .toString()
        .trim();
    final name = ('$first $last').trim();
    if (name.isNotEmpty) return name;
    final email = (widget.profile['email'] ?? '').toString().trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Member';
  }

  String? _photoUrl() {
    final raw = (widget.profile['photo1'] ?? widget.profile['photo_url'] ?? '')
        .toString()
        .trim();
    return raw.isEmpty ? null : raw;
  }

  String _matriId() =>
      (widget.profile['matriId'] ?? widget.profile['matri_id'] ?? '—')
          .toString();
  String _gender() => (widget.profile['gender'] ?? '—').toString();
  String _age() => (widget.profile['age'] ?? '—').toString();
  String _religion() => (widget.profile['religion'] ?? '—').toString();
  String _occupation() =>
      (widget.profile['occupation'] ?? widget.profile['profession'] ?? '—')
          .toString();
  String _location() {
    final parts =
        [
              widget.profile['city'],
              widget.profile['state'],
              widget.profile['country'],
            ]
            .where((e) => e != null && e.toString().trim().isNotEmpty)
            .map((e) => e.toString().trim())
            .toList();
    return parts.isEmpty ? 'Location not available' : parts.join(', ');
  }

  bool _isTrue(dynamic value) {
    if (value is bool) return value;
    final text = value?.toString().trim().toLowerCase();
    return text == 'true' || text == '1' || text == 'yes';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xff0F172A)
        : const Color(0xffFFF8FB);
    final surface = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : kMyProfileCardBorder;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);
    final name = _displayName();
    final initials = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0])
        .take(2)
        .join()
        .toUpperCase();

    final verificationLevels = [
      _VerificationItem(
        level: 1,
        title: 'Contact & Email Verified',
        details: ['Contact no. verified', 'Email verified'],
        verified: true,
      ),
      _VerificationItem(
        level: 2,
        title: 'Profile Details Verified',
        details: [
          'Basic profile details checked',
          'Identity/profile fields reviewed',
        ],
        verified: false,
      ),
      _VerificationItem(
        level: 3,
        title: 'Intent Call',
        details: ['Intent discussed', 'Readiness confirmed'],
        verified: false,
      ),
      _VerificationItem(
        level: 4,
        title: 'Guardian & Family',
        details: ['Guardian/family discussion', 'Family-side validation'],
        verified: false,
      ),
      _VerificationItem(
        level: 5,
        title: 'Vouched Profile',
        details: ['Final trust validation', 'Vouched by process'],
        verified: false,
      ),
    ];

    final completed = verificationLevels.where((item) => item.verified).length;
    final progress = completed / verificationLevels.length;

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
          tooltip: 'Back',
        ),
        title: Text(
          'My Profile',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => isEditing = !isEditing),
            icon: Icon(
              isEditing ? Icons.check_rounded : Icons.edit_outlined,
              color: kMyProfilePrimary,
            ),
            label: Text(
              isEditing ? 'Done' : 'Edit',
              style: const TextStyle(
                color: kMyProfilePrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
              children: [
                _HeroProfileCard(
                  isDark: isDark,
                  surface: surface,
                  border: border,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  photoUrl: _photoUrl(),
                  initials: initials,
                  name: name,
                  matriId: _matriId(),
                  gender: _gender(),
                  age: _age(),
                  religion: _religion(),
                  isEditing: isEditing,
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Basic Details',
                  subtitle: 'Live values mirrored from the dashboard.',
                  surface: surface,
                  border: border,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  child: Column(
                    children: [
                      _InfoRow(label: 'Name', value: name),
                      _InfoRow(label: 'Matri ID', value: _matriId()),
                      _InfoRow(label: 'Gender', value: _gender()),
                      _InfoRow(label: 'Age', value: _age()),
                      _InfoRow(label: 'Religion', value: _religion()),
                      _InfoRow(label: 'Profession', value: _occupation()),
                      _InfoRow(label: 'Location', value: _location()),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Verification Level',
                  subtitle:
                      'Level 1 is verified. The remaining steps show verify buttons.',
                  surface: surface,
                  border: border,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xffE5E7EB),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            kMyProfilePrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${(progress * 100).round()}% complete',
                        style: TextStyle(color: textSecondary, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      ...verificationLevels.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _VerificationTile(
                            item: item,
                            isDark: isDark,
                            accent: kMyProfilePrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Photo Uploads',
                  subtitle:
                      'Restore photo slots and keep the main profile image visible.',
                  surface: surface,
                  border: border,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  child: _GalleryGrid(
                    isDark: isDark,
                    primary: kMyProfilePrimary,
                  ),
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Profile Tabs',
                  subtitle:
                      'Switch between profile areas without losing context.',
                  surface: surface,
                  border: border,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  child: Column(
                    children: [
                      _TabBarRow(
                        isDark: isDark,
                        selectedTab: selectedTab,
                        onTabChanged: (index) =>
                            setState(() => selectedTab = index),
                      ),
                      const SizedBox(height: 16),
                      _TabContent(
                        isDark: isDark,
                        selectedTab: selectedTab,
                        isEditing: isEditing,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        primary: kMyProfilePrimary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _SectionCard(
                  title: 'Visibility Settings',
                  subtitle:
                      'Keep the existing privacy and dowry controls available.',
                  surface: surface,
                  border: border,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  child: Column(
                    children: [
                      _ToggleRow(
                        label: 'Show email',
                        value: _isTrue(widget.profile['showEmail']),
                      ),
                      _ToggleRow(
                        label: 'Show contact',
                        value: _isTrue(widget.profile['showContact']),
                      ),
                      _ToggleRow(
                        label: 'Dowry pledge',
                        value:
                            (widget.profile['dowry'] ?? '')
                                .toString()
                                .toLowerCase() ==
                            'pledged',
                      ),
                      _ToggleRow(
                        label: 'Managed by broker',
                        value: _isTrue(widget.profile['managedByBroker']),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomNavBar(isDark: isDark),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroProfileCard extends StatelessWidget {
  final bool isDark;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final String? photoUrl;
  final String initials;
  final String name;
  final String matriId;
  final String gender;
  final String age;
  final String religion;
  final bool isEditing;

  const _HeroProfileCard({
    required this.isDark,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.photoUrl,
    required this.initials,
    required this.name,
    required this.matriId,
    required this.gender,
    required this.age,
    required this.religion,
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.06),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      gradient: photoUrl == null
                          ? const LinearGradient(
                              colors: [Color(0xffFCE7F3), Color(0xffF3E8FF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      image: photoUrl != null
                          ? DecorationImage(
                              fit: BoxFit.cover,
                              image: NetworkImage(photoUrl!),
                            )
                          : null,
                    ),
                    child: photoUrl == null
                        ? Center(
                            child: Text(
                              initials.isEmpty ? 'M' : initials,
                              style: const TextStyle(
                                color: kMyProfilePrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xff10B981),
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 2),
                        ),
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      matriId,
                      style: TextStyle(
                        color: textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _HeroChip(
                          text: gender,
                          bg: const Color(0xffEEF2FF),
                          fg: const Color(0xff4F46E5),
                        ),
                        _HeroChip(
                          text: 'Age $age',
                          bg: const Color(0xffFCE7F3),
                          fg: const Color(0xffBE185D),
                        ),
                        _HeroChip(
                          text: religion,
                          bg: const Color(0xffE0F2FE),
                          fg: const Color(0xff0369A1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : const Color(0xffFCFCFD),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profile completion',
                        style: TextStyle(
                          color: textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: 0.92,
                          minHeight: 10,
                          backgroundColor: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xffE5E7EB),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            kMyProfilePrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffFCE7F3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isEditing ? 'Editing' : 'View mode',
                    style: const TextStyle(
                      color: kMyProfilePrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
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

class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: textSecondary, height: 1.45)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 124,
            child: Text(
              label,
              style: TextStyle(
                color: textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: textPrimary,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationItem {
  final int level;
  final String title;
  final List<String> details;
  final bool verified;

  const _VerificationItem({
    required this.level,
    required this.title,
    required this.details,
    required this.verified,
  });
}

class _VerificationTile extends StatelessWidget {
  final _VerificationItem item;
  final bool isDark;
  final Color accent;

  const _VerificationTile({
    required this.item,
    required this.isDark,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceMuted = isDark
        ? Colors.white.withValues(alpha: 0.03)
        : const Color(0xffFCFCFD);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xffECE9F3);
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceMuted,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.verified
                  ? const Color(0xffDCFCE7)
                  : const Color(0xffFCE7F3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.verified
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              color: item.verified ? const Color(0xff16A34A) : accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${item.level}: ${item.title}',
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                ...item.details.map(
                  (detail) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check, size: 14, color: textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            detail,
                            style: TextStyle(
                              color: textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          item.verified
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffDCFCE7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Verified',
                    style: TextStyle(
                      color: Color(0xff166534),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                )
              : ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: const Text('Verify'),
                ),
        ],
      ),
    );
  }
}

class _GalleryGrid extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _GalleryGrid({required this.isDark, required this.primary});

  @override
  Widget build(BuildContext context) {
    Widget addCard() {
      return Container(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : const Color(0xffF3EAF5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xffECE9F3),
          ),
        ),
        child: Center(
          child: CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            child: Icon(Icons.add_photo_alternate_outlined, color: primary),
          ),
        ),
      );
    }

    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.0,
      children: [
        _MainPhotoCard(isDark: isDark, primary: primary),
        addCard(),
        addCard(),
        addCard(),
        addCard(),
        addCard(),
      ],
    );
  }
}

class _MainPhotoCard extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _MainPhotoCard({required this.isDark, required this.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primary, width: 1.5),
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : const Color(0xffF3EAF5),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: Icon(
              Icons.photo_camera_back_outlined,
              color: Colors.black26,
              size: 34,
            ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'Main',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const Positioned(
            right: 8,
            top: 8,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white,
              child: Icon(Icons.delete_outline, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBarRow extends StatelessWidget {
  final bool isDark;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  const _TabBarRow({
    required this.isDark,
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = ['Details', 'About', 'Location', 'Community'];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(tabs.length, (index) {
        final active = selectedTab == index;
        return ChoiceChip(
          label: Text(tabs[index]),
          selected: active,
          onSelected: (_) => onTabChanged(index),
          selectedColor: const Color(0xffFCE7F3),
          labelStyle: TextStyle(
            color: active
                ? kMyProfilePrimary
                : (isDark ? Colors.white70 : const Color(0xff6B7280)),
            fontWeight: FontWeight.w800,
          ),
          side: BorderSide(
            color: active
                ? kMyProfilePrimary
                : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : kMyProfileCardBorder),
          ),
          backgroundColor: isDark
              ? Colors.white.withValues(alpha: 0.03)
              : Colors.white,
        );
      }),
    );
  }
}

class _TabContent extends StatelessWidget {
  final bool isDark;
  final int selectedTab;
  final bool isEditing;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;

  const _TabContent({
    required this.isDark,
    required this.selectedTab,
    required this.isEditing,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    switch (selectedTab) {
      case 0:
        return Column(
          children: [
            _EditableField(
              label: 'Education',
              value: 'Bachelor',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            _EditableField(
              label: 'Profession',
              value: 'Consultant',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            _EditableField(
              label: 'Marital Status',
              value: 'Never Married',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            _EditableField(
              label: 'Height',
              value: '5\'8"',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ],
        );
      case 1:
        return Column(
          children: [
            _EditableField(
              label: 'About',
              value: 'A concise profile bio can be shown here.',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            _EditableField(
              label: 'Interests',
              value: 'Faith, family, travel, reading',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            _EditableField(
              label: 'Country',
              value: 'Pakistan',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            _EditableField(
              label: 'State',
              value: 'Punjab',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            _EditableField(
              label: 'City',
              value: 'Lahore',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ],
        );
      default:
        return Column(
          children: [
            _EditableField(
              label: 'Guardian',
              value: 'Available',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
            _EditableField(
              label: 'Visibility',
              value: 'Members only',
              isEditing: isEditing,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ],
        );
    }
  }
}

class _EditableField extends StatelessWidget {
  final String label;
  final String value;
  final bool isEditing;
  final Color textPrimary;
  final Color textSecondary;

  const _EditableField({
    required this.label,
    required this.value,
    required this.isEditing,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                color: textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isEditing ? const Color(0xffFFF7FB) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xffECE9F3)),
              ),
              child: Text(
                value,
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;

  const _ToggleRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xff111827);
    final textSecondary = isDark ? Colors.white70 : const Color(0xff6B7280);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: value ? const Color(0xffDCFCE7) : const Color(0xffF3F4F6),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              value ? 'Enabled' : 'Hidden',
              style: TextStyle(
                color: value ? const Color(0xff166534) : textSecondary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _HeroChip({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final bool isDark;
  const _BottomNavBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : kMyProfileCardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          Icon(Icons.home_outlined, color: kMyProfilePrimary),
          Icon(Icons.person_outline, color: Colors.grey),
          Icon(Icons.favorite_outline, color: Colors.grey),
          Icon(Icons.settings_outlined, color: Colors.grey),
        ],
      ),
    );
  }
}
