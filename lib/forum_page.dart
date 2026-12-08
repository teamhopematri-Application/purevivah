import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';
import 'auth_service.dart';
import 'community_page.dart';
import 'messaging_page.dart';
import 'notifications_page.dart';
import 'widgets/bottom_nav_bar.dart';

const Color kForumPrimary = Color(0xffE91E63);
const Color kForumBackground = Color(0xffFFF8FB);
const Color kForumCardBorder = Color(0xffECE9F3);
const Color kForumTextDark = Color(0xff111827);
const Color kForumTextMuted = Color(0xff6B7280);

class ForumPage extends StatefulWidget {
  final int? initialCommunityId;

  const ForumPage({super.key, this.initialCommunityId});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final AuthService _authService = AuthService();

  bool _loadingCommunities = true;
  bool _loadingThreads = false;
  bool _joining = false;
  bool _creatingThread = false;
  bool _showFilters = false;
  bool _notMember = false;
  bool _joinPending = false;

  String _error = '';
  String _joinError = '';
  String _postError = '';

  List<Map<String, dynamic>> _communities = [];
  List<Map<String, dynamic>> _threads = [];
  Map<String, dynamic>? _selectedCommunity;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _minScoreController = TextEditingController(
    text: '0',
  );
  final TextEditingController _minRepliesController = TextEditingController(
    text: '0',
  );
  final TextEditingController _reportDetailsController =
      TextEditingController();
  XFile? _threadImage;

  String _sort = 'newest';
  String _imageFilter = 'all';
  String _timeFilter = 'all';
  int _minScore = 0;
  int _minReplies = 0;
  bool _filtersApplied = false;

  final Map<int, bool> _commentsOpen = {};
  final Map<int, bool> _commentsLoading = {};
  final Map<int, String> _commentsError = {};
  final Map<int, String> _commentPostError = {};
  final Map<int, List<Map<String, dynamic>>> _comments = {};
  final Map<int, int?> _replyTargets = {};
  final Map<int, bool> _reportOpen = {};
  final Map<int, bool> _reportSubmitting = {};
  final Map<int, String> _reportReason = {};
  final Map<int, String> _reportSuccess = {};
  final Map<int, String> _reportError = {};
  final Map<int, bool> _shareOpen = {};
  final Map<int, bool> _copiedLink = {};

  @override
  void initState() {
    super.initState();
    _loadCommunities();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _commentController.dispose();
    _minScoreController.dispose();
    _minRepliesController.dispose();
    _reportDetailsController.dispose();
    super.dispose();
  }

  Future<String?> _token() => _authService.getToken();

  String _apiUrl(String path) => '${AppConfig.apiBaseUrl}$path';

  String _displayName() {
    final me = _selectedCommunity?['name']?.toString().trim() ?? '';
    return me.isEmpty ? 'Forums' : me;
  }

  int _scoreOf(Map<String, dynamic> thread) {
    final like = int.tryParse(thread['like_count']?.toString() ?? '0') ?? 0;
    final dislike =
        int.tryParse(thread['dislike_count']?.toString() ?? '0') ?? 0;
    return like - dislike;
  }

  String _threadUrl(int threadId) {
    final apiUri = Uri.parse(AppConfig.apiBaseUrl);
    final siteHost = apiUri.host.startsWith('api.')
        ? apiUri.host.substring(4)
        : apiUri.host;
    return apiUri
        .replace(
          host: siteHost,
          path: '/forum',
          queryParameters: {'thread': threadId.toString()},
        )
        .toString();
  }

  String _fmtDate(String raw) {
    try {
      return DateTime.parse(raw).toLocal().toString().split('.').first;
    } catch (_) {
      return raw;
    }
  }

  void _openCommunityPage() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CommunityPage()));
  }

  Future<void> _loadCommunities() async {
    setState(() {
      _loadingCommunities = true;
      _error = '';
    });

    try {
      final res = await http.get(
        Uri.parse(_apiUrl('/api/forum/communities')),
        headers: {'Authorization': 'Bearer ${await _token() ?? ''}'},
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;

      if (res.statusCode == 200 &&
          body?['success'] == true &&
          body?['communities'] is List) {
        final communities = List<Map<String, dynamic>>.from(
          body!['communities'] as List,
        );
        setState(() {
          _communities = communities;
          if (_selectedCommunity == null) {
            if (widget.initialCommunityId != null) {
              final match = communities
                  .where(
                    (community) =>
                        community['id'].toString() ==
                        widget.initialCommunityId.toString(),
                  )
                  .toList();
              _selectedCommunity = match.isNotEmpty
                  ? match.first
                  : (communities.isNotEmpty ? communities.first : null);
            } else {
              _selectedCommunity = communities.isNotEmpty
                  ? communities.first
                  : null;
            }
          }
        });
        await _loadThreads();
      } else {
        setState(() {
          _error = (body?['message'] ?? 'Failed to load forums').toString();
          _communities = [];
          _selectedCommunity = null;
        });
      }
    } catch (_) {
      setState(() {
        _error = 'Failed to load forums';
        _communities = [];
        _selectedCommunity = null;
      });
    } finally {
      if (mounted) {
        setState(() => _loadingCommunities = false);
      }
    }
  }

  Future<void> _loadThreads() async {
    final selected = _selectedCommunity;
    if (selected == null) {
      setState(() {
        _threads = [];
        _loadingThreads = false;
        _notMember = false;
      });
      return;
    }

    setState(() {
      _loadingThreads = true;
      _notMember = false;
      _joinError = '';
      _postError = '';
    });

    try {
      final res = await http.get(
        Uri.parse(_apiUrl('/api/forum/threads?community_id=${selected['id']}')),
        headers: {'Authorization': 'Bearer ${await _token() ?? ''}'},
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;

      if (res.statusCode == 403 &&
          (body?['message']?.toString().toLowerCase().contains(
                'not a member',
              ) ??
              false)) {
        setState(() {
          _notMember = true;
          _threads = [];
        });
        return;
      }

      if (res.statusCode == 200 &&
          body?['success'] == true &&
          body?['threads'] is List) {
        setState(
          () => _threads = List<Map<String, dynamic>>.from(
            body!['threads'] as List,
          ),
        );
      } else {
        setState(() {
          _threads = [];
          _error = (body?['message'] ?? 'Failed to load posts').toString();
        });
      }
    } catch (_) {
      setState(() {
        _threads = [];
        _error = 'Failed to load posts';
      });
    } finally {
      if (mounted) {
        setState(() => _loadingThreads = false);
      }
    }
  }

  Future<void> _joinCommunity() async {
    final selected = _selectedCommunity;
    if (selected == null) return;

    setState(() {
      _joining = true;
      _joinError = '';
    });

    try {
      final res = await http.post(
        Uri.parse(_apiUrl('/api/forum/join')),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${await _token() ?? ''}',
        },
        body: jsonEncode({'community_id': selected['id']}),
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      if (res.statusCode == 200 && body?['success'] == true) {
        if (body?['status']?.toString() == 'pending') {
          setState(() {
            _joinPending = true;
            _notMember = true;
            _joinError = 'Join request submitted. Waiting for approval.';
          });
          return;
        }
        setState(() => _joinPending = false);
        await _loadThreads();
      } else {
        setState(
          () => _joinError = (body?['message'] ?? 'Unable to join').toString(),
        );
      }
    } catch (_) {
      setState(() => _joinError = 'Unable to join');
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _createThread() async {
    final selected = _selectedCommunity;
    if (selected == null) return;
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) {
      setState(() => _postError = 'Title and content are required');
      return;
    }

    setState(() {
      _creatingThread = true;
      _postError = '';
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(_apiUrl('/api/forum/threads')),
      );
      request.headers['Authorization'] = 'Bearer ${await _token() ?? ''}';
      request.fields['community_id'] = selected['id'].toString();
      request.fields['title'] = title;
      request.fields['content'] = content;
      final image = _threadImage;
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
        _titleController.clear();
        _contentController.clear();
        _threadImage = null;
        if (mounted) {
          Navigator.of(context).maybePop();
        }
        await _loadThreads();
      } else {
        setState(
          () => _postError = (body?['message'] ?? 'Failed to create post')
              .toString(),
        );
      }
    } catch (_) {
      setState(() => _postError = 'Failed to create post');
    } finally {
      if (mounted) setState(() => _creatingThread = false);
    }
  }

  Future<void> _pickThreadImage() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null || !mounted) return;
      if (await image.length() > 10 * 1024 * 1024) {
        setState(() => _postError = 'Image must be 10 MB or smaller');
        return;
      }
      setState(() {
        _threadImage = image;
        _postError = '';
      });
    } catch (_) {
      if (mounted) setState(() => _postError = 'Unable to select image');
    }
  }

  Future<void> _toggleLike(int threadId, bool liked) async {
    try {
      await http.post(
        Uri.parse(_apiUrl('/api/forum/threads/$threadId/like')),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${await _token() ?? ''}',
        },
        body: jsonEncode({'liked': liked}),
      );
      await _loadThreads();
    } catch (_) {}
  }

  Future<void> _loadComments(int threadId) async {
    setState(() {
      _commentsLoading[threadId] = true;
      _commentsError[threadId] = '';
    });

    try {
      final res = await http.get(
        Uri.parse(_apiUrl('/api/forum/threads/$threadId/comments')),
        headers: {'Authorization': 'Bearer ${await _token() ?? ''}'},
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      if (res.statusCode == 200 &&
          body?['success'] == true &&
          body?['comments'] is List) {
        setState(() {
          _comments[threadId] = List<Map<String, dynamic>>.from(
            body!['comments'] as List,
          );
        });
      } else {
        setState(() => _commentsError[threadId] = 'Failed to load replies');
      }
    } catch (_) {
      setState(() => _commentsError[threadId] = 'Failed to load replies');
    } finally {
      if (mounted) setState(() => _commentsLoading[threadId] = false);
    }
  }

  Future<void> _postComment(int threadId) async {
    final draft = _commentController.text.trim();
    if (draft.isEmpty) return;
    final parentCommentId = _replyTargets[threadId];
    setState(() => _commentPostError[threadId] = '');

    try {
      final response = await http.post(
        Uri.parse(_apiUrl('/api/forum/threads/$threadId/comment')),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${await _token() ?? ''}',
        },
        body: jsonEncode({
          'comment': draft,
          'parent_comment_id': parentCommentId,
        }),
      );
      final body = jsonDecode(response.body) as Map<String, dynamic>?;
      if (response.statusCode != 200 || body?['success'] != true) {
        if (mounted) {
          setState(
            () => _commentPostError[threadId] =
                (body?['message'] ?? 'Failed to send reply').toString(),
          );
        }
        return;
      }
      setState(() {
        _commentController.clear();
        _replyTargets[threadId] = null;
      });
      await _loadComments(threadId);
      await _loadThreads();
    } catch (_) {
      if (mounted) {
        setState(() => _commentPostError[threadId] = 'Failed to send reply');
      }
    }
  }

  List<Map<String, dynamic>> _commentTreeFor(int threadId) {
    final comments = _comments[threadId] ?? const [];
    final nodes = <int, Map<String, dynamic>>{};
    for (final comment in comments) {
      final id = int.tryParse(comment['id']?.toString() ?? '');
      if (id != null) {
        nodes[id] = {...comment, '_children': <Map<String, dynamic>>[]};
      }
    }

    final roots = <Map<String, dynamic>>[];
    for (final comment in comments) {
      final id = int.tryParse(comment['id']?.toString() ?? '');
      final node = id == null ? null : nodes[id];
      if (node == null) continue;
      final parentId =
          int.tryParse(comment['parent_comment_id']?.toString() ?? '') ?? 0;
      final parent = nodes[parentId];
      if (parentId != 0 && parent != null && parentId != id) {
        (parent['_children'] as List<Map<String, dynamic>>).add(node);
      } else {
        roots.add(node);
      }
    }
    return roots;
  }

  String _commentAuthor(int threadId, int commentId) {
    for (final comment in _comments[threadId] ?? const []) {
      if (int.tryParse(comment['id']?.toString() ?? '') == commentId) {
        return comment['author_name']?.toString() ?? 'member';
      }
    }
    return 'member';
  }

  Widget _buildCommentNode(
    Map<String, dynamic> comment,
    int threadId,
    int depth,
    StateSetter setSheetState,
  ) {
    final commentId = int.tryParse(comment['id']?.toString() ?? '') ?? 0;
    final children =
        comment['_children'] as List<Map<String, dynamic>>? ?? const [];
    final indent = (depth.clamp(0, 5) * 14).toDouble();
    return Padding(
      padding: EdgeInsets.only(left: indent, bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xffFAFAFB),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kForumCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    comment['author_name']?.toString() ?? 'Anonymous',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton.icon(
                  onPressed: commentId == 0
                      ? null
                      : () => setSheetState(
                          () => _replyTargets[threadId] = commentId,
                        ),
                  icon: const Icon(Icons.reply_rounded, size: 16),
                  label: const Text('Reply'),
                ),
              ],
            ),
            Text(comment['comment']?.toString() ?? ''),
            const SizedBox(height: 6),
            Text(
              _fmtDate(comment['created_at']?.toString() ?? ''),
              style: const TextStyle(fontSize: 11, color: kForumTextMuted),
            ),
            if (children.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...children.map(
                (child) => _buildCommentNode(
                  child,
                  threadId,
                  depth + 1,
                  setSheetState,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _submitReport(int threadId) async {
    final reason = (_reportReason[threadId] ?? '').trim();
    final details = _reportDetailsController.text.trim();
    if (reason.isEmpty) {
      setState(() => _reportError[threadId] = 'Please select a reason');
      return;
    }

    setState(() {
      _reportSubmitting[threadId] = true;
      _reportError[threadId] = '';
    });

    try {
      final res = await http.post(
        Uri.parse(_apiUrl('/api/forum/threads/$threadId/report')),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${await _token() ?? ''}',
        },
        body: jsonEncode({'reason': reason, 'details': details}),
      );
      final body = jsonDecode(res.body) as Map<String, dynamic>?;
      if (res.statusCode == 200 && body?['success'] == true) {
        setState(() {
          _reportSuccess[threadId] = 'Reported';
          _reportOpen[threadId] = false;
        });
      } else {
        setState(
          () => _reportError[threadId] =
              (body?['message'] ?? 'Failed to submit report').toString(),
        );
      }
    } catch (_) {
      setState(() => _reportError[threadId] = 'Failed to submit report');
    } finally {
      if (mounted) setState(() => _reportSubmitting[threadId] = false);
    }
  }

  Future<void> _shareThread(Map<String, dynamic> thread) async {
    final threadId = int.tryParse(thread['id']?.toString() ?? '') ?? 0;
    final title = thread['title']?.toString() ?? 'Forum post';
    final url = _threadUrl(threadId);
    try {
      await SharePlus.instance.share(ShareParams(text: '$title\n$url'));
    } catch (_) {
      setState(() => _shareOpen[threadId] = !(_shareOpen[threadId] ?? false));
    }
  }

  Future<void> _shareOnWhatsApp(Map<String, dynamic> thread) async {
    final threadId = int.tryParse(thread['id']?.toString() ?? '') ?? 0;
    final title = thread['title']?.toString().trim() ?? 'Forum post';
    final text = '$title\n${_threadUrl(threadId)}';
    final url = Uri.https('wa.me', '/', {'text': text});
    try {
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      await SharePlus.instance.share(ShareParams(text: text));
    }
  }

  Future<void> _copyLink(int threadId) async {
    final url = _threadUrl(threadId);
    await Clipboard.setData(ClipboardData(text: url));
    setState(() => _copiedLink[threadId] = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _copiedLink[threadId] = false);
    });
  }

  List<Map<String, dynamic>> get _filteredThreads {
    final query = _searchController.text.trim().toLowerCase();
    final now = DateTime.now();
    return _threads.where((thread) {
      final title = thread['title']?.toString().toLowerCase() ?? '';
      final content = thread['content']?.toString().toLowerCase() ?? '';
      final image = thread['image']?.toString().trim() ?? '';
      final score = _scoreOf(thread);
      final replies =
          int.tryParse(thread['comment_count']?.toString() ?? '0') ?? 0;
      final createdAt =
          DateTime.tryParse(thread['created_at']?.toString() ?? '') ?? now;
      final age = now.difference(createdAt);

      final queryOk =
          query.isEmpty || title.contains(query) || content.contains(query);
      final imageOk =
          _imageFilter == 'all' ||
          (_imageFilter == 'with' && image.isNotEmpty) ||
          (_imageFilter == 'without' && image.isEmpty);
      final scoreOk = score >= _minScore;
      final repliesOk = replies >= _minReplies;
      final timeOk = switch (_timeFilter) {
        '24h' => age.inHours <= 24,
        '7d' => age.inDays <= 7,
        '30d' => age.inDays <= 30,
        _ => true,
      };

      return queryOk && imageOk && scoreOk && repliesOk && timeOk;
    }).toList()..sort((a, b) {
      final aDate =
          DateTime.tryParse(a['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          DateTime.tryParse(b['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      if (_sort == 'oldest') return aDate.compareTo(bDate);
      if (_sort == 'trending') return _scoreOf(b).compareTo(_scoreOf(a));
      return bDate.compareTo(aDate);
    });
  }

  void _applyFilters() {
    setState(() {
      _minScore = int.tryParse(_minScoreController.text.trim()) ?? 0;
      _minReplies = int.tryParse(_minRepliesController.text.trim()) ?? 0;
      _filtersApplied =
          _searchController.text.trim().isNotEmpty ||
          _sort != 'newest' ||
          _imageFilter != 'all' ||
          _timeFilter != 'all' ||
          _minScore > 0 ||
          _minReplies > 0;
      _showFilters = false;
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _sort = 'newest';
      _imageFilter = 'all';
      _timeFilter = 'all';
      _minScoreController.text = '0';
      _minRepliesController.text = '0';
      _minScore = 0;
      _minReplies = 0;
      _filtersApplied = false;
    });
  }

  Widget _buildHero(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffE91E63), Color(0xffB4236C), Color(0xff7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: kForumPrimary.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.forum_outlined, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'Forums & Posts',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _loadThreads,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Explore posts, share ideas, and join conversations.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _selectedCommunity == null
                ? 'Pick a forum to see the latest discussions.'
                : 'Active forum: ${_selectedCommunity!['name'] ?? ''}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.90),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeroChip(
                label: '${_communities.length} forums',
                icon: Icons.groups_rounded,
              ),
              _HeroChip(
                label: '${_threads.length} posts',
                icon: Icons.description_outlined,
              ),
              _HeroChip(
                label: 'Dynamic API data',
                icon: Icons.cloud_sync_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: _openCommunityPage,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.30)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                icon: const Icon(Icons.people_alt_outlined, size: 16),
                label: const Text('My Communities'),
              ),
              ElevatedButton.icon(
                onPressed: _openCommunityPage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: kForumPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                icon: const Icon(Icons.explore_outlined, size: 16),
                label: const Text('All Communities'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : kForumCardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Forums',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: kForumTextDark,
                  ),
                ),
              ),
              Text(
                '${_communities.length} total',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: kForumTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showFilters = !_showFilters;
                    });
                  },
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: Text(_filtersApplied ? 'Filters on' : 'Filters'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: _clearFilters,
                child: const Text('Clear'),
              ),
            ],
          ),
          if (_showFilters) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search posts',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            _ForumFilterGroup(
              title: 'Sort',
              options: const ['newest', 'oldest', 'trending'],
              selected: _sort,
              labels: const {
                'newest': 'New',
                'oldest': 'Old',
                'trending': 'Hot',
              },
              onChanged: (value) => setState(() => _sort = value),
            ),
            const SizedBox(height: 10),
            _ForumFilterGroup(
              title: 'Time',
              options: const ['all', '24h', '7d', '30d'],
              selected: _timeFilter,
              labels: const {
                'all': 'All time',
                '24h': '24h',
                '7d': '7d',
                '30d': '30d',
              },
              onChanged: (value) => setState(() => _timeFilter = value),
            ),
            const SizedBox(height: 10),
            _ForumFilterGroup(
              title: 'Images',
              options: const ['all', 'with', 'without'],
              selected: _imageFilter,
              labels: const {
                'all': 'All',
                'with': 'With',
                'without': 'Without',
              },
              onChanged: (value) => setState(() => _imageFilter = value),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minScoreController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Min score'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _minRepliesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Min replies'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearFilters,
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          SizedBox(
            height: 430,
            child: _loadingCommunities
                ? const Center(child: CircularProgressIndicator())
                : _error.isNotEmpty
                ? Center(
                    child: Text(
                      _error,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: _communities.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final community = _communities[index];
                      final active =
                          _selectedCommunity?['id'] == community['id'];
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedCommunity = community;
                            _joinPending = false;
                          });
                          _loadThreads();
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xffFDF2F8)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: active
                                  ? const Color(0xffF9A8D4)
                                  : kForumCardBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xffE91E63),
                                      Color(0xff7C3AED),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.groups_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      community['name']?.toString() ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: kForumTextDark,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${community['member_count'] ?? 0} members',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: kForumTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (active)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: kForumPrimary,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'Active',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateThreadSheet() async {
    if (_selectedCommunity == null || _notMember) return;

    _titleController.clear();
    _contentController.clear();
    _threadImage = null;
    _postError = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'New Post',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _contentController,
                  minLines: 5,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    labelText: 'Write your post',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _creatingThread ? null : _pickThreadImage,
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(
                        _threadImage == null ? 'Add image' : 'Change image',
                      ),
                    ),
                    if (_threadImage case final image?)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Text(
                              image.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove image',
                            onPressed: _creatingThread
                                ? null
                                : () => setState(() => _threadImage = null),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                  ],
                ),
                if (_postError.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    _postError,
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
                        onPressed: _creatingThread
                            ? null
                            : () => Navigator.of(sheetContext).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _creatingThread ? null : _createThread,
                        child: _creatingThread
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Post'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCommentsSheet(Map<String, dynamic> thread) async {
    final threadId = int.tryParse(thread['id']?.toString() ?? '') ?? 0;
    _commentsOpen[threadId] = true;
    _commentController.clear();
    _replyTargets[threadId] = null;
    await _loadComments(threadId);
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final comments = _commentTreeFor(threadId);
            final replyTarget = _replyTargets[threadId];
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Container(
                height: MediaQuery.of(sheetContext).size.height * 0.85,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  thread['title']?.toString() ?? '',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${thread['comment_count'] ?? 0} replies',
                                  style: const TextStyle(
                                    color: kForumTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    if (_commentsLoading[threadId] == true)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      )
                    else if ((_commentsError[threadId] ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _commentsError[threadId]!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                          itemCount: comments.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            return _buildCommentNode(
                              comments[index],
                              threadId,
                              0,
                              setSheetState,
                            );
                          },
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      child: Column(
                        children: [
                          if ((_commentPostError[threadId] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _commentPostError[threadId]!,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          if (replyTarget != null)
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Replying to ${_commentAuthor(threadId, replyTarget)}',
                                    style: const TextStyle(
                                      color: kForumPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Cancel reply',
                                  onPressed: () => setSheetState(
                                    () => _replyTargets[threadId] = null,
                                  ),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              ],
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _commentController,
                                  decoration: InputDecoration(
                                    hintText: replyTarget == null
                                        ? 'Write a comment'
                                        : 'Write a reply',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () async {
                                  await _postComment(threadId);
                                  if (mounted) setSheetState(() {});
                                },
                                child: const Text('Send'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openReportSheet(Map<String, dynamic> thread) async {
    final threadId = int.tryParse(thread['id']?.toString() ?? '') ?? 0;
    _reportReason[threadId] = _reportReason[threadId] ?? '';
    _reportDetailsController.clear();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Report post',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...['Spam', 'Harassment', 'False information', 'Other'].map(
                      (reason) {
                        final selected = _reportReason[threadId] == reason;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ChoiceChip(
                            label: Text(reason),
                            selected: selected,
                            onSelected: (_) => setSheetState(
                              () => _reportReason[threadId] = reason,
                            ),
                          ),
                        );
                      },
                    ),
                    TextField(
                      controller: _reportDetailsController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Details (optional)',
                      ),
                    ),
                    if ((_reportError[threadId] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        _reportError[threadId]!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _reportSubmitting[threadId] == true
                                ? null
                                : () => Navigator.of(sheetContext).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _reportSubmitting[threadId] == true
                                ? null
                                : () async {
                                    await _submitReport(threadId);
                                    if (mounted) setSheetState(() {});
                                  },
                            child: _reportSubmitting[threadId] == true
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Submit'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildThreadCard(Map<String, dynamic> thread) {
    final threadId = int.tryParse(thread['id']?.toString() ?? '') ?? 0;
    final score = _scoreOf(thread);
    final replies =
        int.tryParse(thread['comment_count']?.toString() ?? '0') ?? 0;
    final hasImage = (thread['image']?.toString().trim() ?? '').isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: kForumCardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: Image.network(
                thread['image'].toString().startsWith('http')
                    ? thread['image'].toString()
                    : '${AppConfig.apiBaseUrl}${thread['image']}',
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xffE91E63), Color(0xff7C3AED)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      score.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              thread['title']?.toString() ?? '',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: kForumTextDark,
                              ),
                            ),
                          ),
                          if ((_reportSuccess[threadId] ?? '').isNotEmpty)
                            const Icon(
                              Icons.verified_rounded,
                              color: Colors.green,
                              size: 18,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        thread['content']?.toString() ?? '',
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: kForumTextMuted,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SmallPill(
                            label:
                                thread['author_name']?.toString() ??
                                'Anonymous',
                            icon: Icons.person_outline,
                          ),
                          _SmallPill(
                            label: _fmtDate(
                              thread['created_at']?.toString() ?? '',
                            ),
                            icon: Icons.schedule_rounded,
                          ),
                          _SmallPill(
                            label: '$replies replies',
                            icon: Icons.chat_bubble_outline_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _toggleLike(threadId, true),
                            icon: const Icon(
                              Icons.thumb_up_alt_outlined,
                              size: 16,
                            ),
                            label: Text('${thread['like_count'] ?? 0}'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _toggleLike(threadId, false),
                            icon: const Icon(
                              Icons.thumb_down_alt_outlined,
                              size: 16,
                            ),
                            label: Text('${thread['dislike_count'] ?? 0}'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _openCommentsSheet(thread),
                            icon: const Icon(
                              Icons.mode_comment_outlined,
                              size: 16,
                            ),
                            label: Text(
                              _commentsOpen[threadId] == true
                                  ? 'Replies'
                                  : 'Comment',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _shareThread(thread),
                            icon: const Icon(Icons.share_outlined, size: 16),
                            label: const Text('Share'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _openReportSheet(thread),
                            icon: const Icon(Icons.flag_outlined, size: 16),
                            label: const Text('Report'),
                          ),
                        ],
                      ),
                      if ((_shareOpen[threadId] ?? false) ||
                          (_copiedLink[threadId] ?? false)) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xffFAFAFB),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: kForumCardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Share this post',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _threadUrl(threadId),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: kForumTextMuted,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _copyLink(threadId),
                                    icon: const Icon(Icons.copy_rounded),
                                    label: Text(
                                      _copiedLink[threadId] == true
                                          ? 'Copied'
                                          : 'Copy link',
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () => SharePlus.instance.share(
                                      ShareParams(
                                        text:
                                            '${thread['title'] ?? 'Forum post'}\n${_threadUrl(threadId)}',
                                      ),
                                    ),
                                    icon: const Icon(Icons.share_rounded),
                                    label: const Text('Share'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _shareOnWhatsApp(thread),
                                    icon: const Icon(Icons.chat_rounded),
                                    label: const Text('WhatsApp'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final threads = _filteredThreads;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0F172A) : kForumBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _selectedCommunity == null || _notMember
            ? null
            : _openCreateThreadSheet,
        backgroundColor: kForumPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Post'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _loadCommunities();
            await _loadThreads();
          },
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
                    if (_selectedCommunity != null)
                      _CommunitySummaryCard(
                        name: _selectedCommunity!['name']?.toString() ?? '',
                        members:
                            _selectedCommunity!['member_count']?.toString() ??
                            '0',
                        notMember: _notMember,
                        joinPending: _joinPending,
                        onJoin: _joinCommunity,
                        joining: _joining,
                      ),
                    if (_selectedCommunity != null) const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _displayName(),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : kForumTextDark,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _loadThreads,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Refresh'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 980) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 360,
                                child: _buildSidebar(isDark),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildThreadColumn(isDark, threads),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            _buildSidebar(isDark),
                            const SizedBox(height: 16),
                            _buildThreadColumn(isDark, threads),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: BottomNavBar(
                  isDark: isDark,
                  currentIndex: 2,
                  onTap: (index) {
                    if (index == 2) return;
                    if (index == 3) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MessagingPage(),
                        ),
                      );
                      return;
                    }
                    if (index == 4) {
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
    );
  }

  Widget _buildThreadColumn(bool isDark, List<Map<String, dynamic>> threads) {
    if (_loadingThreads) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : kForumCardBorder,
          ),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_selectedCommunity == null) {
      return _emptyCard(
        'Select a forum to see posts',
        'Choose a community from the left panel.',
      );
    }

    if (_notMember) {
      return _emptyCard(
        'Join to view posts',
        _joinPending
            ? 'Your request is waiting for community approval.'
            : _joinError.isEmpty
            ? 'Become a member of this forum to access posts and replies.'
            : _joinError,
        actionText: _joinPending
            ? 'Request pending'
            : _joining
            ? 'Joining…'
            : 'Join Forum',
        onAction: _joining || _joinPending ? null : _joinCommunity,
      );
    }

    if (_error.isNotEmpty) {
      return _emptyCard('Forum error', _error);
    }

    if (threads.isEmpty) {
      return _emptyCard('No posts yet', 'Be the first to share something.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${threads.length} post${threads.length == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : kForumTextDark,
                ),
              ),
            ),
            if (_filtersApplied)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffFDF2F8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Filters applied',
                  style: TextStyle(
                    color: kForumPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...threads.map(_buildThreadCard),
      ],
    );
  }

  Widget _emptyCard(
    String title,
    String subtitle, {
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kForumCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: kForumTextDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(color: kForumTextMuted, height: 1.45),
          ),
          if (actionText != null) ...[
            const SizedBox(height: 14),
            ElevatedButton(onPressed: onAction, child: Text(actionText)),
          ],
        ],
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

class _ForumFilterGroup extends StatelessWidget {
  final String title;
  final List<String> options;
  final String selected;
  final Map<String, String> labels;
  final ValueChanged<String> onChanged;

  const _ForumFilterGroup({
    required this.title,
    required this.options,
    required this.selected,
    required this.labels,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: kForumTextMuted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected == option;
            return ChoiceChip(
              selected: isSelected,
              label: Text(labels[option] ?? option),
              onSelected: (_) => onChanged(option),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _SmallPill extends StatelessWidget {
  final String label;
  final IconData icon;

  const _SmallPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xffFAFAFB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: kForumCardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: kForumTextMuted),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kForumTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunitySummaryCard extends StatelessWidget {
  final String name;
  final String members;
  final bool notMember;
  final bool joinPending;
  final bool joining;
  final VoidCallback onJoin;

  const _CommunitySummaryCard({
    required this.name,
    required this.members,
    required this.notMember,
    required this.joinPending,
    required this.joining,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kForumCardBorder),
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
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: kForumTextDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$members members',
                  style: const TextStyle(color: kForumTextMuted),
                ),
                if (notMember) ...[
                  const SizedBox(height: 8),
                  Text(
                    joinPending
                        ? 'Your request is waiting for approval.'
                        : 'You need to join this forum to view posts.',
                    style: TextStyle(color: kForumTextMuted),
                  ),
                ],
              ],
            ),
          ),
          if (notMember)
            ElevatedButton.icon(
              onPressed: joining || joinPending ? null : onJoin,
              icon: joining
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.person_add_alt_1_rounded, size: 16),
              label: Text(
                joinPending
                    ? 'Request pending'
                    : joining
                    ? 'Joining…'
                    : 'Join Forum',
              ),
            ),
        ],
      ),
    );
  }
}
