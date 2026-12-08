import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'app_config.dart';
import 'auth_service.dart';
import 'forum_page.dart';
import 'messaging_page.dart';
import 'notifications_page.dart';
import 'widgets/bottom_nav_bar.dart';

const Color kCommunityPrimary = Color(0xffE91E63);
const Color kCommunityBackground = Color(0xffFFF8FB);
const Color kCommunityBorder = Color(0xffECE9F3);
const Color kCommunityTextDark = Color(0xff111827);
const Color kCommunityTextMuted = Color(0xff6B7280);

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _editNameController = TextEditingController();
  final TextEditingController _editDescriptionController =
      TextEditingController();
  final TextEditingController _religionController = TextEditingController();
  final TextEditingController _casteController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _maritalStatusController =
      TextEditingController();

  bool _loading = true;
  bool _createBusy = false;
  bool _editBusy = false;
  bool _joinBusy = false;
  bool _requestsBusy = false;
  bool _showCreate = false;
  bool _showEdit = false;

  String _error = '';
  String _createError = '';
  String _editError = '';

  List<Map<String, dynamic>> _allCommunities = [];
  List<Map<String, dynamic>> _myCommunities = [];
  List<Map<String, dynamic>> _myPosts = [];
  final Map<int, bool> _joinPending = {};

  String _visibility = 'public';

  List<Map<String, dynamic>> _religionOptions = [];
  List<Map<String, dynamic>> _casteOptions = [];
  List<Map<String, dynamic>> _countryOptions = [];
  List<Map<String, dynamic>> _stateOptions = [];
  List<Map<String, dynamic>> _cityOptions = [];
  List<Map<String, dynamic>> _genderOptions = [];
  List<Map<String, dynamic>> _maritalOptions = [];
  bool _lookupsLoading = false;
  bool _stateLoading = false;
  bool _cityLoading = false;
  bool _profileDefaultsLoading = false;
  Map<String, dynamic> _profileDefaults = {};
  XFile? _editImage;
  bool _editRemoveImage = false;
  Map<String, dynamic>? _editPost;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _loadLookups();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _editNameController.dispose();
    _editDescriptionController.dispose();
    _religionController.dispose();
    _casteController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _genderController.dispose();
    _maritalStatusController.dispose();
    super.dispose();
  }

  Future<String?> _token() => _authService.getToken();

  String _apiUrl(String path) => '${AppConfig.apiBaseUrl}$path';

  String _lookupLabel(Map<String, dynamic> item) {
    return (item['name'] ??
            item['religion_name'] ??
            item['country_name'] ??
            item['state_name'] ??
            item['city_name'] ??
            item['caste_name'] ??
            item['label'] ??
            item['title'] ??
            item['value'] ??
            '')
        .toString()
        .trim();
  }

  String _lookupId(Map<String, dynamic> item) {
    return (item['id'] ??
            item['religion_id'] ??
            item['country_id'] ??
            item['state_id'] ??
            item['city_id'] ??
            item['caste_id'] ??
            '')
        .toString()
        .trim();
  }

  String? _lookupIdForLabel(List<Map<String, dynamic>> options, String? label) {
    if (label == null || label.trim().isEmpty) return null;
    for (final option in options) {
      if (_lookupLabel(option).toLowerCase() == label.trim().toLowerCase()) {
        final id = _lookupId(option);
        return id.isEmpty || id.toLowerCase() == 'nan' ? null : id;
      }
    }
    return null;
  }

  String _lookupSelection(List<Map<String, dynamic>> options, String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return '';
    for (final option in options) {
      if (_lookupLabel(option).toLowerCase() == raw.toLowerCase() ||
          _lookupId(option) == raw) {
        return _lookupLabel(option);
      }
    }
    return num.tryParse(raw) == null ? raw : '';
  }

  Future<void> _loadProfileDefaults() async {
    setState(() => _profileDefaultsLoading = true);
    try {
      final token = await _token();
      if (token == null || token.isEmpty) return;

      final cachedUser = await _authService.getCachedUser();
      final candidates = <String>[
        cachedUser?['matriId']?.toString() ?? '',
        cachedUser?['matri_id']?.toString() ?? '',
        cachedUser?['userId']?.toString() ?? '',
        cachedUser?['user_id']?.toString() ?? '',
      ];
      final tokenParts = token.split('.');
      if (tokenParts.length > 1) {
        try {
          final payload = jsonDecode(
            utf8.decode(base64Url.decode(base64Url.normalize(tokenParts[1]))),
          );
          if (payload is Map<String, dynamic>) {
            candidates.addAll([
              payload['matriId']?.toString() ?? '',
              payload['matri_id']?.toString() ?? '',
              payload['matriID']?.toString() ?? '',
              payload['userId']?.toString() ?? '',
              payload['user_id']?.toString() ?? '',
              payload['id']?.toString() ?? '',
              payload['sub']?.toString() ?? '',
            ]);
          }
        } catch (_) {}
      }

      for (final candidate in candidates.toSet()) {
        if (candidate.trim().isEmpty) continue;
        final response = await http.get(
          Uri.parse(
            _apiUrl('/api/forum/users/${Uri.encodeComponent(candidate)}'),
          ),
          headers: {'Authorization': 'Bearer $token'},
        );
        if (response.statusCode != 200) continue;
        final profile = jsonDecode(response.body);
        if (profile is Map<String, dynamic>) {
          setState(() => _profileDefaults = profile);
          return;
        }
      }
    } catch (_) {
      if (mounted) setState(() => _profileDefaults = {});
    } finally {
      if (mounted) setState(() => _profileDefaultsLoading = false);
    }
  }

  Future<void> _openCreateModal() async {
    _nameController.clear();
    _descriptionController.clear();
    setState(() {
      _createError = '';
      _visibility = 'public';
      _showCreate = true;
    });

    await _loadLookups();
    await _loadProfileDefaults();
    if (!mounted) return;

    final profile = _profileDefaults;
    final religionRaw =
        profile['religion_id']?.toString() ?? profile['religion']?.toString();
    if (religionRaw != null && religionRaw.isNotEmpty) {
      await _loadLookups(religionId: religionRaw);
    }
    if (!mounted) return;

    final countryRaw =
        profile['country_id']?.toString() ?? profile['country']?.toString();
    final stateRaw =
        profile['state_id']?.toString() ?? profile['state']?.toString();
    setState(() {
      _religionController.text = _lookupSelection(
        _religionOptions,
        profile['religion_display']?.toString() ?? religionRaw,
      );
      _casteController.text = _lookupSelection(
        _casteOptions,
        profile['caste_display']?.toString() ?? profile['caste']?.toString(),
      );
      _genderController.text = _lookupSelection(
        _genderOptions,
        profile['gender_display']?.toString() ?? profile['gender']?.toString(),
      );
      _maritalStatusController.text = _lookupSelection(
        _maritalOptions,
        profile['marital_status_display']?.toString() ??
            profile['marital_status']?.toString(),
      );
      _countryController.text = _lookupSelection(
        _countryOptions,
        profile['country_display']?.toString() ?? countryRaw,
      );
      _stateController.clear();
      _cityController.clear();
    });

    final countryId =
        profile['country_id']?.toString() ??
        _lookupIdForLabel(_countryOptions, _countryController.text) ??
        '';
    await _loadStates(countryId);
    if (!mounted) return;
    setState(() {
      _stateController.text = _lookupSelection(
        _stateOptions,
        profile['state_display']?.toString() ?? stateRaw,
      );
    });

    final stateId =
        profile['state_id']?.toString() ??
        _lookupIdForLabel(_stateOptions, _stateController.text) ??
        '';
    await _loadCities(stateId);
    if (!mounted) return;
    setState(() {
      _cityController.text = _lookupSelection(
        _cityOptions,
        profile['city_display']?.toString() ?? profile['city']?.toString(),
      );
    });
  }

  String _profileDefaultLabel(String displayKey, String valueKey) {
    final display = _profileDefaults[displayKey]?.toString().trim() ?? '';
    return display.isNotEmpty
        ? display
        : _profileDefaults[valueKey]?.toString().trim() ?? '';
  }

  Future<void> _loadLookups({String? religionId}) async {
    setState(() => _lookupsLoading = true);
    try {
      final forumUri = Uri.parse(
        _apiUrl(
          '/api/forum/community-lookups${religionId != null && religionId.isNotEmpty ? '?religion_id=${Uri.encodeComponent(religionId)}' : ''}',
        ),
      );
      final countriesUri = Uri.parse(_apiUrl('/api/countries'));
      final responses = await Future.wait([
        http.get(forumUri),
        http.get(countriesUri),
      ]);

      final forumData = jsonDecode(responses[0].body) as Map<String, dynamic>?;
      final countriesData = jsonDecode(responses[1].body);

      if (responses[0].statusCode == 200 &&
          forumData?['success'] == true &&
          forumData?['lookups'] is Map) {
        final lookups = forumData!['lookups'] as Map<String, dynamic>;
        setState(() {
          _religionOptions = List<Map<String, dynamic>>.from(
            lookups['religions'] as List? ?? const [],
          );
          _casteOptions = List<Map<String, dynamic>>.from(
            lookups['castes'] as List? ?? const [],
          );
          _genderOptions = List<Map<String, dynamic>>.from(
            lookups['genders'] as List? ?? const [],
          );
          _maritalOptions = List<Map<String, dynamic>>.from(
            lookups['maritalStatuses'] as List? ?? const [],
          );
        });
      }

      setState(() {
        _countryOptions = List<Map<String, dynamic>>.from(
          countriesData is List ? countriesData : const [],
        );
      });
    } catch (_) {
      setState(() {
        _religionOptions = [];
        _casteOptions = [];
        _countryOptions = [];
        _genderOptions = [];
        _maritalOptions = [];
      });
    } finally {
      if (mounted) setState(() => _lookupsLoading = false);
    }
  }

  Future<void> _loadStates(String countryId) async {
    if (countryId.isEmpty) {
      setState(() {
        _stateOptions = [];
        _cityOptions = [];
      });
      return;
    }
    setState(() {
      _stateLoading = true;
      _cityOptions = [];
    });
    try {
      final res = await http.get(
        Uri.parse(
          _apiUrl('/api/locations/states/${Uri.encodeComponent(countryId)}'),
        ),
      );
      final data = jsonDecode(res.body);
      final rows = List<Map<String, dynamic>>.from(
        data is Map<String, dynamic>
            ? List<dynamic>.from(
                data['data'] ?? data['states'] ?? const [],
              ).map((item) => Map<String, dynamic>.from(item as Map)).toList()
            : data is List
            ? data
                  .map((item) => Map<String, dynamic>.from(item as Map))
                  .toList()
            : const [],
      );
      setState(() => _stateOptions = rows);
    } catch (_) {
      setState(() => _stateOptions = []);
    } finally {
      if (mounted) setState(() => _stateLoading = false);
    }
  }

  Future<void> _loadCities(String stateId) async {
    if (stateId.isEmpty) {
      setState(() => _cityOptions = []);
      return;
    }
    setState(() => _cityLoading = true);
    try {
      final res = await http.get(
        Uri.parse(
          _apiUrl('/api/locations/cities/${Uri.encodeComponent(stateId)}'),
        ),
      );
      final data = jsonDecode(res.body);
      final rows = List<Map<String, dynamic>>.from(
        data is Map<String, dynamic>
            ? List<dynamic>.from(
                data['data'] ?? data['cities'] ?? const [],
              ).map((item) => Map<String, dynamic>.from(item as Map)).toList()
            : data is List
            ? data
                  .map((item) => Map<String, dynamic>.from(item as Map))
                  .toList()
            : const [],
      );
      setState(() => _cityOptions = rows);
    } catch (_) {
      setState(() => _cityOptions = []);
    } finally {
      if (mounted) setState(() => _cityLoading = false);
    }
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final token = await _token();
      if (token == null || token.isEmpty) {
        setState(() => _error = 'Please login to view communities.');
        return;
      }

      final responses = await Future.wait([
        http.get(
          Uri.parse(_apiUrl('/api/forum/communities')),
          headers: {'Authorization': 'Bearer $token'},
        ),
        http.get(
          Uri.parse(_apiUrl('/api/forum/me/communities')),
          headers: {'Authorization': 'Bearer $token'},
        ),
        http.get(
          Uri.parse(_apiUrl('/api/forum/me/posts')),
          headers: {'Authorization': 'Bearer $token'},
        ),
      ]);

      final allData = jsonDecode(responses[0].body) as Map<String, dynamic>?;
      final myData = jsonDecode(responses[1].body) as Map<String, dynamic>?;
      final postsData = jsonDecode(responses[2].body) as Map<String, dynamic>?;

      if (responses[0].statusCode != 200 || allData?['success'] != true) {
        throw Exception(
          (allData?['message'] ?? 'Failed to load communities').toString(),
        );
      }
      if (responses[1].statusCode != 200 || myData?['success'] != true) {
        throw Exception(
          (myData?['message'] ?? 'Failed to load my communities').toString(),
        );
      }
      if (responses[2].statusCode != 200 || postsData?['success'] != true) {
        throw Exception(
          (postsData?['message'] ?? 'Failed to load my posts').toString(),
        );
      }

      setState(() {
        _allCommunities = List<Map<String, dynamic>>.from(
          allData?['communities'] as List? ?? const [],
        );
        _myCommunities = List<Map<String, dynamic>>.from(
          myData?['communities'] as List? ?? const [],
        );
        _myPosts = List<Map<String, dynamic>>.from(
          postsData?['posts'] as List? ?? const [],
        );
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _joinCommunity(int communityId) async {
    setState(() {
      _joinBusy = true;
      _error = '';
    });
    try {
      final token = await _token();
      if (!mounted) return;
      final res = await http.post(
        Uri.parse(_apiUrl('/api/forum/join')),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode({'community_id': communityId}),
      );
      if (!mounted) return;
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      if (res.statusCode == 200 && body?['success'] == true) {
        if (body?['status']?.toString() == 'pending') {
          setState(() => _joinPending[communityId] = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Join request submitted. Waiting for approval.'),
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Joined community.')));
          await _loadAll();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text((body?['message'] ?? 'Unable to join').toString()),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to join')));
    } finally {
      if (mounted) setState(() => _joinBusy = false);
    }
  }

  Future<void> _createCommunity() async {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final religion = _religionController.text.trim();
    final caste = _casteController.text.trim();
    final country = _countryController.text.trim();
    final state = _stateController.text.trim();
    final city = _cityController.text.trim();
    final gender = _genderController.text.trim();
    final maritalStatus = _maritalStatusController.text.trim();
    if (name.isEmpty) {
      setState(() => _createError = 'Community name is required');
      return;
    }
    if ([
      religion,
      caste,
      country,
      state,
      city,
      gender,
      maritalStatus,
    ].any((value) => value.isEmpty)) {
      setState(
        () => _createError = 'Please complete all community profile fields',
      );
      return;
    }

    setState(() {
      _createBusy = true;
      _createError = '';
    });

    try {
      final token = await _token();
      final res = await http.post(
        Uri.parse(_apiUrl('/api/forum/communities')),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode({
          'name': name,
          'description': description,
          'visibility': _visibility,
          'religion': religion,
          'caste': caste,
          'country': country,
          'state': state,
          'city': city,
          'gender': gender,
          'marital_status': maritalStatus,
          'community_tag': [
            religion,
            caste,
            city,
            gender,
            maritalStatus,
          ].where((value) => value.isNotEmpty).join('/'),
        }),
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      if (res.statusCode == 200 && body?['success'] == true) {
        _nameController.clear();
        _descriptionController.clear();
        _religionController.clear();
        _casteController.clear();
        _countryController.clear();
        _stateController.clear();
        _cityController.clear();
        _genderController.clear();
        _maritalStatusController.clear();
        setState(() => _showCreate = false);
        await _loadAll();
      } else {
        setState(
          () => _createError =
              (body?['message'] ?? 'Failed to create community').toString(),
        );
      }
    } catch (_) {
      setState(() => _createError = 'Failed to create community');
    } finally {
      if (mounted) setState(() => _createBusy = false);
    }
  }

  void _openEditPost(Map<String, dynamic> post) {
    _editPost = post;
    _editNameController.text = post['title']?.toString() ?? '';
    _editDescriptionController.text = post['content']?.toString() ?? '';
    setState(() {
      _editError = '';
      _editImage = null;
      _editRemoveImage = false;
      _showEdit = true;
    });
  }

  Future<void> _pickEditImage() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null || !mounted) return;
      if (await image.length() > 10 * 1024 * 1024) {
        setState(() => _editError = 'Image must be 10 MB or smaller');
        return;
      }
      setState(() {
        _editImage = image;
        _editRemoveImage = false;
        _editError = '';
      });
    } catch (_) {
      if (mounted) setState(() => _editError = 'Unable to select image');
    }
  }

  Future<void> _saveEditPost() async {
    final post = _editPost;
    if (post == null) return;
    final title = _editNameController.text.trim();
    final content = _editDescriptionController.text.trim();
    if (title.isEmpty) {
      setState(() => _editError = 'Post title is required');
      return;
    }
    if (content.isEmpty) {
      setState(() => _editError = 'Post content is required');
      return;
    }

    setState(() {
      _editBusy = true;
      _editError = '';
    });

    try {
      final token = await _token();
      final request = http.MultipartRequest(
        'PATCH',
        Uri.parse(_apiUrl('/api/forum/threads/${post['id']}')),
      );
      request.headers['Authorization'] = 'Bearer ${token ?? ''}';
      request.fields['title'] = title;
      request.fields['content'] = content;
      if (_editRemoveImage) request.fields['remove_image'] = 'true';
      final image = _editImage;
      if (image != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            await image.readAsBytes(),
            filename: image.name,
          ),
        );
      }

      final response = await request.send();
      final text = await response.stream.bytesToString();
      final body = jsonDecode(text) as Map<String, dynamic>?;
      if (response.statusCode == 200 && body?['success'] == true) {
        setState(() {
          _showEdit = false;
          _editPost = null;
          _editImage = null;
          _editRemoveImage = false;
        });
        await _loadAll();
      } else {
        setState(
          () => _editError = (body?['message'] ?? 'Failed to update post')
              .toString(),
        );
      }
    } catch (_) {
      setState(() => _editError = 'Failed to update post');
    } finally {
      if (mounted) setState(() => _editBusy = false);
    }
  }

  Future<void> _openRequests(Map<String, dynamic> community) async {
    setState(() => _requestsBusy = true);
    List<Map<String, dynamic>> requests = [];
    String? requestError;

    try {
      final token = await _token();
      if (!mounted) return;
      final res = await http.get(
        Uri.parse(
          _apiUrl('/api/forum/communities/${community['id']}/requests'),
        ),
        headers: {'Authorization': 'Bearer ${token ?? ''}'},
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      if (res.statusCode == 200 &&
          body?['success'] == true &&
          body?['requests'] is List) {
        requests = List<Map<String, dynamic>>.from(body!['requests'] as List);
      } else {
        requestError = (body?['message'] ?? 'Failed to load requests')
            .toString();
      }
    } catch (_) {
      requestError = 'Failed to load requests';
    } finally {
      if (mounted) setState(() => _requestsBusy = false);
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${community['name'] ?? 'Community'} requests'),
        content: SizedBox(
          width: double.maxFinite,
          child: requestError != null
              ? Text(requestError)
              : requests.isEmpty
              ? const Text('There are no pending requests.')
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: requests.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    final memberId =
                        (request['matriId'] ??
                                request['matri_id'] ??
                                request['userId'] ??
                                request['user_id'] ??
                                '')
                            .toString();
                    final memberName =
                        (request['name'] ??
                                request['full_name'] ??
                                request['first_name'] ??
                                memberId)
                            .toString();

                    return ListTile(
                      title: Text(memberName.isEmpty ? 'Member' : memberName),
                      subtitle: memberId.isEmpty ? null : Text(memberId),
                      trailing: memberId.isEmpty
                          ? null
                          : Wrap(
                              spacing: 4,
                              children: [
                                IconButton(
                                  tooltip: 'Approve request',
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop();
                                    _actOnRequest(
                                      int.tryParse(
                                            community['id']?.toString() ?? '',
                                          ) ??
                                          0,
                                      memberId,
                                      'approve',
                                    );
                                  },
                                  icon: const Icon(Icons.check),
                                ),
                                IconButton(
                                  tooltip: 'Reject request',
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop();
                                    _actOnRequest(
                                      int.tryParse(
                                            community['id']?.toString() ?? '',
                                          ) ??
                                          0,
                                      memberId,
                                      'reject',
                                    );
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                              ],
                            ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _actOnRequest(
    int communityId,
    String matriId,
    String action,
  ) async {
    try {
      final token = await _token();
      final res = await http.patch(
        Uri.parse(
          _apiUrl('/api/forum/communities/$communityId/requests/$matriId'),
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode({'action': action}),
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      if (res.statusCode == 200 && body?['success'] == true) {
        await _loadAll();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text((body?['message'] ?? 'Failed').toString())),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed')));
    }
  }

  List<Map<String, dynamic>> get _filteredCommunities {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _allCommunities;
    return _allCommunities.where((community) {
      final name = community['name']?.toString().toLowerCase() ?? '';
      return name.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final myIds = _myCommunities.map((c) => c['id']).toSet();
    final browseCommunities = _filteredCommunities
        .where((community) => !myIds.contains(community['id']))
        .toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0F172A) : kCommunityBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAll,
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHero(isDark),
                    const SizedBox(height: 16),
                    _StatsRow(
                      communities: _allCommunities.length,
                      mine: _myCommunities.length,
                      posts: _myPosts.length,
                    ),
                    const SizedBox(height: 16),
                    _buildSearchBar(),
                    const SizedBox(height: 16),
                    if (_loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_error.isNotEmpty)
                      _emptyState(
                        _error,
                        'Unable to load communities.',
                        actionText: 'Retry',
                        onAction: _loadAll,
                      )
                    else ...[
                      _sectionHeader(
                        'My communities',
                        '${_myCommunities.length} joined',
                      ),
                      const SizedBox(height: 12),
                      if (_myCommunities.isEmpty)
                        _emptyState(
                          'No joined communities yet',
                          'Join a community to see it here.',
                        )
                      else
                        ..._myCommunities.map(_buildMyCommunityCard),
                      const SizedBox(height: 20),
                      _sectionHeader(
                        'Browse communities',
                        '${browseCommunities.length} available',
                      ),
                      const SizedBox(height: 12),
                      if (browseCommunities.isEmpty)
                        _emptyState(
                          'No more communities found',
                          'Try clearing the search or create a new community.',
                        )
                      else
                        ...browseCommunities.map(_buildBrowseCommunityCard),
                      const SizedBox(height: 20),
                      _sectionHeader('My posts', '${_myPosts.length} posts'),
                      const SizedBox(height: 12),
                      if (_myPosts.isEmpty)
                        _emptyState(
                          'No posts yet',
                          'Your community posts will appear here.',
                        )
                      else
                        ..._myPosts.map(_buildPostCard),
                    ],
                  ],
                ),
              ),
              if (_showCreate) _buildCreateModal(),
              if (_showEdit) _buildEditModal(),
              Align(
                alignment: Alignment.bottomCenter,
                child: BottomNavBar(
                  isDark: isDark,
                  currentIndex: 2,
                  onTap: (index) {
                    if (index == 3) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MessagingPage(),
                        ),
                      );
                    } else if (index == 4) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NotificationsPage(),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateModal,
        backgroundColor: kCommunityPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create Community'),
      ),
    );
  }

  Widget _buildHero(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffE91E63), Color(0xff7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.groups_rounded, color: Colors.white),
          const SizedBox(height: 12),
          const Text(
            'Communities',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Explore communities, manage memberships, and create public or private groups.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _HeroChip(label: 'Join instantly', icon: Icons.public_rounded),
              _HeroChip(label: 'Private approvals', icon: Icons.lock_rounded),
              _HeroChip(label: 'Real API data', icon: Icons.cloud_sync_rounded),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: _openCreateModal,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Create Community'),
              ),
              OutlinedButton.icon(
                onPressed: _loadAll,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search communities',
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: kCommunityBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: kCommunityBorder),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: kCommunityTextDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: kCommunityTextMuted),
              ),
            ],
          ),
        ),
        if (title == 'Browse communities')
          TextButton(
            onPressed: _openCreateModal,
            child: const Text('Create new'),
          ),
      ],
    );
  }

  Widget _buildMyCommunityCard(Map<String, dynamic> community) {
    final pending =
        int.tryParse(community['pending_requests']?.toString() ?? '0') ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kCommunityBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  community['name']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (pending > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffFDF2F8),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$pending pending',
                    style: const TextStyle(
                      color: kCommunityPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            community['description']?.toString() ?? 'No description',
            style: const TextStyle(color: kCommunityTextMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaPill(
                label: '${community['member_count'] ?? 0} members',
                icon: Icons.group_rounded,
              ),
              _MetaPill(
                label: '${community['post_count'] ?? 0} posts',
                icon: Icons.article_outlined,
              ),
              _MetaPill(
                label: (community['visibility']?.toString() ?? 'public')
                    .toUpperCase(),
                icon: Icons.shield_outlined,
              ),
            ],
          ),
          if (pending > 0) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _requestsBusy ? null : () => _openRequests(community),
              icon: const Icon(Icons.manage_accounts_outlined, size: 16),
              label: const Text('View requests'),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ForumPage(
                      initialCommunityId: int.tryParse(
                        community['id']?.toString() ?? '0',
                      ),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Open forum'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrowseCommunityCard(Map<String, dynamic> community) {
    final id = int.tryParse(community['id']?.toString() ?? '') ?? 0;
    final pending = _joinPending[id] == true;
    final private =
        (community['visibility']?.toString() ?? 'public') == 'private';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kCommunityBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xffE91E63), Color(0xff7C3AED)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.groups_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  community['name']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  community['description']?.toString() ?? 'No description',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kCommunityTextMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetaPill(
                      label: '${community['member_count'] ?? 0} members',
                      icon: Icons.group_rounded,
                    ),
                    _MetaPill(
                      label: private ? 'Private' : 'Public',
                      icon: private ? Icons.lock_rounded : Icons.public_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: (pending || _joinBusy) ? null : () => _joinCommunity(id),
            child: Text(pending ? 'Pending' : 'Join'),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ForumPage(initialCommunityId: id),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final image = post['image']?.toString().trim() ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kCommunityBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                image.startsWith('http') ? image : _apiUrl(image),
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (image.isNotEmpty) const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  post['title']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Edit post',
                onPressed: () => _openEditPost(post),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            post['content']?.toString() ?? '',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: kCommunityTextMuted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaPill(
                label: post['community_name']?.toString() ?? 'Community',
                icon: Icons.groups_rounded,
              ),
              _MetaPill(
                label: '${post['comment_count'] ?? 0} replies',
                icon: Icons.chat_bubble_outline_rounded,
              ),
              _MetaPill(
                label: _formatDate(post['created_at']?.toString() ?? ''),
                icon: Icons.schedule_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      return DateTime.parse(raw).toLocal().toString().split('.').first;
    } catch (_) {
      return raw;
    }
  }

  Widget _emptyState(
    String title,
    String subtitle, {
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kCommunityBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: kCommunityTextMuted)),
          if (actionText != null) ...[
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onAction, child: Text(actionText)),
          ],
        ],
      ),
    );
  }

  Widget _buildCreateModal() {
    return _FormModal(
      title: 'Create Community',
      subtitle:
          'Public communities join instantly. Private communities approve requests.',
      onClose: () => setState(() => _showCreate = false),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileDefaultsCard(
              loading: _profileDefaultsLoading,
              values: {
                'Religion': _profileDefaultLabel(
                  'religion_display',
                  'religion',
                ),
                'Caste': _profileDefaultLabel('caste_display', 'caste'),
                'Gender': _profileDefaultLabel('gender_display', 'gender'),
                'Marital status': _profileDefaultLabel(
                  'marital_status_display',
                  'marital_status',
                ),
                'Country': _profileDefaultLabel('country_display', 'country'),
                'State': _profileDefaultLabel('state_display', 'state'),
                'City': _profileDefaultLabel('city_display', 'city'),
              },
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final twoCol = constraints.maxWidth >= 900;
                final fieldGap = const SizedBox(height: 12);
                return Column(
                  children: [
                    if (twoCol)
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Community name',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _descriptionController,
                              minLines: 3,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                labelText: 'Description',
                              ),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Community name',
                        ),
                      ),
                      fieldGap,
                      TextField(
                        controller: _descriptionController,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                    ],
                    fieldGap,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _VisibilityChip(
                          label: 'Public',
                          selected: _visibility == 'public',
                          onTap: () => setState(() => _visibility = 'public'),
                        ),
                        _VisibilityChip(
                          label: 'Private',
                          selected: _visibility == 'private',
                          onTap: () => setState(() => _visibility = 'private'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: twoCol ? 2 : 1,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: twoCol ? 2.8 : 3.2,
                      children: [
                        _DropdownField(
                          controller: _religionController,
                          label: 'Religion',
                          options: _religionOptions
                              .map(_lookupLabel)
                              .where((value) => value.isNotEmpty)
                              .toList(),
                          loading: _lookupsLoading,
                          onChanged: (value) {
                            _religionController.text = value ?? '';
                            _casteController.clear();
                            _loadLookups(
                              religionId:
                                  _lookupIdForLabel(_religionOptions, value) ??
                                  value,
                            );
                            setState(() {});
                          },
                        ),
                        _DropdownField(
                          controller: _casteController,
                          label: 'Caste / Sect',
                          options: _casteOptions
                              .map(_lookupLabel)
                              .where((value) => value.isNotEmpty)
                              .toList(),
                        ),
                        _DropdownField(
                          controller: _countryController,
                          label: 'Country',
                          options: _countryOptions
                              .map(_lookupLabel)
                              .where((value) => value.isNotEmpty)
                              .toList(),
                          onChanged: (value) {
                            _countryController.text = value ?? '';
                            _stateController.clear();
                            _cityController.clear();
                            _loadStates(
                              _lookupIdForLabel(_countryOptions, value) ??
                                  value ??
                                  '',
                            );
                            setState(() {});
                          },
                        ),
                        _DropdownField(
                          controller: _stateController,
                          label: 'State',
                          options: _stateOptions
                              .map(_lookupLabel)
                              .where((value) => value.isNotEmpty)
                              .toList(),
                          loading: _stateLoading,
                          onChanged: (value) {
                            _stateController.text = value ?? '';
                            _cityController.clear();
                            _loadCities(
                              _lookupIdForLabel(_stateOptions, value) ??
                                  value ??
                                  '',
                            );
                            setState(() {});
                          },
                        ),
                        _DropdownField(
                          controller: _cityController,
                          label: 'City',
                          options: _cityOptions
                              .map(_lookupLabel)
                              .where((value) => value.isNotEmpty)
                              .toList(),
                          loading: _cityLoading,
                          onChanged: (value) {
                            _cityController.text = value ?? '';
                            setState(() {});
                          },
                        ),
                        _DropdownField(
                          controller: _genderController,
                          label: 'Gender',
                          options: _genderOptions
                              .map(_lookupLabel)
                              .where((value) => value.isNotEmpty)
                              .toList(),
                        ),
                        _DropdownField(
                          controller: _maritalStatusController,
                          label: 'Marital status',
                          options: _maritalOptions
                              .map(_lookupLabel)
                              .where((value) => value.isNotEmpty)
                              .toList(),
                        ),
                        _CommunityTagPreview(
                          religion: _religionController.text,
                          caste: _casteController.text,
                          city: _cityController.text,
                          gender: _genderController.text,
                          maritalStatus: _maritalStatusController.text,
                        ),
                      ],
                    ),
                    if (_visibility == 'private') ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xffFFFBEB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xffFCD34D)),
                        ),
                        child: const Text(
                          'Private community: new members must be approved by you.',
                          style: TextStyle(
                            color: Color(0xff92400E),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    if (_createError.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        _createError,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _createBusy
                                ? null
                                : () => setState(() => _showCreate = false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _createBusy ? null : _createCommunity,
                            child: _createBusy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Create'),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditModal() {
    final existingImage = _editPost?['image']?.toString().trim() ?? '';
    return _FormModal(
      title: 'Edit Post',
      subtitle: 'Update your post and its image.',
      onClose: () => setState(() => _showEdit = false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _editNameController,
            decoration: const InputDecoration(labelText: 'Post title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _editDescriptionController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Post content'),
          ),
          if (existingImage.isNotEmpty &&
              !_editRemoveImage &&
              _editImage == null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                existingImage.startsWith('http')
                    ? existingImage
                    : _apiUrl(existingImage),
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
          if (_editImage != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Selected: ${_editImage!.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _editBusy ? null : _pickEditImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(_editImage == null ? 'Add image' : 'Replace image'),
              ),
              if (existingImage.isNotEmpty && !_editRemoveImage)
                TextButton.icon(
                  onPressed: _editBusy
                      ? null
                      : () => setState(() {
                          _editImage = null;
                          _editRemoveImage = true;
                        }),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Remove image'),
                ),
              if (_editRemoveImage)
                TextButton.icon(
                  onPressed: _editBusy
                      ? null
                      : () => setState(() => _editRemoveImage = false),
                  icon: const Icon(Icons.undo_rounded),
                  label: const Text('Keep current image'),
                ),
            ],
          ),
          if (_editError.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              _editError,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _editBusy
                      ? null
                      : () => setState(() => _showEdit = false),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: _editBusy ? null : _saveEditPost,
                  child: _editBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save post'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormModal extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onClose;
  final Widget child;

  const _FormModal({
    required this.title,
    required this.subtitle,
    required this.onClose,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.42),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: kCommunityTextDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: kCommunityTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onClose,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _HeroChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int communities;
  final int mine;
  final int posts;

  const _StatsRow({
    required this.communities,
    required this.mine,
    required this.posts,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Communities',
            value: communities.toString(),
            icon: Icons.groups_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Mine',
            value: mine.toString(),
            icon: Icons.home_work_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Posts',
            value: posts.toString(),
            icon: Icons.article_outlined,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kCommunityBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: kCommunityPrimary),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: kCommunityTextMuted),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final IconData icon;

  const _MetaPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xffFAFAFB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: kCommunityBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: kCommunityTextMuted),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kCommunityTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisibilityChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _VisibilityChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final List<String> options;
  final bool loading;
  final ValueChanged<String?>? onChanged;

  const _DropdownField({
    required this.controller,
    required this.label,
    required this.options,
    this.loading = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: controller.text.isEmpty ? null : controller.text,
      items: options
          .map(
            (option) =>
                DropdownMenuItem<String>(value: option, child: Text(option)),
          )
          .toList(),
      onChanged: loading
          ? null
          : (value) {
              controller.text = value ?? '';
              onChanged?.call(value);
            },
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : null,
      ),
    );
  }
}

class _CommunityTagPreview extends StatelessWidget {
  final String religion;
  final String caste;
  final String city;
  final String gender;
  final String maritalStatus;

  const _CommunityTagPreview({
    required this.religion,
    required this.caste,
    required this.city,
    required this.gender,
    required this.maritalStatus,
  });

  @override
  Widget build(BuildContext context) {
    final tag = [
      religion,
      caste,
      city,
      gender,
      maritalStatus,
    ].where((value) => value.trim().isNotEmpty).join('/');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffFDF2F8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffF9A8D4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Community tag',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: kCommunityPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tag.isEmpty ? 'Select attributes to generate tag' : tag,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: kCommunityTextDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tag format: religion/caste/city/gender/marital status',
            style: TextStyle(fontSize: 12, color: kCommunityTextMuted),
          ),
        ],
      ),
    );
  }
}

class _ProfileDefaultsCard extends StatelessWidget {
  final bool loading;
  final Map<String, String> values;

  const _ProfileDefaultsCard({required this.loading, required this.values});

  @override
  Widget build(BuildContext context) {
    final available = values.entries
        .where((entry) => entry.value.trim().isNotEmpty)
        .toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffBFDBFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile defaults',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xff1D4ED8),
            ),
          ),
          SizedBox(height: 8),
          if (loading)
            const LinearProgressIndicator(minHeight: 2)
          else if (available.isEmpty)
            const Text(
              'No matching profile defaults found yet.',
              style: TextStyle(fontSize: 12, color: kCommunityTextMuted),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: available
                  .map(
                    (entry) => Chip(
                      label: Text('${entry.key}: ${entry.value}'),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}
