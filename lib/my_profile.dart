import 'package:flutter/material.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  static const Color primary = Color(0xffE91E63);
  static const Color background = Color(0xffFFF8FB);
  static const Color cardBorder = Color(0xffECE9F3);
  static const Color textDark = Color(0xff111827);
  static const Color textMuted = Color(0xff6B7280);

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  bool isEditing = false;
  int selectedTab = 0; // 0: Details,1:About,2:Location,3:Community
  

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0F172A) : MyProfileScreen.background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 118),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TopHeader(isDark: isDark),
                  const SizedBox(height: 14),
                  _HeroProfileCard(isDark: isDark),
                  const SizedBox(height: 14),
                  _ProfileOverviewCard(isDark: isDark, onEdit: () {
                    setState(() => isEditing = !isEditing);
                  }),
                  const SizedBox(height: 14),
                  _SectionWithContent(
                    isDark: isDark,
                    isEditing: isEditing,
                    selectedTab: selectedTab,
                    onTabChanged: (i) => setState(() => selectedTab = i),
                    onDoneEditing: () => setState(() => isEditing = false),
                  ),
                  const SizedBox(height: 14),
                  _VisibilityCard(isDark: isDark),
                ],
              ),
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

class _TopHeader extends StatelessWidget {
  final bool isDark;
  const _TopHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'My Profile',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : MyProfileScreen.textDark,
          ),
        ),
        const Spacer(),
        _HeaderIconButton(icon: Icons.settings_outlined, isDark: isDark),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  const _HeaderIconButton({required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : MyProfileScreen.cardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        onPressed: () {},
        icon: Icon(icon, color: isDark ? Colors.white : MyProfileScreen.textDark),
      ),
    );
  }
}

class _HeroProfileCard extends StatelessWidget {
  final bool isDark;
  const _HeroProfileCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : MyProfileScreen.cardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 182,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xffFF2B74), Color(0xffC80454)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: 14,
                  top: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '92% Complete',
                      style: TextStyle(
                        color: Color(0xffC80454),
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Transform.translate(
                    offset: const Offset(0, 42),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 158,
                          height: 158,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            image: const DecorationImage(
                              fit: BoxFit.cover,
                              image: NetworkImage(
                                'data:image/jpeg;base64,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',
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: -4,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Color(0xff10B981),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, color: Colors.white),
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: 8,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: MyProfileScreen.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const Icon(Icons.camera_alt_outlined, color: Colors.white),
                          ),
                        ),
                        Positioned(
                          left: -6,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.circle, size: 10, color: Color(0xff4ADE80)),
                                SizedBox(width: 6),
                                Text('Online'),
                              ],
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
          const SizedBox(height: 56),
          Text(
            'Ayesha Siddiqaa',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : MyProfileScreen.textDark,
            ),
          ),
          Text(
            'HM14',
            style: TextStyle(
              fontSize: 28,
              color: isDark ? Colors.white70 : const Color(0xff6B7280),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: const [
              _ProfileChip(text: 'Consultant', bg: Color(0xffFFE4EF), fg: Color(0xffBE185D)),
              _ProfileChip(text: 'Education NA', bg: Color(0xffF1E8FF), fg: Color(0xff7E22CE)),
              _ProfileChip(text: 'Muslim (Sunni)', bg: Color(0xffDFEBFF), fg: Color(0xff1D4ED8)),
              _ProfileChip(text: 'Never Married', bg: Color(0xffFFF1DA), fg: Color(0xffB45309)),
            ],
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _GalleryGrid(isDark: isDark),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _GalleryGrid extends StatelessWidget {
  final bool isDark;
  const _GalleryGrid({required this.isDark});

  @override
  Widget build(BuildContext context) {
    Widget addCard() {
      return Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xffF3EAF5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffECE9F3),
          ),
        ),
        child: const Center(
          child: CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            child: Icon(Icons.add_photo_alternate_outlined, color: MyProfileScreen.primary),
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
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MyProfileScreen.primary, width: 1.5),
            image: const DecorationImage(
              fit: BoxFit.cover,
              image: NetworkImage(
                'data:image/jpeg;base64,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',
              ),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: MyProfileScreen.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Main',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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
        ),
        addCard(),
        addCard(),
        addCard(),
        addCard(),
        addCard(),
      ],
    );
  }
}

class _ProfileOverviewCard extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onEdit;
  const _ProfileOverviewCard({required this.isDark, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : MyProfileScreen.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROFILE OVERVIEW',
            style: TextStyle(
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white60 : const Color(0xff64748B),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: MyProfileScreen.primary),
              const SizedBox(width: 8),
              Text(
                'Never Married',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : MyProfileScreen.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Created by Self',
            style: TextStyle(
              fontSize: 24,
              color: isDark ? Colors.white70 : const Color(0xff334155),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: Text(onEdit == null ? 'Edit Profile' : (onEdit != null ? 'Edit Profile' : 'Edit Profile')),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xffFCE7F3),
                foregroundColor: MyProfileScreen.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionWithContent extends StatefulWidget {
  final bool isDark;
  final bool isEditing;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onDoneEditing;

  const _SectionWithContent({
    required this.isDark,
    required this.isEditing,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onDoneEditing,
  });

  @override
  State<_SectionWithContent> createState() => _SectionWithContentState();
}

class _SectionWithContentState extends State<_SectionWithContent> {
  // sample data
  final List<String> countries = ['Pakistan', 'United States', 'India'];
  final Map<String, List<String>> states = {
    'Pakistan': ['Punjab', 'Sindh', 'KPK'],
    'United States': ['California', 'Texas', 'New York'],
    'India': ['Punjab', 'Maharashtra', 'Delhi'],
  };
  final Map<String, List<String>> cities = {
    'Punjab': ['Lahore', 'Faisalabad'],
    'Sindh': ['Karachi', 'Hyderabad'],
    'KPK': ['Peshawar'],
    'California': ['Los Angeles', 'San Francisco'],
    'Texas': ['Houston'],
    'New York': ['NYC'],
    'Maharashtra': ['Mumbai'],
    'Delhi': ['New Delhi'],
  };

  String? country;
  String? state;
  String? city;

  // other editable fields
  String? education;
  String? profession;
  String? maritalStatus;
  String? height;

  @override
  void didUpdateWidget(covariant _SectionWithContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isEditing && widget.isEditing) {
      // entering edit mode - initialize defaults
      country ??= countries.first;
      state ??= states[country]!.first;
      city ??= cities[state]?.first;
      education ??= 'NA';
      profession ??= 'Consultant';
      maritalStatus ??= 'Never Married';
      height ??= '5\'8"';
    }
  }

  Widget _buildTabs() {
    final titles = ['Details', 'About', 'Location', 'Community'];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: widget.isDark ? Colors.white.withValues(alpha: 0.08) : MyProfileScreen.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(titles.length, (i) {
              final selected = widget.selectedTab == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => widget.onTabChanged(i),
                  child: Container(
                    height: 46,
                    margin: EdgeInsets.only(left: i == 0 ? 0 : 8),
                    decoration: BoxDecoration(
                      color: selected ? MyProfileScreen.primary : const Color(0xffF3F4F6),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Center(
                      child: Text(
                        titles[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : const Color(0xff334155),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _detailsContent() {
    if (!widget.isEditing) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xff111827) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: widget.isDark ? Colors.white.withValues(alpha: 0.08) : MyProfileScreen.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Details', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            SizedBox(height: 12),
            _DetailTile(icon: Icons.school_outlined, title: 'EDUCATION', value: 'NA', iconBg: Color(0xffFCE7F3)),
            SizedBox(height: 10),
            _DetailTile(icon: Icons.work_outline_rounded, title: 'PROFESSION', value: 'Consultant', iconBg: Color(0xffFCE7F3)),
            SizedBox(height: 10),
            _DetailTile(icon: Icons.anchor_outlined, title: 'MARITAL STATUS', value: 'Never Married', iconBg: Color(0xffFCE7F3)),
            SizedBox(height: 10),
            _DetailTile(icon: Icons.height, title: 'HEIGHT', value: '5\'8"', iconBg: Color(0xffFCE7F3)),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: widget.isDark ? Colors.white.withValues(alpha: 0.08) : MyProfileScreen.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Edit Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: education,
            decoration: const InputDecoration(labelText: 'Education'),
            items: ['NA', 'Bachelors', 'Masters', 'PhD'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => education = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: profession,
            decoration: const InputDecoration(labelText: 'Profession'),
            items: ['Consultant', 'Engineer', 'Doctor', 'Teacher'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => profession = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: maritalStatus,
            decoration: const InputDecoration(labelText: 'Marital Status'),
            items: ['Never Married', 'Married', 'Divorced'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => maritalStatus = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: height,
            decoration: const InputDecoration(labelText: 'Height'),
            items: ['5\'0"','5\'4"','5\'8"','6\'0"'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => height = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // pretend save
                    widget.onDoneEditing();
                  },
                  child: const Text('Save Changes'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      education = null;
                      profession = null;
                      maritalStatus = null;
                      height = null;
                    });
                    widget.onDoneEditing();
                  },
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _locationContent() {
    if (!widget.isEditing) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xff111827) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: widget.isDark ? Colors.white.withValues(alpha: 0.08) : MyProfileScreen.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Location', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Text('Country: ${country ?? 'Pakistan'}'),
            const SizedBox(height: 6),
            Text('State: ${state ?? 'Punjab'}'),
            const SizedBox(height: 6),
            Text('City: ${city ?? 'Lahore'}'),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: widget.isDark ? Colors.white.withValues(alpha: 0.08) : MyProfileScreen.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Edit Location', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: country ?? countries.first,
            decoration: const InputDecoration(labelText: 'Country'),
            items: countries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) {
              setState(() {
                country = v;
                state = states[country!]!.first;
                city = cities[state!]?.first;
              });
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: state ?? (states[country] ?? states[countries.first])!.first,
            decoration: const InputDecoration(labelText: 'State'),
            items: (states[country] ?? states[countries.first]!).map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) {
              setState(() {
                state = v;
                city = cities[state!]?.first;
              });
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: city ?? (cities[state]?.first),
            decoration: const InputDecoration(labelText: 'City'),
            items: (cities[state] ?? <String>[]).map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => city = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // pretend save
                    widget.onDoneEditing();
                  },
                  child: const Text('Save Location'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      country = null;
                      state = null;
                      city = null;
                    });
                    widget.onDoneEditing();
                  },
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    switch (widget.selectedTab) {
      case 2:
        content = _locationContent();
        break;
      default:
        content = _detailsContent();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTabs(),
        const SizedBox(height: 12),
        content,
      ],
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color iconBg;

  const _DetailTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.iconBg,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffECE9F3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: MyProfileScreen.primary),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white60 : const Color(0xff94A3B8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : MyProfileScreen.textDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VisibilityCard extends StatelessWidget {
  final bool isDark;
  const _VisibilityCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : MyProfileScreen.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xffFCE7F3),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.visibility_outlined, color: MyProfileScreen.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Profile Photo Visibility',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: isDark ? Colors.white : MyProfileScreen.textDark,
              ),
            ),
          ),
          Switch(
            value: true,
            onChanged: (_) {},
            activeThumbColor: Colors.white,
            activeTrackColor: MyProfileScreen.primary,
          ),
        ],
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _ProfileChip({
    required this.text,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Keeping bottom nav style same as dashboard screen
class _BottomNavBar extends StatelessWidget {
  final bool isDark;

  const _BottomNavBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffECE9F3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.favorite_border, label: 'Matches', isSelected: false, isDark: isDark),
          _NavItem(icon: Icons.search, label: 'Search', isSelected: false, isDark: isDark),
          _NavItem(icon: Icons.home_rounded, label: 'Home', isSelected: true, isDark: isDark),
          _NavItem(
            icon: Icons.chat_bubble_outline,
            label: 'Chat',
            badge: '0',
            isSelected: false,
            isDark: isDark,
          ),
          _NavItem(icon: Icons.notifications_none, label: 'Activities', isSelected: false, isDark: isDark),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isDark;
  final String? badge;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isDark,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = const Color(0xffE91E63);
    final unselectedColor = isDark ? Colors.white60 : const Color(0xff6B7280);

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: isSelected ? 50 : 42,
                height: isSelected ? 50 : 42,
                decoration: BoxDecoration(
                  color: isSelected
                      ? selectedColor.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  border: isSelected
                      ? Border.all(color: selectedColor.withValues(alpha: 0.18))
                      : null,
                ),
                child: Icon(
                  icon,
                  color: isSelected ? selectedColor : unselectedColor,
                  size: isSelected ? 26 : 24,
                ),
              ),
              if (badge != null)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xff065F46),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? selectedColor : unselectedColor,
            ),
          ),
        ],
      ),
    );
  }
}