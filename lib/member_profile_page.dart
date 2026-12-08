import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'app_config.dart';
import 'interest_message_dialog.dart';
import 'member_profile_api_service.dart';
import 'messaging_page.dart';

class MemberProfilePage extends StatefulWidget {
  const MemberProfilePage({
    super.key,
    required this.matriId,
    this.initialProfile = const {},
  });

  final String matriId;
  final Map<String, dynamic> initialProfile;

  @override
  State<MemberProfilePage> createState() => _MemberProfilePageState();
}

class _MemberProfilePageState extends State<MemberProfilePage> {
  static const _primary = Color(0xffE91E63);
  final _api = MemberProfileApiService();
  Map<String, dynamic> _info = {};
  Map<String, dynamic> _details = {};
  Map<String, dynamic> _preferences = {};
  Map<String, dynamic> _trust = {};
  Map<String, dynamic> _status = {};
  Map<String, dynamic> _verification = {};
  Map<String, dynamic> _broker = {};
  Map<String, Map<String, String>> _communityLabels = {};
  List<String> _photos = [];
  List<Map<String, dynamic>> _redFlags = [];
  List<Map<String, dynamic>> _greenFlags = [];
  List<Map<String, dynamic>> _notes = [];
  bool _canViewPhotos = true;
  String _photoRequestStatus = 'none';
  String _contactRequestStatus = 'none';
  bool _contactPermissionRequired = false;
  bool _shortlisted = false;
  bool _interestSent = false;
  bool _blocked = false;
  bool _loadingAction = false;
  String _biodataState = 'checking';
  String? _biodataExtension;
  String? _biodataActionError;
  bool _loadingBiodata = false;
  String? _requestingSection;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Map<String, dynamic>?> _tryRequest(
    Future<Map<String, dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _tryBiodataAvailability(String matriId) async {
    try {
      final response = await _api.fetchBiodataAvailability(matriId);
      return {
        ...response,
        '_loadState': response['available'] == true ? 'available' : 'none',
      };
    } on MemberProfileApiException catch (error) {
      return {
        '_loadState': [401, 403, 404].contains(error.statusCode)
            ? 'forbidden'
            : 'error',
      };
    } catch (_) {
      return {'_loadState': 'error'};
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final matriId = widget.matriId.trim();
    if (matriId.isEmpty || matriId.toLowerCase().contains('unavailable')) {
      setState(() {
        _loading = false;
        _error = 'This profile does not have a valid Matri ID.';
      });
      return;
    }

    final responses = await Future.wait([
      _tryRequest(() => _api.fetchProfileInfo(matriId)),
      _tryRequest(() => _api.fetchProfileDetails(matriId)),
      _tryRequest(() => _api.fetchPhotos(matriId)),
      _tryRequest(() => _api.fetchTrust(matriId)),
      _tryRequest(() => _api.fetchStatus(matriId)),
      _tryRequest(() => _api.fetchPartnerPreferences(matriId)),
      _tryBiodataAvailability(matriId),
      _tryRequest(() => _api.fetchMemberVerification(matriId)),
      _tryRequest(() => _api.fetchBrokerInfo(matriId)),
      _tryRequest(() => _api.checkShortlist(matriId)),
      _tryRequest(() => _api.checkInterest(matriId)),
      _tryRequest(() => _api.fetchContactRequestStatus(matriId)),
      _tryRequest(() => _api.fetchBlockedStatus(matriId)),
      _tryRequest(() => _api.fetchFlags('redflags', matriId)),
      _tryRequest(() => _api.fetchFlags('greenflags', matriId)),
      _tryRequest(() => _api.fetchNotes(matriId)),
      _tryRequest(() => _api.fetchDropdownOptions()),
    ]);
    if (!mounted) return;

    final photoData = responses[2] ?? <String, dynamic>{};
    final info = _unwrap(responses[0], const ['profile', 'member']);
    final details = _unwrap(responses[1], const ['details', 'profile']);
    final visibility = details['visibility'];
    final communityVisibility = visibility is Map
        ? visibility['community']
        : null;
    final visibleValue = communityVisibility is Map
        ? communityVisibility['visible']
        : null;
    final canViewCommunity = communityVisibility is Map && _truth(visibleValue);
    final religionId = _firstText(details, const ['religion']);
    final casteResponse =
        canViewCommunity && int.tryParse(religionId ?? '') != null
        ? await _tryRequest(() => _api.fetchCasteOptions(religionId!))
        : null;
    if (!mounted) return;
    final dropdownResponse = responses[16] ?? <String, dynamic>{};
    final dropdowns = dropdownResponse['data'] is Map
        ? Map<String, dynamic>.from(dropdownResponse['data'] as Map)
        : <String, dynamic>{};
    final casteData = casteResponse?['data'];
    final communityLabels = <String, Map<String, String>>{
      'religion': _optionLabels(dropdowns['religions']),
      'mother_tongue': _optionLabels(dropdowns['motherTongues']),
      'caste': _optionLabels(casteData),
    };
    final contactRequest = responses[11] ?? <String, dynamic>{};
    final contactRequestData = contactRequest['request'] is Map
        ? Map<String, dynamic>.from(contactRequest['request'] as Map)
        : contactRequest;
    final profileFlags = <String, dynamic>{...info, ...contactRequestData};
    final rawPhotos =
        photoData['photos'] ?? photoData['images'] ?? photoData['gallery'];
    final photos = rawPhotos is List
        ? rawPhotos
              .map((photo) {
                final value = photo is Map
                    ? photo['url'] ??
                          photo['photo_url'] ??
                          photo['image_url'] ??
                          photo['path']
                    : photo;
                return _api.normalizePhotoUrl(value);
              })
              .whereType<String>()
              .toList()
        : <String>[];
    final initialPhoto = _firstText(widget.initialProfile, const [
      'photo_url',
      'photo',
      'gallery_photo1',
      'photo1',
    ]);
    if (photos.isEmpty && initialPhoto != null) {
      final normalized = _api.normalizePhotoUrl(initialPhoto);
      if (normalized != null) photos.add(normalized);
    }

    setState(() {
      _info = info;
      _details = details;
      _communityLabels = communityLabels;
      _canViewPhotos = photoData['canViewPhotos'] != false;
      _photoRequestStatus = photoData['requestStatus']?.toString() ?? 'none';
      _photos = photos;
      _trust = _unwrap(responses[3], const ['trust']);
      _status = _unwrap(responses[4], const ['status']);
      _preferences = _unwrap(responses[5], const ['preferences']);
      _verification = _unwrap(responses[7], const ['verification']);
      _broker = responses[8] ?? <String, dynamic>{};
      _shortlisted = _truth((responses[9] ?? {})['shortlisted']);
      _interestSent = _truth(
        (responses[10] ?? {})['alreadySent'] ??
            (responses[10] ?? {})['interestSent'] ??
            (responses[10] ?? {})['hasInterest'] ??
            (responses[10] ?? {})['hasSent'],
      );
      _contactRequestStatus =
          _firstText(profileFlags, const [
            'contactPermissionRequestStatus',
            'requestStatus',
            'status',
          ]) ??
          'none';
      _contactPermissionRequired = _truth(
        profileFlags['contactPermissionRequired'] ??
            profileFlags['permissionRequired'],
      );
      _blocked = _truth(
        (responses[12] ?? {})['isBlocked'] ?? (responses[12] ?? {})['blocked'],
      );
      _redFlags = _extractItems(responses[13], const [
        'redFlags',
        'flags',
        'items',
      ]);
      _greenFlags = _extractItems(responses[14], const [
        'greenFlags',
        'flags',
        'items',
      ]);
      _notes = _extractItems(responses[15], const ['notes', 'items']);
      final biodata = responses[6] ?? <String, dynamic>{};
      _biodataState = biodata['_loadState']?.toString() ?? 'error';
      _biodataExtension = biodata['extension']?.toString();
      _biodataActionError = null;
      _loading = false;
      if (responses.every((response) => response == null)) {
        _error = 'Profile details could not be loaded. Please try again.';
      }
    });
  }

  Map<String, dynamic> _unwrap(
    Map<String, dynamic>? response,
    List<String> keys,
  ) {
    if (response == null) return {};
    for (final key in keys) {
      final nested = response[key];
      if (nested is Map) return Map<String, dynamic>.from(nested);
    }
    return response;
  }

  List<Map<String, dynamic>> _extractItems(
    Map<String, dynamic>? response,
    List<String> keys,
  ) {
    if (response == null) return [];
    for (final key in keys) {
      final value = response[key];
      if (value is List) {
        return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
      }
    }
    return [];
  }

  Map<String, String> _optionLabels(dynamic options) {
    if (options is! List) return {};
    final labels = <String, String>{};
    for (final option in options.whereType<Map>()) {
      final value = _firstText(Map<String, dynamic>.from(option), const [
        'value',
        'id',
      ]);
      final label = _firstText(Map<String, dynamic>.from(option), const [
        'label',
        'name',
      ]);
      if (value != null && label != null) labels[value] = label;
    }
    return labels;
  }

  static bool _truth(dynamic value) =>
      value == true || value?.toString() == '1' || value?.toString() == 'true';

  static String? _firstText(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key]?.toString().trim();
      if (value != null &&
          value.isNotEmpty &&
          value.toLowerCase() != 'null' &&
          value.toLowerCase() != 'undefined') {
        return value;
      }
    }
    return null;
  }

  String? _value(List<String> keys) {
    for (final source in [_info, _details, widget.initialProfile]) {
      final result = _firstText(source, keys);
      if (result != null) return result;
    }
    return null;
  }

  String? _communityFieldValue(String label, List<String> keys) {
    final value = _value(keys);
    if (value == null) return null;
    final lookupKey = switch (label.toLowerCase()) {
      'religion' => 'religion',
      'caste' => 'caste',
      'mother tongue' => 'mother_tongue',
      _ => null,
    };
    if (lookupKey == null) return value;
    final displayValue = _communityLabels[lookupKey]?[value];
    if (displayValue != null) return displayValue;
    return int.tryParse(value) == null ? value : null;
  }

  String get _name {
    final direct = _value(const ['name', 'full_name']);
    if (direct != null) return direct;
    final first = _value(const ['f_name', 'firstName', 'first_name']) ?? '';
    final last = _value(const ['l_name', 'lastName', 'last_name']) ?? '';
    return [first, last].where((part) => part.isNotEmpty).join(' ').isEmpty
        ? 'Member'
        : [first, last].where((part) => part.isNotEmpty).join(' ');
  }

  String get _location {
    final parts = [
      _value(const ['city', 'city_name']),
      _value(const ['state', 'state_name']),
      _value(const ['country', 'country_name']),
    ].whereType<String>().where((part) => part.isNotEmpty).toSet();
    return parts.isEmpty
        ? (_value(const ['location']) ?? '')
        : parts.join(', ');
  }

  Future<void> _requestAccess(String section) async {
    setState(() => _requestingSection = section);
    try {
      final response = await _api.requestSectionAccess(
        matriId: widget.matriId,
        section: section,
      );
      if (!mounted) return;
      if (section == 'photo_show') {
        setState(() {
          _photoRequestStatus =
              response['requestStatus']?.toString() ?? 'pending';
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ?? 'Access request sent.',
          ),
        ),
      );
      if (section != 'photo_show') await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _requestingSection = null);
    }
  }

  Future<void> _requestContact() async {
    setState(() => _loadingAction = true);
    try {
      final response = await _api.requestPhone(widget.matriId);
      if (!mounted) return;
      final status = _firstText(response, const ['request_status', 'status']);
      if (status != null) _contactRequestStatus = status;
      _contactPermissionRequired = _truth(
        response['permission_required'] ?? response['permissionRequired'],
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ?? 'Contact request submitted.',
          ),
        ),
      );
      await _load();
    } on MemberProfileApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _loadingAction = false);
    }
  }

  Future<void> _toggleShortlist() async {
    setState(() => _loadingAction = true);
    try {
      final response = await _api.toggleShortlist(widget.matriId);
      if (!mounted) return;
      setState(() => _shortlisted = _truth(response['shortlisted']));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message']?.toString() ?? 'Updated.')),
      );
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _loadingAction = false);
    }
  }

  Future<void> _sendInterest(String message) async {
    setState(() => _loadingAction = true);
    try {
      final response = await _api.sendInterest(
        matriId: widget.matriId,
        message: message,
      );
      if (!mounted) return;
      setState(() => _interestSent = true);
      _showMessage(response['message']?.toString() ?? 'Interest sent.');
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _loadingAction = false);
    }
  }

  Future<void> _chooseInterestMessage() async {
    final message = await showInterestMessageDialog(context);
    if (message != null) await _sendInterest(message);
  }

  void _openChat() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            MessagingPage(initialMatriId: widget.matriId, initialName: _name),
      ),
    );
  }

  Future<void> _toggleBlock() async {
    final block = !_blocked;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(block ? 'Block this profile?' : 'Unblock this profile?'),
        content: Text(
          block
              ? 'This member will no longer be able to contact you.'
              : 'This member will be able to contact you again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(block ? 'Block' : 'Unblock'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _loadingAction = true);
    try {
      final response = await _api.toggleBlock(
        matriId: widget.matriId,
        block: block,
      );
      if (!mounted) return;
      setState(() => _blocked = block);
      _showMessage(response['message']?.toString() ?? 'Updated.');
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _loadingAction = false);
    }
  }

  Future<void> _reportProfile() async {
    const reportIssues = [
      'Spam or misleading content',
      'Inappropriate behavior',
      'Harassment or abuse',
      'Fake profile',
      'Offensive content',
      'Other',
    ];
    final issueController = TextEditingController();
    final commentsController = TextEditingController();
    String? selectedIssue;
    final result = await showDialog<(String, String)?>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Report profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedIssue,
                items: reportIssues
                    .map(
                      (issue) =>
                          DropdownMenuItem(value: issue, child: Text(issue)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => selectedIssue = value),
                decoration: const InputDecoration(labelText: 'Issue'),
              ),
              TextField(
                controller: commentsController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Details'),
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
                selectedIssue ?? '',
                commentsController.text.trim(),
              )),
              child: const Text('Submit report'),
            ),
          ],
        ),
      ),
    );
    issueController.dispose();
    commentsController.dispose();
    if (result == null || result.$1.isEmpty || result.$2.isEmpty) return;
    setState(() => _loadingAction = true);
    try {
      final response = await _api.reportProfile(
        matriId: widget.matriId,
        issue: result.$1,
        comments: result.$2,
      );
      if (mounted) {
        _showMessage(response['message']?.toString() ?? 'Report sent.');
      }
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _loadingAction = false);
    }
  }

  Future<void> _addTrackingItem(String type) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Add ${type == 'notes'
              ? 'note'
              : type == 'redflags'
              ? 'red flag'
              : 'green flag'}',
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 500,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(labelText: 'Details'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty) return;
    final items = switch (type) {
      'redflags' => _redFlags,
      'greenflags' => _greenFlags,
      _ => _notes,
    };
    if (items.length >= 10) {
      _showMessage('You can add up to 10 items.');
      return;
    }
    try {
      if (type == 'notes') {
        await _api.addNote(matriId: widget.matriId, comments: result);
      } else {
        await _api.addFlag(
          type: type,
          matriId: widget.matriId,
          comments: result,
        );
      }
      await _load();
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    }
  }

  Future<void> _deleteTrackingItem(
    String type,
    Map<String, dynamic> item,
  ) async {
    final id = _firstText(item, const [
      'id',
      'redflag_id',
      'greenflag_id',
      'note_id',
    ]);
    if (id == null) return;
    try {
      if (type == 'notes') {
        await _api.deleteNote(id);
      } else {
        await _api.deleteFlag(type, id);
      }
      await _load();
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _shareProfile() async {
    final location = _location.isEmpty ? '' : '\nLocation: $_location';
    await SharePlus.instance.share(
      ShareParams(
        text: '$_name on TrueNikaah\nMatri ID: ${widget.matriId}$location',
      ),
    );
  }

  Future<void> _shareBiodata() async {
    setState(() {
      _loadingBiodata = true;
      _biodataActionError = null;
    });
    try {
      final bytes = await _api.fetchBiodataFile(widget.matriId);
      final extension = _biodataExtension ?? '';
      final fileName = 'biodata-${widget.matriId}$extension';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              name: fileName,
              mimeType: extension.toLowerCase() == '.pdf'
                  ? 'application/pdf'
                  : 'application/octet-stream',
            ),
          ],
          fileNameOverrides: [fileName],
          downloadFallbackEnabled: true,
        ),
      );
    } on MemberProfileApiException catch (error) {
      if (mounted) {
        setState(() {
          if (error.statusCode == 401 || error.statusCode == 403) {
            _biodataState = 'forbidden';
          }
          _biodataActionError = error.message;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _biodataActionError = error.toString());
    } finally {
      if (mounted) setState(() => _loadingBiodata = false);
    }
  }

  bool _verified(dynamic value) =>
      value == true || value?.toString() == '1' || value?.toString() == 'true';

  List<MapEntry<String, String>> _fields(
    List<(String, List<String>)> definitions,
  ) {
    return definitions
        .map((definition) {
          final value = _communityFieldValue(definition.$1, definition.$2);
          return value == null || value.toLowerCase() == 'na'
              ? null
              : MapEntry(definition.$1, value);
        })
        .whereType<MapEntry<String, String>>()
        .toList();
  }

  Widget _section(String title, List<MapEntry<String, String>> fields) {
    if (fields.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isDark ? const Color(0xff111827) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.white12 : const Color(0xffF1DDEA),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...fields.map(
              (field) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        field.key,
                        style: TextStyle(
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: Text(
                        field.value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _privateSection(String title, String key) {
    if (_isSectionVisible(key)) return const SizedBox.shrink();
    final visibility = _details['visibility'];
    final section = visibility is Map ? visibility[key] : null;
    final state = section is Map ? section : const <String, dynamic>{};
    final requestKey = '${key}_show';
    final status = state['requestStatus']?.toString() ?? 'none';
    final pending = status == 'pending';
    final requesting = _requestingSection == requestKey;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Icon(Icons.lock_outline_rounded, color: _primary, size: 28),
            const SizedBox(height: 8),
            Text(
              '$title is private',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: pending || requesting
                  ? null
                  : () => _requestAccess(requestKey),
              icon: Icon(pending ? Icons.schedule : Icons.send_outlined),
              label: Text(pending ? 'Request pending' : 'Request access'),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSectionVisible(String key) {
    final visibility = _details['visibility'];
    final section = visibility is Map ? visibility[key] : null;
    if (section is! Map || !section.containsKey('visible')) return false;
    return _truth(section['visible']);
  }

  Widget _photoGallery() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!_canViewPhotos) {
      final pending = _photoRequestStatus == 'pending';
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff1F2937) : const Color(0xffFCE7F3),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded, size: 34, color: _primary),
              const SizedBox(height: 8),
              Text(pending ? 'Photo access requested' : 'Photos are private'),
              if (!pending) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _requestingSection == 'photo_show'
                      ? null
                      : () => _requestAccess('photo_show'),
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Request access'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    if (_photos.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff1F2937) : const Color(0xffFCE7F3),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Center(
          child: Icon(Icons.person_outline_rounded, size: 76, color: _primary),
        ),
      );
    }
    return SizedBox(
      height: 340,
      child: PageView.builder(
        itemCount: _photos.length,
        itemBuilder: (context, index) => ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: _MemberPhoto(url: _photos[index]),
        ),
      ),
    );
  }

  Widget _biodataSection() {
    final (message, icon) = switch (_biodataState) {
      'checking' => ('Checking availability...', Icons.hourglass_empty_rounded),
      'available' => (
        'Uploaded document${_biodataExtension == null ? '' : ' · ${_biodataExtension!.replaceFirst('.', '').toUpperCase()}'}',
        Icons.description_outlined,
      ),
      'none' => ('No biodata has been uploaded.', Icons.description_outlined),
      'forbidden' => (
        'Contact access is required to view this file.',
        Icons.lock_outline_rounded,
      ),
      _ => (
        'Biodata availability could not be checked.',
        Icons.error_outline_rounded,
      ),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _primary),
                const SizedBox(width: 10),
                const Text(
                  'Biodata',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(message),
            if (_biodataState == 'available') ...[
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _loadingBiodata ? null : _shareBiodata,
                icon: const Icon(Icons.download_outlined),
                label: Text(
                  _loadingBiodata ? 'Loading file...' : 'Open or save',
                ),
              ),
            ],
            if (_biodataState == 'error')
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Check again'),
              ),
            if (_biodataActionError != null) ...[
              const SizedBox(height: 6),
              Text(
                _biodataActionError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _isShown(dynamic value) =>
      _truth(value) || value?.toString().toLowerCase() == 'show';

  Widget _contactSection() {
    final showPhone = _isShown(_info['showContact'] ?? _info['show_contact']);
    final showEmail = _isShown(_info['showEmail'] ?? _info['show_email']);
    final phone = showPhone
        ? _firstText(_info, const ['contact_no', 'mobile', 'phone'])
        : null;
    final email = showEmail
        ? _firstText(_info, const ['email_id', 'email'])
        : null;
    final pending = _contactRequestStatus.toLowerCase() == 'pending';
    final showRequest = phone == null && email == null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact details',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            if (phone != null) ...[
              const SizedBox(height: 10),
              _headlineRow(Icons.phone_outlined, phone),
            ],
            if (email != null) ...[
              const SizedBox(height: 8),
              _headlineRow(Icons.email_outlined, email),
            ],
            if (showRequest) ...[
              const SizedBox(height: 6),
              Text(
                pending
                    ? 'Your request is waiting for this member.'
                    : _contactPermissionRequired
                    ? 'This member must approve your request before their contact details are shown.'
                    : 'Contact details are private until access is granted.',
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: pending || _loadingAction ? null : _requestContact,
                icon: Icon(pending ? Icons.schedule : Icons.lock_open_outlined),
                label: Text(
                  _loadingAction
                      ? 'Submitting...'
                      : pending
                      ? 'Request pending'
                      : _contactPermissionRequired
                      ? 'Request phone number'
                      : 'View contact details',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _trustScoreCard() {
    final emailVerified = _verified(_trust['emailVerified']);
    final phoneVerified = _verified(_trust['phoneVerified']);
    final score = emailVerified && phoneVerified ? 100 : 60;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Profile score',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  '$score%',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: _primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: score / 100, color: _primary),
            const SizedBox(height: 8),
            Text(
              'Phone ${phoneVerified ? 'verified' : 'not verified'} · '
              'Email ${emailVerified ? 'verified' : 'not verified'}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _memberActions() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      FilledButton.icon(
        onPressed: _loadingAction || _interestSent
            ? null
            : _chooseInterestMessage,
        icon: Icon(
          _interestSent ? Icons.check_circle_outline : Icons.favorite_border,
        ),
        label: Text(_interestSent ? 'Interest sent' : 'Send interest'),
      ),
      OutlinedButton.icon(
        onPressed: _loadingAction ? null : _toggleShortlist,
        icon: Icon(_shortlisted ? Icons.bookmark : Icons.bookmark_add_outlined),
        label: Text(_shortlisted ? 'Shortlisted' : 'Shortlist'),
      ),
      OutlinedButton.icon(
        onPressed: _openChat,
        icon: const Icon(Icons.chat_bubble_outline),
        label: const Text('Message'),
      ),
      PopupMenuButton<String>(
        tooltip: 'More profile actions',
        onSelected: (value) =>
            value == 'block' ? _toggleBlock() : _reportProfile(),
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'block',
            child: Text(_blocked ? 'Unblock profile' : 'Block profile'),
          ),
          const PopupMenuItem(value: 'report', child: Text('Report profile')),
        ],
        child: const SizedBox(
          height: 40,
          width: 44,
          child: Icon(Icons.more_horiz_rounded),
        ),
      ),
      IconButton(
        tooltip: 'Share profile',
        onPressed: _shareProfile,
        icon: const Icon(Icons.share_outlined),
      ),
    ],
  );

  Widget _trackingSection(
    String title,
    String type,
    List<Map<String, dynamic>> items,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  type == 'notes'
                      ? Icons.sticky_note_2_outlined
                      : Icons.flag_outlined,
                  color: color,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$title (${items.length}/10)',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Add $title',
                  onPressed: items.length >= 10
                      ? null
                      : () => _addTrackingItem(type),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Nothing added yet.'),
                ),
              )
            else
              ...items.map((item) {
                final text =
                    _firstText(item, const [
                      'comments',
                      'comment',
                      'note',
                      'description',
                      'flag',
                    ]) ??
                    '';
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(text),
                  trailing: IconButton(
                    tooltip: 'Delete',
                    onPressed: () => _deleteTrackingItem(type, item),
                    icon: const Icon(Icons.delete_outline, size: 20),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _verificationSection() {
    final levels = _verification['levels'];
    final current =
        _firstText(_verification, const ['currentLevel', 'current_level']) ??
        '0';
    final maximum =
        _firstText(_verification, const ['maxLevel', 'max_level']) ?? '0';
    if (_verification.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Verification · Level $current of $maximum',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            if (levels is List)
              ...levels.map((level) {
                if (level is! Map) return const SizedBox.shrink();
                final value = Map<String, dynamic>.from(level);
                final label =
                    _firstText(value, const [
                      'name',
                      'label',
                      'title',
                      'level',
                    ]) ??
                    'Verification';
                final done =
                    _truth(
                      value['verified'] ??
                          value['completed'] ??
                          value['isComplete'],
                    ) ||
                    value['status']?.toString() == 'verified';
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    done ? Icons.verified : Icons.radio_button_unchecked,
                    color: done ? Colors.green : Colors.black38,
                  ),
                  title: Text(label),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _brokerSection() {
    if (!_truth(_broker['managedByBroker'])) return const SizedBox.shrink();
    final broker = _broker['broker'] is Map
        ? Map<String, dynamic>.from(_broker['broker'] as Map)
        : _broker;
    final name = _firstText(broker, const ['name', 'full_name', 'broker_name']);
    final phone = _firstText(broker, const ['phone', 'contact_no', 'mobile']);
    final email = _firstText(broker, const ['email', 'email_id']);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Managed by a broker',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            if (name != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.support_agent),
                title: Text(name),
              ),
            if (phone != null) _headlineRow(Icons.phone_outlined, phone),
            if (email != null) _headlineRow(Icons.email_outlined, email),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final age = _value(const ['age']);
    final profession = _value(const [
      'occupation',
      'occupation_name',
      'profession',
    ]);
    final phoneVerified = _verified(_trust['phoneVerified']);
    final emailVerified = _verified(_trust['emailVerified']);
    final dowryNote = _value(const ['dowry_note']);
    final dowry = _value(const ['dowry'])?.toLowerCase();

    return Scaffold(
      backgroundColor: theme.brightness == Brightness.dark
          ? const Color(0xff0B1220)
          : const Color(0xffFFF8FB),
      appBar: AppBar(
        title: const Text('Member profile'),
        backgroundColor: Colors.transparent,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  if (_error != null) ...[
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.info_outline,
                          color: _primary,
                        ),
                        title: Text(_error!),
                        trailing: IconButton(
                          onPressed: _load,
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Retry',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _photoGallery(),
                  const SizedBox(height: 14),
                  Card(
                    margin: EdgeInsets.zero,
                    color: theme.brightness == Brightness.dark
                        ? const Color(0xff111827)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: theme.brightness == Brightness.dark
                            ? Colors.white12
                            : const Color(0xffF1DDEA),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            age == null ? _name : '$_name, $age',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _value(const ['matri_id', 'matriId']) ??
                                widget.matriId,
                            style: const TextStyle(color: Colors.black54),
                          ),
                          if (_location.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _headlineRow(Icons.location_on_outlined, _location),
                          ],
                          if (profession != null) ...[
                            const SizedBox(height: 6),
                            _headlineRow(
                              Icons.work_outline_rounded,
                              profession,
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _trustChip('Phone', phoneVerified),
                              _trustChip('Email', emailVerified),
                              if (_value(const ['is_mobile_verified']) != null)
                                _trustChip(
                                  'Mobile',
                                  _verified(
                                    _value(const ['is_mobile_verified']),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _memberActions(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _trustScoreCard(),
                  _contactSection(),
                  _brokerSection(),
                  _verificationSection(),
                  _section('Profile status', [
                    if (_firstText(_status, const ['marital_status'])
                        case final value?)
                      MapEntry('Marital status', value),
                    if (_firstText(_status, const ['profile_created_by'])
                        case final value?)
                      MapEntry('Profile created by', value),
                  ]),
                  if (dowry == 'pledged' && dowryNote != null)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(
                          Icons.volunteer_activism,
                          color: _primary,
                        ),
                        title: const Text('No dowry pledge'),
                        subtitle: Text(dowryNote),
                      ),
                    ),
                  _biodataSection(),
                  _section(
                    'Basic details',
                    _fields(const [
                      ('Education', ['highest_education', 'education']),
                      ('Profession', ['occupation', 'occupation_name']),
                      ('Annual income', ['annual_income']),
                      ('Marital status', ['marital_status', 'marrital_status']),
                      ('Height', ['height', 'height_name']),
                      ('Weight', ['weight']),
                      ('Body type', ['bodytype', 'body_type']),
                      ('Complexion', ['complexion']),
                      (
                        'Physical status',
                        ['physicalStatus', 'physical_status'],
                      ),
                    ]),
                  ),
                  _section(
                    'About',
                    _fields(const [
                      ('About me', ['about_me', 'aboutMe']),
                    ]),
                  ),
                  _section(
                    'Location',
                    _fields(const [
                      ('Country', ['country', 'country_name']),
                      ('State', ['state', 'state_name']),
                      ('City', ['city', 'city_name']),
                    ]),
                  ),
                  _privateSection('Community', 'community'),
                  if (_isSectionVisible('community'))
                    _section(
                      'Community',
                      _fields(const [
                        ('Religion', ['religion_name', 'religion']),
                        ('Caste', ['caste_name', 'caste']),
                        ('Sub-caste', ['subcaste', 'sub_caste']),
                        (
                          'Mother tongue',
                          ['mother_tongue_name', 'mother_tongue'],
                        ),
                        ('Hijabi', ['hijabi']),
                        ('Hafiz', ['hafiz']),
                        ('Memorized', ['memorized']),
                        ('Namaz', ['namaz']),
                        ('Hajj', ['hajj']),
                        ('Umrah', ['umrah']),
                        ('Fasting', ['fasting']),
                        ('Zakath', ['zakath']),
                        ('Manglik', ['manglik']),
                        ('Have dosh', ['have_dosh']),
                        ('Dosh type', ['dosh_type']),
                        ('Moonsign', ['moonsign']),
                        ('Star', ['star']),
                        ('Birth time', ['birth_time']),
                        ('Birth place', ['birth_place']),
                      ]),
                    ),
                  _privateSection('Lifestyle', 'lifestyle'),
                  if (_isSectionVisible('lifestyle'))
                    _section(
                      'Lifestyle',
                      _fields(const [
                        ('Dietary habits', ['diet_Habits', 'diet_habits']),
                        ('Smoking habits', ['smoke_habits', 'smoking_habits']),
                        (
                          'Drinking habits',
                          ['drinking_habits', 'drink_habits'],
                        ),
                      ]),
                    ),
                  _privateSection('Family', 'family'),
                  if (_isSectionVisible('family'))
                    _section(
                      'Family',
                      _fields(const [
                        ('Family type', ['family_type']),
                        ('Family status', ['family_status']),
                        ('Family values', ['family_value']),
                        ("Father's occupation", ['father_occupation']),
                        ("Mother's occupation", ['mother_occupation']),
                      ]),
                    ),
                  _section('Partner preferences', _preferenceFields()),
                  _trackingSection(
                    'Red flags',
                    'redflags',
                    _redFlags,
                    Colors.red,
                  ),
                  _trackingSection(
                    'Green flags',
                    'greenflags',
                    _greenFlags,
                    Colors.green,
                  ),
                  _trackingSection('Private notes', 'notes', _notes, _primary),
                ],
              ),
            ),
    );
  }

  List<MapEntry<String, String>> _preferenceFields() {
    final preferenceFields = <MapEntry<String, String>>[];
    final ageFrom = _firstText(_preferences, const ['age']);
    final ageTo = _firstText(_preferences, const ['toAge']);
    if (ageFrom != null) {
      preferenceFields.add(
        MapEntry(
          'Age range',
          ageTo == null ? '$ageFrom+' : '$ageFrom - $ageTo',
        ),
      );
    }
    final heightFrom = _firstText(_preferences, const ['heightName']);
    final heightTo = _firstText(_preferences, const ['toHeightName']);
    if (heightFrom != null) {
      preferenceFields.add(
        MapEntry(
          'Height range',
          heightTo == null ? heightFrom : '$heightFrom - $heightTo',
        ),
      );
    }
    final definitions = <(String, List<String>)>[
      ('Marital status', ['maritalStatus']),
      ('Physical status', ['physicalStatus']),
      ('Education', ['educationNames', 'education']),
      ('Occupation', ['occupationNames', 'occupation']),
      ('Employed in', ['employedIn']),
      ('Annual income', ['annualIncome']),
      ('Income currency', ['incomeCurrency']),
      ('Country', ['countryNames', 'country']),
      ('State', ['stateNames', 'state']),
      ('City', ['cityNames', 'city']),
      ('Birth place', ['birthPlace']),
      ('Religion', ['religionNames', 'religion']),
      ('Caste', ['casteNames', 'caste']),
      ('Mother tongue', ['motherTongueNames', 'motherTongue']),
      ('Eating habits', ['eatingHabits']),
      ('Smoking habits', ['smokingHabits']),
      ('Drinking habits', ['drinkHabits']),
      ('Expectations', ['expectations']),
    ];
    for (final definition in definitions) {
      final value = _firstText(_preferences, definition.$2);
      if (value != null && value.toLowerCase() != 'na') {
        preferenceFields.add(MapEntry(definition.$1, value));
      }
    }
    if (preferenceFields.isEmpty) {
      return const [MapEntry('Preferences', 'Not added yet')];
    }
    return preferenceFields;
  }

  Widget _headlineRow(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: _primary),
      const SizedBox(width: 7),
      Expanded(child: Text(text)),
    ],
  );

  Widget _trustChip(String label, bool verified) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: verified ? const Color(0xffECFDF5) : const Color(0xffF3F4F6),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          verified ? Icons.verified_rounded : Icons.info_outline_rounded,
          size: 15,
          color: verified ? const Color(0xff047857) : Colors.black45,
        ),
        const SizedBox(width: 5),
        Text('$label ${verified ? 'verified' : 'not verified'}'),
      ],
    ),
  );
}

class _MemberPhoto extends StatelessWidget {
  const _MemberPhoto({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final parsed = Uri.tryParse(url);
    final alternate = parsed != null && parsed.hasScheme
        ? '${AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}${parsed.path}'
        : url;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Image.network(
        alternate,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xffFCE7F3),
          child: const Center(
            child: Icon(
              Icons.person_outline_rounded,
              size: 76,
              color: Color(0xffE91E63),
            ),
          ),
        ),
      ),
    );
  }
}
