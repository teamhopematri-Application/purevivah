import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'auth_service.dart';
import 'interest_message_dialog.dart';
import 'matches.dart';
import 'member_profile_api_service.dart';
import 'member_profile_page.dart';
import 'messaging_page.dart';
import 'notifications_page.dart';

const Color kPrimary = Color(0xffE91E63);
const Color kBackground = Color(0xffFFF8FB);
const Color kCardBorder = Color(0xffF1DDEA);
const Color kTextDark = Color(0xff111827);
const Color kTextMuted = Color(0xff6B7280);
const String _searchImageBaseUrl = 'https://api.hopematri.com';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const int _pageSize = 20;
  static const List<_SearchMode> _modes = [
    _SearchMode('quick', 'Quick', Icons.trending_up_rounded),
    _SearchMode('basic', 'Basic', Icons.search_rounded),
    _SearchMode('advanced', 'Advanced', Icons.tune_rounded),
    _SearchMode('keyword', 'Keyword', Icons.auto_awesome_rounded),
    _SearchMode('no_dowry', 'No Dowry', Icons.shield_outlined),
    _SearchMode('personality', 'Personality', Icons.favorite_border_rounded),
    _SearchMode('location', 'Location', Icons.location_on_outlined),
    _SearchMode('occupation', 'Occupation', Icons.work_outline_rounded),
    _SearchMode('matri_id', 'Matri ID', Icons.badge_outlined),
    _SearchMode('education', 'Education', Icons.school_outlined),
  ];

  final AuthService _authService = AuthService();
  final MemberProfileApiService _memberProfileApi = MemberProfileApiService();
  final Map<String, dynamic> _filters = {
    'ageMin': '',
    'ageMax': '',
    'religion': '',
    'caste': '',
    'location': '',
    'occupation': '',
    'education': '',
    'maritalStatus': '',
    'keyword': '',
    'height': '',
    'annualIncome': '',
    'aboutMe': '',
    'country': '',
    'state': '',
    'city': '',
    'matri_id': '',
    'noDowryOnly': false,
  };

  int _selectedBottomIndex = 1;
  int _currentPage = 1;
  int _total = 0;
  int _totalPages = 1;
  int _requestId = 0;
  int _filterRevision = 0;
  String _searchMode = 'quick';
  String _gender = '';
  String _defaultReligion = '';
  bool _loading = true;
  bool _showFilters = false;
  String? _error;
  String? _sendingInterestId;
  List<SearchProfile> _profiles = [];
  List<_SearchOption> _religions = [];
  List<_SearchOption> _castes = [];
  List<_SearchOption> _countries = [];
  List<_SearchOption> _states = [];
  List<_SearchOption> _cities = [];
  List<_SearchOption> _occupations = [];
  List<_SearchOption> _educations = [];
  List<_SearchOption> _heights = [];

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadMetadata();
    await _loadCurrentUser();
    await _fetchProfiles();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final user = await _authService.getCurrentUser();
      if (!mounted) return;
      final religionValue =
          (user['religion_id'] ?? user['religionId'] ?? user['religion'] ?? '')
              .toString()
              .trim();
      final matchingReligions = _religions.where(
        (option) =>
            option.id == religionValue ||
            option.label.toLowerCase() == religionValue.toLowerCase(),
      );
      setState(() {
        _gender = (user['gender'] ?? '').toString().trim();
        _defaultReligion = matchingReligions.isEmpty
            ? ''
            : matchingReligions.first.id;
        if (_filters['religion'].toString().isEmpty) {
          _filters['religion'] = _defaultReligion;
        }
      });
    } catch (_) {
      // Cached profile data is optional for search.
    }
  }

  Future<List<_SearchOption>> _fetchOptions(
    String path, {
    required List<String> idKeys,
    required List<String> labelKeys,
  }) async {
    try {
      final response = await http
          .get(Uri.parse('${AppConfig.apiBaseUrl}$path'))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode < 200 || response.statusCode >= 300) return [];
      final decoded = jsonDecode(response.body);
      final payload = decoded is Map
          ? decoded['data'] ?? decoded['results'] ?? decoded['options']
          : decoded;
      if (payload is! List) return [];

      final options = <_SearchOption>[];
      final seen = <String>{};
      for (final item in payload.whereType<Map>()) {
        final row = Map<String, dynamic>.from(item);
        final id = _firstValue(row, idKeys);
        final label = _firstValue(row, labelKeys);
        if (id.isEmpty || label.isEmpty || !seen.add(id)) continue;
        options.add(_SearchOption(id, label));
      }
      return options;
    } catch (_) {
      return [];
    }
  }

  String _firstValue(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key]?.toString().trim() ?? '';
      if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
    }
    return '';
  }

  Future<void> _loadMetadata() async {
    final values = await Future.wait([
      _fetchOptions(
        '/api/religions',
        idKeys: ['id', 'religion_id'],
        labelKeys: ['name', 'religion_name'],
      ),
      _fetchOptions(
        '/api/locations/countries',
        idKeys: ['country_id', 'id'],
        labelKeys: ['country_name', 'name'],
      ),
      _fetchOptions(
        '/api/occupations',
        idKeys: ['id', 'ocp_id', 'occupation_id'],
        labelKeys: ['name', 'occupation_name', 'ocp_name'],
      ),
      _fetchOptions(
        '/api/educations',
        idKeys: ['id', 'edu_id', 'education_id'],
        labelKeys: ['name', 'education_name', 'edu_name'],
      ),
      _fetchOptions(
        '/api/heights',
        idKeys: ['id', 'height_id'],
        labelKeys: ['name', 'height_name'],
      ),
    ]);
    if (!mounted) return;
    setState(() {
      _religions = values[0];
      _countries = values[1];
      _occupations = values[2];
      _educations = values[3];
      _heights = values[4];
    });
  }

  Future<void> _setSelectFilter(String key, String value) async {
    setState(() {
      _filters[key] = value;
      if (key == 'religion') {
        _filters['caste'] = '';
        _castes = [];
      } else if (key == 'country') {
        _filters['state'] = '';
        _filters['city'] = '';
        _states = [];
        _cities = [];
      } else if (key == 'state') {
        _filters['city'] = '';
        _cities = [];
      }
    });

    String? path;
    List<String> idKeys = const [];
    List<String> labelKeys = const [];
    if (key == 'religion' && value.isNotEmpty) {
      path = '/api/castes/$value';
      idKeys = ['id', 'caste_id'];
      labelKeys = ['name', 'caste_name'];
    } else if (key == 'country' && value.isNotEmpty) {
      path = '/api/locations/states/$value';
      idKeys = ['state_id', 'id'];
      labelKeys = ['state_name', 'name'];
    } else if (key == 'state' && value.isNotEmpty) {
      path = '/api/locations/cities/$value';
      idKeys = ['city_id', 'id'];
      labelKeys = ['city_name', 'name'];
    }
    if (path == null) return;

    final options = await _fetchOptions(
      path,
      idKeys: idKeys,
      labelKeys: labelKeys,
    );
    if (!mounted || _filters[key] != value) return;
    setState(() {
      if (key == 'religion') _castes = options;
      if (key == 'country') _states = options;
      if (key == 'state') _cities = options;
    });
  }

  Future<void> _fetchProfiles({int page = 1}) async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Please log in to search profiles.');
      }
      final filters = Map<String, dynamic>.from(_filters);
      if (_searchMode == 'no_dowry') filters['noDowryOnly'] = true;
      final response = await http
          .post(
            Uri.parse('${AppConfig.apiBaseUrl}/api/search-profiles'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'searchMode': _searchMode,
              'filters': filters,
              'page': page,
            }),
          )
          .timeout(const Duration(seconds: 20));
      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = null;
      }
      final data = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          (data['message'] ?? data['error'] ?? 'Search request failed.')
              .toString(),
        );
      }

      final rows = data['profiles'];
      final profiles = rows is List
          ? rows
                .whereType<Map>()
                .map(
                  (row) =>
                      SearchProfile.fromJson(Map<String, dynamic>.from(row)),
                )
                .toList()
          : <SearchProfile>[];
      final total =
          int.tryParse(data['total']?.toString() ?? '') ?? profiles.length;
      final totalPages =
          int.tryParse(data['totalPages']?.toString() ?? '') ??
          (total == 0 ? 1 : (total / _pageSize).ceil());
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _profiles = profiles;
        _total = total;
        _totalPages = totalPages < 1 ? 1 : totalPages;
        _currentPage = page;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _selectMode(String mode) {
    if (mode == 'no_dowry' && _gender.toLowerCase() != 'female') return;
    setState(() {
      _searchMode = mode;
      _filters['noDowryOnly'] = mode == 'no_dowry';
      _showFilters = true;
      _currentPage = 1;
    });
  }

  void _clearFilters() {
    setState(() {
      for (final key in _filters.keys.toList()) {
        _filters[key] = key == 'noDowryOnly' ? false : '';
      }
      _filters['religion'] = _defaultReligion;
      _searchMode = 'quick';
      _currentPage = 1;
      _filterRevision++;
      _castes = [];
      _states = [];
      _cities = [];
    });
  }

  void _openProfile(SearchProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            MemberProfilePage(matriId: profile.id, initialProfile: profile.raw),
      ),
    );
  }

  void _showActionMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendInterest(SearchProfile profile) async {
    if (profile.id == 'ID unavailable' || profile.id.isEmpty) {
      _showActionMessage('This profile does not have a Matri ID.');
      return;
    }
    final message = await showInterestMessageDialog(context);
    if (message == null || !mounted) return;

    setState(() => _sendingInterestId = profile.id);
    try {
      final response = await _memberProfileApi.sendInterest(
        matriId: profile.id,
        message: message,
      );
      if (!mounted) return;
      _showActionMessage(response['message']?.toString() ?? 'Interest sent.');
    } catch (error) {
      if (mounted) _showActionMessage(error.toString());
    } finally {
      if (mounted) setState(() => _sendingInterestId = null);
    }
  }

  void _handleBottomTap(int index) {
    if (index == 0) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const MatchesScreen()));
    } else if (index == 2) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 1) {
      setState(() => _selectedBottomIndex = index);
    } else if (index == 3) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const MessagingPage()));
    } else if (index == 4) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const NotificationsPage()));
    } else {
      _showActionMessage('This section is not available yet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0F172A) : kBackground,
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => _fetchProfiles(page: _currentPage),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 124),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(isDark),
                    const SizedBox(height: 16),
                    if (_showFilters) ...[
                      _buildFilterPanel(isDark),
                      const SizedBox(height: 16),
                    ],
                    _buildResultsHeader(isDark),
                    const SizedBox(height: 14),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 44),
                        child: Center(
                          child: CircularProgressIndicator(color: kPrimary),
                        ),
                      )
                    else if (_error != null)
                      _buildMessage(
                        icon: Icons.cloud_off_outlined,
                        title: 'Search could not load',
                        message: _error!,
                        actionLabel: 'Retry',
                        onAction: () => _fetchProfiles(page: _currentPage),
                        isDark: isDark,
                      )
                    else if (_profiles.isEmpty)
                      _buildMessage(
                        icon: Icons.person_search_outlined,
                        title: 'No profiles found',
                        message: 'Try adjusting your filters and search again.',
                        isDark: isDark,
                      )
                    else ...[
                      ..._profiles.map(
                        (profile) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ProfileCard(
                            profile: profile,
                            isDark: isDark,
                            sendingInterest: _sendingInterestId == profile.id,
                            onSendInterest: () => _sendInterest(profile),
                            onViewProfile: () => _openProfile(profile),
                          ),
                        ),
                      ),
                      if (_totalPages > 1) _buildPagination(isDark),
                    ],
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomNavBar(
                isDark: isDark,
                currentIndex: _selectedBottomIndex,
                onTap: _handleBottomTap,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    final modes = _modes.where(
      (mode) => mode.id != 'no_dowry' || _gender.toLowerCase() == 'female',
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DISCOVER YOUR MATCH',
                      style: TextStyle(
                        color: kPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Search profiles',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : kTextDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Refine by preferences, location, or Matri ID.',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : kTextMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Refresh results',
                onPressed: _loading
                    ? null
                    : () => _fetchProfiles(page: _currentPage),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: modes.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final mode = modes.elementAt(index);
                final selected = _searchMode == mode.id;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => _selectMode(mode.id),
                  avatar: Icon(
                    mode.icon,
                    size: 16,
                    color: selected ? Colors.white : kPrimary,
                  ),
                  label: Text(mode.label),
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : (isDark ? Colors.white : kTextDark),
                    fontWeight: FontWeight.w700,
                  ),
                  selectedColor: kPrimary,
                  backgroundColor: isDark
                      ? const Color(0xff1F2937)
                      : const Color(0xffFFF3F8),
                  side: BorderSide(
                    color: selected
                        ? kPrimary
                        : (isDark ? Colors.white12 : kCardBorder),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _showFilters = !_showFilters),
              icon: Icon(_showFilters ? Icons.expand_less : Icons.tune_rounded),
              label: Text(_showFilters ? 'Hide filters' : 'Edit filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kPrimary,
                alignment: Alignment.center,
                side: BorderSide(color: isDark ? Colors.white24 : kCardBorder),
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double get _filterWidth =>
      ((MediaQuery.sizeOf(context).width - 72) / 2).clamp(110.0, 360.0);

  InputDecoration _fieldDecoration(String label, bool isDark) =>
      InputDecoration(
        labelText: label,
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : const Color(0xffFAFAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? Colors.white12 : kCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? Colors.white12 : kCardBorder),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      );

  Widget _textField(
    String key,
    String label,
    bool isDark, {
    TextInputType? keyboardType,
  }) {
    return SizedBox(
      width: _filterWidth,
      child: TextFormField(
        key: ValueKey('search-$key-$_filterRevision'),
        initialValue: _filters[key]?.toString() ?? '',
        keyboardType: keyboardType,
        onChanged: (value) => _filters[key] = value,
        style: TextStyle(color: isDark ? Colors.white : kTextDark),
        decoration: _fieldDecoration(label, isDark),
      ),
    );
  }

  Widget _ageFields(bool isDark) {
    return SizedBox(
      width: _filterWidth * 2 + 12,
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              key: ValueKey('search-ageMin-$_filterRevision'),
              initialValue: _filters['ageMin']?.toString() ?? '',
              keyboardType: TextInputType.number,
              onChanged: (value) => _filters['ageMin'] = value,
              style: TextStyle(color: isDark ? Colors.white : kTextDark),
              decoration: _fieldDecoration('Minimum age', isDark),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              key: ValueKey('search-ageMax-$_filterRevision'),
              initialValue: _filters['ageMax']?.toString() ?? '',
              keyboardType: TextInputType.number,
              onChanged: (value) => _filters['ageMax'] = value,
              style: TextStyle(color: isDark ? Colors.white : kTextDark),
              decoration: _fieldDecoration('Maximum age', isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectField(
    String key,
    String label,
    List<_SearchOption> options,
    bool isDark,
  ) {
    final current = _filters[key]?.toString() ?? '';
    final selected = options.any((option) => option.id == current)
        ? current
        : '';
    return SizedBox(
      width: _filterWidth,
      child: DropdownButtonFormField<String>(
        initialValue: selected,
        isExpanded: true,
        dropdownColor: isDark ? const Color(0xff1F2937) : Colors.white,
        style: TextStyle(color: isDark ? Colors.white : kTextDark),
        decoration: _fieldDecoration(label, isDark),
        items: [
          const DropdownMenuItem(value: '', child: Text('Any')),
          ...options.map(
            (option) => DropdownMenuItem(
              value: option.id,
              child: Text(option.label, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
        onChanged: (value) {
          if (value != null) _setSelectFilter(key, value);
        },
      ),
    );
  }

  List<Widget> _filterFields(bool isDark) {
    final fields = <Widget>[];
    void addText(String key, String label, {TextInputType? keyboardType}) {
      fields.add(_textField(key, label, isDark, keyboardType: keyboardType));
    }

    void addSelect(String key, String label, List<_SearchOption> options) {
      fields.add(_selectField(key, label, options, isDark));
    }

    void addLocation() {
      addSelect('country', 'Country', _countries);
      if (_filters['country'].toString().isNotEmpty) {
        addSelect('state', 'State', _states);
      }
      if (_filters['state'].toString().isNotEmpty) {
        addSelect('city', 'City', _cities);
      }
    }

    switch (_searchMode) {
      case 'quick':
        fields.add(_ageFields(isDark));
        addSelect('religion', 'Religion', _religions);
        addSelect('caste', 'Caste', _castes);
        break;
      case 'basic':
        addSelect('maritalStatus', 'Marital status', const [
          _SearchOption('Never Married', 'Never Married'),
          _SearchOption('Divorced', 'Divorced'),
          _SearchOption('Widowed', 'Widowed'),
        ]);
        addSelect('education', 'Education', _educations);
        addSelect('occupation', 'Occupation', _occupations);
        break;
      case 'advanced':
        fields.add(_ageFields(isDark));
        addSelect('religion', 'Religion', _religions);
        addSelect('caste', 'Caste', _castes);
        addSelect('maritalStatus', 'Marital status', const [
          _SearchOption('Never Married', 'Never Married'),
          _SearchOption('Divorced', 'Divorced'),
          _SearchOption('Widowed', 'Widowed'),
        ]);
        addSelect('education', 'Education', _educations);
        addSelect('occupation', 'Occupation', _occupations);
        addSelect('height', 'Height', _heights);
        addText('annualIncome', 'Annual income');
        addText('keyword', 'Keyword');
        addText('aboutMe', 'About me');
        addLocation();
        addText('matri_id', 'Matri ID');
        break;
      case 'keyword':
        addText('keyword', 'Keyword');
        break;
      case 'no_dowry':
        fields.add(_ageFields(isDark));
        addSelect('education', 'Education', _educations);
        addSelect('occupation', 'Occupation', _occupations);
        addLocation();
        break;
      case 'personality':
        addText('aboutMe', 'About me keywords');
        break;
      case 'location':
        addLocation();
        break;
      case 'occupation':
        addSelect('occupation', 'Occupation', _occupations);
        break;
      case 'matri_id':
        addText('matri_id', 'Matri ID');
        break;
      case 'education':
        addSelect('education', 'Education', _educations);
        fields.add(_ageFields(isDark));
        addSelect('maritalStatus', 'Marital status', const [
          _SearchOption('Never Married', 'Never Married'),
          _SearchOption('Divorced', 'Divorced'),
          _SearchOption('Widowed', 'Widowed'),
        ]);
        addSelect('occupation', 'Occupation', _occupations);
        addLocation();
        break;
    }
    return fields;
  }

  Widget _buildFilterPanel(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white12 : kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filters',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : kTextDark,
            ),
          ),
          const SizedBox(height: 12),
          if (_searchMode == 'no_dowry' && _gender.toLowerCase() == 'female')
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _filters['noDowryOnly'] == true,
              onChanged: (value) =>
                  setState(() => _filters['noDowryOnly'] = value ?? false),
              activeColor: kPrimary,
              title: Text(
                'Only show members who pledged no dowry',
                style: TextStyle(color: isDark ? Colors.white : kTextDark),
              ),
            ),
          Wrap(spacing: 12, runSpacing: 12, children: _filterFields(isDark)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearFilters,
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Clear'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimary,
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _loading
                      ? null
                      : () {
                          setState(() => _currentPage = 1);
                          _fetchProfiles();
                        },
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Search'),
                  style: FilledButton.styleFrom(
                    backgroundColor: kPrimary,
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_total profiles',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : kTextDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Page $_currentPage of $_totalPages',
                style: TextStyle(color: isDark ? Colors.white70 : kTextMuted),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Edit filters',
          onPressed: () => setState(() => _showFilters = !_showFilters),
          icon: const Icon(Icons.tune_rounded),
          color: kPrimary,
        ),
      ],
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
    required bool isDark,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, size: 42, color: kTextMuted),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : kTextDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: isDark ? Colors.white70 : kTextMuted),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 14),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ],
      ),
    );
  }

  Widget _buildPagination(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.filledTonal(
            tooltip: 'Previous page',
            onPressed: _currentPage > 1 && !_loading
                ? () => _fetchProfiles(page: _currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          const SizedBox(width: 10),
          Text(
            'Page $_currentPage of $_totalPages',
            style: TextStyle(
              color: isDark ? Colors.white70 : kTextMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filledTonal(
            tooltip: 'Next page',
            onPressed: _currentPage < _totalPages && !_loading
                ? () => _fetchProfiles(page: _currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final SearchProfile profile;
  final bool isDark;
  final VoidCallback onSendInterest;
  final bool sendingInterest;
  final VoidCallback onViewProfile;

  const _ProfileCard({
    required this.profile,
    required this.isDark,
    required this.onSendInterest,
    required this.sendingInterest,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xff111827) : Colors.white;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 104,
                      height: 120,
                      child: profile.imageUrl == null
                          ? const ColoredBox(
                              color: Color(0xffFCE7F3),
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: Color(0xffBE185D),
                                size: 42,
                              ),
                            )
                          : Image.network(
                              profile.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const ColoredBox(
                                    color: Color(0xffFCE7F3),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      color: Color(0xffBE185D),
                                      size: 42,
                                    ),
                                  ),
                            ),
                    ),
                  ),
                  if (profile.match > 0)
                    Positioned(
                      top: 7,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xffECFDF5),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${profile.match}% match',
                          style: const TextStyle(
                            color: Color(0xff047857),
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.age == null
                          ? profile.name
                          : '${profile.name}, ${profile.age}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : kTextDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.id,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.white70 : kTextMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _infoRow(Icons.location_on_outlined, profile.location),
                    const SizedBox(height: 4),
                    _infoRow(Icons.work_outline, profile.profession),
                    const SizedBox(height: 4),
                    _infoRow(Icons.straighten, profile.height),
                    const SizedBox(height: 4),
                    _infoRow(Icons.person_outline_rounded, profile.gender),
                    if (profile.verified) ...[
                      const SizedBox(height: 5),
                      const Row(
                        children: [
                          Icon(
                            Icons.verified,
                            color: Color(0xff059669),
                            size: 16,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: TextStyle(
                              color: Color(0xff059669),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: sendingInterest ? null : onSendInterest,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimary,
                    side: BorderSide(
                      color: isDark ? Colors.white24 : const Color(0xffF7C8DB),
                    ),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: sendingInterest
                      ? const SizedBox.square(
                          dimension: 17,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined, size: 17),
                  label: Text(sendingInterest ? 'Sending...' : 'Send interest'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onViewProfile,
                  style: FilledButton.styleFrom(
                    backgroundColor: kPrimary,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.person_outline_rounded, size: 17),
                  label: const Text('View profile'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: isDark ? Colors.white54 : kTextMuted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : const Color(0xff344054),
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final bool isDark;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.isDark,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      _BottomItem(icon: Icons.favorite_border_rounded, label: 'Matches'),
      _BottomItem(icon: Icons.search_rounded, label: 'Search'),
      _BottomItem(icon: Icons.home_rounded, label: 'Home'),
      _BottomItem(icon: Icons.chat_bubble_outline_rounded, label: 'Chat'),
      _BottomItem(icon: Icons.notifications_none_rounded, label: 'Alerts'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : kCardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = currentIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.icon,
                      size: 23,
                      color: selected
                          ? kPrimary
                          : (isDark ? Colors.white60 : kTextMuted),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: selected
                            ? kPrimary
                            : (isDark ? Colors.white70 : kTextMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _BottomItem {
  final IconData icon;
  final String label;
  const _BottomItem({required this.icon, required this.label});
}

class _SearchMode {
  final String id;
  final String label;
  final IconData icon;
  const _SearchMode(this.id, this.label, this.icon);
}

class _SearchOption {
  final String id;
  final String label;
  const _SearchOption(this.id, this.label);
}

class SearchProfile {
  final String name;
  final int? age;
  final String id;
  final String location;
  final String profession;
  final String height;
  final String gender;
  final int match;
  final String? imageUrl;
  final bool verified;
  final Map<String, dynamic> raw;

  const SearchProfile({
    required this.name,
    required this.age,
    required this.id,
    required this.location,
    required this.profession,
    required this.height,
    required this.gender,
    required this.match,
    required this.imageUrl,
    required this.verified,
    required this.raw,
  });

  factory SearchProfile.fromJson(Map<String, dynamic> json) {
    String value(List<String> keys, {String fallback = ''}) {
      for (final key in keys) {
        final text = json[key]?.toString().trim() ?? '';
        if (text.isNotEmpty && text.toLowerCase() != 'null') return text;
      }
      return fallback;
    }

    final first = value(['f_name', 'firstName', 'first_name']);
    final last = value(['l_name', 'lastName', 'last_name']);
    final name = [first, last].where((part) => part.isNotEmpty).join(' ');
    final rawPhoto = value(['photo_url', 'gallery_photo1', 'photo1']);
    final parsedUri = Uri.tryParse(rawPhoto);
    final imageUrl = rawPhoto.isEmpty
        ? null
        : parsedUri != null && parsedUri.hasScheme
        ? rawPhoto
        : '$_searchImageBaseUrl/${rawPhoto.replaceAll('\\', '/').replaceFirst(RegExp(r'^/+'), '')}';
    final location = [
      value(['city_name', 'city']),
      value(['state_name', 'state']),
      value(['country_name', 'country']),
    ].where((part) => part.isNotEmpty).toSet().join(', ');
    final rawAge = value(['age']);
    final score = value(['matchScore', 'match_score', 'match_percent']);
    final verifiedValue = value([
      'is_mobile_verified',
      'verified',
    ]).toLowerCase();
    final raw = Map<String, dynamic>.from(json);
    raw['matriId'] = value(['matri_id', 'matriId', 'id']);
    raw['firstName'] = first;
    raw['lastName'] = last;

    return SearchProfile(
      name: name.isEmpty ? 'Member' : name,
      age: rawAge.isEmpty ? null : int.tryParse(rawAge),
      id: value(['matri_id', 'matriId', 'id'], fallback: 'ID unavailable'),
      location: location.isEmpty ? 'Location unavailable' : location,
      profession: value([
        'occupation_name',
        'ocp_name',
        'occupation',
      ], fallback: 'Occupation unavailable'),
      height: value([
        'height_name',
        'height_display',
        'height',
      ], fallback: 'Height unavailable'),
      gender: value(['gender'], fallback: 'Not specified'),
      match: int.tryParse(score) ?? 0,
      imageUrl: imageUrl,
      verified:
          verifiedValue == '1' ||
          verifiedValue == 'true' ||
          verifiedValue == 'yes',
      raw: raw,
    );
  }
}
