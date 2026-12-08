import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'member_profile_api_service.dart';

class MessagingPage extends StatefulWidget {
  const MessagingPage({super.key, this.initialMatriId, this.initialName});

  final String? initialMatriId;
  final String? initialName;

  @override
  State<MessagingPage> createState() => _MessagingPageState();
}

class _MessagingPageState extends State<MessagingPage> {
  static const _primary = Color(0xffE91E63);
  static const _supportId = 'ADMIN';

  final _api = MemberProfileApiService();
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();

  Timer? _pollTimer;
  List<Map<String, dynamic>> _chats = [];
  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _activeChat;
  Map<String, dynamic> _entitlement = {};
  List<XFile> _attachments = [];
  bool _loadingChats = true;
  bool _loadingMessages = false;
  bool _sending = false;
  String? _listError;
  String? _messageError;

  String? get _activeId => _activeChat?['userId']?.toString();
  bool get _isSupport => _activeId == _supportId;
  bool get _canSend =>
      _isSupport ||
      _entitlement['canSend'] == true ||
      _entitlement['canSend']?.toString() == 'true';
  bool get _hideComposer =>
      !_isSupport &&
      (_entitlement['hideComposer'] == true ||
          _entitlement['hideComposer']?.toString() == 'true');

  @override
  void initState() {
    super.initState();
    final initialId = widget.initialMatriId?.trim();
    if (initialId != null && initialId.isNotEmpty) {
      _activeChat = _placeholderChat(initialId, widget.initialName);
      unawaited(_loadConversation(_activeChat!));
    }
    unawaited(_loadChats());
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(_loadChats(quiet: true));
      final active = _activeChat;
      if (active != null && !_sending) {
        unawaited(_loadConversation(active, quiet: true));
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _searchController.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _placeholderChat(String id, [String? name]) => {
    'userId': id,
    'user': {
      'matri_id': id,
      'name': name?.trim().isNotEmpty == true ? name : id,
    },
    'messages': <Map<String, dynamic>>[],
    'unreadCount': 0,
  };

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  List<Map<String, dynamic>> _mapList(dynamic value) => value is List
      ? value.whereType<Map>().map(_map).toList()
      : <Map<String, dynamic>>[];

  Future<void> _loadChats({bool quiet = false}) async {
    if (quiet && _loadingChats) return;
    if (!quiet && mounted) {
      setState(() {
        _loadingChats = true;
        _listError = null;
      });
    }

    try {
      final normalResponse = await _api.fetchChatList();
      final normalChats = _mapList(normalResponse['chats']);
      List<Map<String, dynamic>> supportChats = [];
      try {
        final supportResponse = await _api.fetchSupportChatList();
        supportChats = _mapList(supportResponse['chats']);
      } catch (_) {
        supportChats = [_placeholderChat(_supportId, 'TrueNikaah Support')];
      }

      final merged = <Map<String, dynamic>>[
        ...supportChats,
        ...normalChats.where(
          (chat) => chat['userId']?.toString() != _supportId,
        ),
      ];
      final activeId = _activeId;
      if (activeId != null &&
          !merged.any((chat) => chat['userId']?.toString() == activeId)) {
        merged.add(_activeChat!);
      }

      if (!mounted) return;
      setState(() {
        _chats = merged;
        _listError = null;
      });
    } catch (error) {
      if (mounted && !quiet) setState(() => _listError = error.toString());
    } finally {
      if (mounted && !quiet) setState(() => _loadingChats = false);
    }
  }

  Future<void> _loadConversation(
    Map<String, dynamic> chat, {
    bool quiet = false,
  }) async {
    final id = chat['userId']?.toString() ?? '';
    if (id.isEmpty || (quiet && _loadingMessages)) return;
    if (!quiet && mounted) {
      setState(() {
        _activeChat = chat;
        _messages = [];
        _entitlement = {};
        _messageError = null;
        _loadingMessages = true;
      });
    } else if (mounted) {
      setState(() => _loadingMessages = true);
    }

    final wasNearBottom =
        !_scrollController.hasClients ||
        _scrollController.position.extentAfter < 120;
    try {
      final support = id == _supportId;
      final response = support
          ? await _api.fetchSupportChatMessages()
          : await _api.fetchChatMessages(id);
      final responseChat = _map(response['chat']);
      final user = _map(responseChat['user']);
      final latestChat = {
        ...chat,
        ...responseChat,
        'userId': id,
        'user': {..._map(chat['user']), ...user},
      };
      Map<String, dynamic> entitlement = {};
      try {
        final entitlementResponse = await _api.fetchChatEntitlement(id);
        entitlement = _map(entitlementResponse['messaging']);
      } catch (_) {
        entitlement = {};
      }

      if (!mounted || _activeId != id) return;
      setState(() {
        _activeChat = latestChat;
        _messages = _mapList(responseChat['messages']);
        _entitlement = entitlement;
        _messageError = null;
      });
      if (wasNearBottom) _scrollToBottom();
    } catch (error) {
      if (mounted && _activeId == id) {
        setState(() => _messageError = error.toString());
      }
    } finally {
      if (mounted && _activeId == id) setState(() => _loadingMessages = false);
    }
  }

  void _selectChat(Map<String, dynamic> chat) {
    _messageController.clear();
    setState(() {
      _activeChat = chat;
      _messages = [];
      _entitlement = {};
      _attachments = [];
      _messageError = null;
    });
    unawaited(_loadConversation(chat));
  }

  void _closeConversation() {
    setState(() {
      _activeChat = null;
      _messages = [];
      _entitlement = {};
      _attachments = [];
      _messageError = null;
    });
  }

  Future<void> _pickAttachments() async {
    try {
      final picked = await _picker.pickMultiImage();
      if (picked.isEmpty || !mounted) return;
      if (_attachments.length + picked.length > 6) {
        _showMessage('You can attach up to 6 images.');
        return;
      }
      setState(() => _attachments = [..._attachments, ...picked]);
    } catch (error) {
      if (mounted) _showMessage('Could not open your photos: $error');
    }
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (_sending || !_canSend || (text.isEmpty && _attachments.isEmpty)) return;

    final id = _activeId;
    if (id == null) return;
    final files = List<XFile>.from(_attachments);
    final pendingId = 'pending-${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _sending = true;
      _messageError = null;
      _messageController.clear();
      _attachments = [];
      if (text.isNotEmpty) {
        _messages = [
          ..._messages,
          {
            'msg_id': pendingId,
            'sender_id': 'me',
            'text': text,
            'timestamp': DateTime.now().toIso8601String(),
            'status': 1,
            'pending': true,
          },
        ];
      }
    });
    _scrollToBottom();

    try {
      if (_isSupport && files.isEmpty) {
        await _api.sendSupportChatMessage(text);
      } else {
        await _api.sendChatMessage(
          matriId: id,
          message: text,
          attachments: files,
        );
      }
      final active = _activeChat;
      if (active != null) await _loadConversation(active);
      await _loadChats(quiet: true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _messages.removeWhere((message) => message['msg_id'] == pendingId);
          _messageController.text = text;
          _attachments = files;
          _messageError = error.toString();
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final narrow = MediaQuery.sizeOf(context).width < 760;
    return Scaffold(
      appBar: AppBar(
        leading: narrow && _activeChat != null
            ? IconButton(
                tooltip: 'Back to conversations',
                onPressed: _closeConversation,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: Text(
          narrow && _activeChat != null ? 'Conversation' : 'Messages',
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh messages',
            onPressed: () {
              unawaited(_loadChats());
              final active = _activeChat;
              if (active != null) unawaited(_loadConversation(active));
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: narrow
          ? (_activeChat == null
                ? _buildInbox(isDark)
                : _buildConversation(isDark))
          : Row(
              children: [
                SizedBox(width: 350, child: _buildInbox(isDark)),
                const VerticalDivider(width: 1),
                Expanded(
                  child: _activeChat == null
                      ? _buildChooseConversation(isDark)
                      : _buildConversation(isDark),
                ),
              ],
            ),
    );
  }

  Widget _buildInbox(bool isDark) {
    final query = _searchController.text.trim().toLowerCase();
    final chats = _chats.where((chat) {
      if (query.isEmpty) return true;
      final user = _map(chat['user']);
      return '${user['name'] ?? ''} ${user['matri_id'] ?? chat['userId'] ?? ''}'
          .toLowerCase()
          .contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search conversations',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: isDark
                  ? Theme.of(context).colorScheme.surfaceContainerHighest
                  : const Color(0xffF5F5F7),
              isDense: true,
            ),
          ),
        ),
        if (_listError != null)
          MaterialBanner(
            content: Text(_listError!),
            actions: [
              TextButton(onPressed: _loadChats, child: const Text('Retry')),
            ],
          ),
        Expanded(
          child: _loadingChats && _chats.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : chats.isEmpty
              ? _buildInboxEmpty(isDark, query.isNotEmpty)
              : ListView.separated(
                  itemCount: chats.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 76),
                  itemBuilder: (context, index) =>
                      _buildChatTile(chats[index], isDark),
                ),
        ),
      ],
    );
  }

  Widget _buildChatTile(Map<String, dynamic> chat, bool isDark) {
    final user = _map(chat['user']);
    final id = chat['userId']?.toString() ?? '';
    final support = id == _supportId;
    final name = user['name']?.toString().trim().isNotEmpty == true
        ? user['name'].toString()
        : id;
    final lastMessage = _mapList(chat['messages']).firstOrNull;
    final preview =
        lastMessage?['text']?.toString() ??
        (support ? 'How can we help you?' : 'Start a conversation');
    final selected = _activeId == id;

    return ListTile(
      selected: selected,
      selectedTileColor: _primary.withValues(alpha: isDark ? 0.16 : 0.08),
      onTap: () => _selectChat(chat),
      leading: _ChatAvatar(
        api: _api,
        image: user['avatar'],
        name: name,
        support: support,
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: support
          ? const Icon(Icons.verified_outlined, color: _primary, size: 19)
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    );
  }

  Widget _buildInboxEmpty(bool isDark, bool searching) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            searching ? Icons.search_off : Icons.forum_outlined,
            size: 42,
            color: isDark ? Colors.white54 : Colors.black38,
          ),
          const SizedBox(height: 12),
          Text(searching ? 'No conversations found' : 'No conversations yet'),
          if (!searching) ...[
            const SizedBox(height: 5),
            Text(
              'Your conversations will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).hintColor),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _buildChooseConversation(bool isDark) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.chat_bubble_outline,
          size: 48,
          color: isDark ? Colors.white38 : Colors.black26,
        ),
        const SizedBox(height: 12),
        Text(
          'Choose a conversation',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    ),
  );

  Widget _buildConversation(bool isDark) {
    final chat = _activeChat!;
    final user = _map(chat['user']);
    final id = chat['userId']?.toString() ?? '';
    final name = user['name']?.toString().trim().isNotEmpty == true
        ? user['name'].toString()
        : id;
    final canAttach =
        id == _supportId &&
        (_entitlement['canSend'] == true ||
            _entitlement['canSend']?.toString() == 'true');

    return Column(
      children: [
        ListTile(
          leading: _ChatAvatar(
            api: _api,
            image: user['avatar'],
            name: name,
            support: canAttach,
          ),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(id, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: canAttach
              ? const Icon(Icons.verified_outlined, color: _primary, size: 20)
              : null,
        ),
        if (!_isSupport && !_canSend)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            color: Theme.of(context).colorScheme.errorContainer,
            child: Text(
              _entitlement['bannerText']?.toString() ??
                  'Messaging is not available for this account.',
            ),
          ),
        if (_messageError != null)
          MaterialBanner(
            content: Text(_messageError!),
            actions: [
              TextButton(
                onPressed: () => unawaited(_loadConversation(chat)),
                child: const Text('Retry'),
              ),
            ],
          ),
        Expanded(
          child: _loadingMessages && _messages.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _messages.isEmpty
              ? _buildNoMessages(isDark, name)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) => _MessageBubble(
                    message: _messages[index],
                    isOwn: _messages[index]['sender_id']?.toString() == 'me',
                    isDark: isDark,
                  ),
                ),
        ),
        if (_attachments.isNotEmpty) _buildAttachmentTray(),
        if (!_hideComposer) _buildComposer(canAttach),
      ],
    );
  }

  Widget _buildNoMessages(bool isDark, String name) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.waving_hand_outlined,
            size: 36,
            color: isDark ? Colors.white54 : Colors.black38,
          ),
          const SizedBox(height: 12),
          Text('Say hello to $name'),
        ],
      ),
    ),
  );

  Widget _buildAttachmentTray() => SizedBox(
    height: 58,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      scrollDirection: Axis.horizontal,
      itemCount: _attachments.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) => InputChip(
        avatar: const Icon(Icons.image_outlined, size: 18),
        label: SizedBox(
          width: 130,
          child: Text(
            _attachments[index].name,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        onDeleted: () => setState(() => _attachments.removeAt(index)),
      ),
    ),
  );

  Widget _buildComposer(bool canAttach) {
    final enabled = _canSend && !_sending;
    final canSubmit =
        enabled &&
        (_messageController.text.trim().isNotEmpty || _attachments.isNotEmpty);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (canAttach)
              IconButton(
                tooltip: 'Attach images',
                onPressed: enabled ? _pickAttachments : null,
                icon: const Icon(Icons.attach_file),
              ),
            Expanded(
              child: TextField(
                controller: _messageController,
                enabled: enabled,
                minLines: 1,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _canSend
                      ? 'Write a message'
                      : 'Messaging unavailable',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Send message',
              onPressed: canSubmit ? _send : null,
              icon: _sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({
    required this.api,
    required this.image,
    required this.name,
    this.support = false,
  });

  final MemberProfileApiService api;
  final dynamic image;
  final String name;
  final bool support;

  @override
  Widget build(BuildContext context) {
    final photo = api.normalizePhotoUrl(image);
    return CircleAvatar(
      backgroundColor: const Color(0xffFCE7F3),
      foregroundImage: photo == null ? null : NetworkImage(photo),
      onForegroundImageError: photo == null ? null : (_, _) {},
      child: support
          ? const Icon(Icons.support_agent, color: Color(0xffE91E63))
          : Text(name.isEmpty ? '?' : name.characters.first.toUpperCase()),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isOwn,
    required this.isDark,
  });

  final Map<String, dynamic> message;
  final bool isOwn;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = message['text']?.toString() ?? '';
    final timestamp = _formatTime(message['timestamp']);
    final read = message['status']?.toString() == '2';
    final bubbleColor = isOwn
        ? const Color(0xffE91E63)
        : (isDark ? const Color(0xff27232A) : const Color(0xffF2F1F4));

    return Align(
      alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width < 600 ? 320 : 460,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(13, 9, 11, 6),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isOwn ? 16 : 4),
            bottomRight: Radius.circular(isOwn ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (text.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  text,
                  style: TextStyle(
                    color: isOwn ? Colors.white : null,
                    height: 1.35,
                  ),
                ),
              ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timestamp,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isOwn ? Colors.white70 : theme.hintColor,
                  ),
                ),
                if (isOwn) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message['pending'] == true
                        ? Icons.access_time
                        : read
                        ? Icons.done_all
                        : Icons.done,
                    size: 14,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(dynamic value) {
    if (value == null) return '';
    final raw = value.toString();
    final parsed = DateTime.tryParse(
      raw.contains(' ') ? raw.replaceFirst(' ', 'T') : raw,
    );
    if (parsed == null) return '';
    final local = parsed.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${local.hour < 12 ? 'AM' : 'PM'}';
  }
}
