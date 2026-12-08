import 'package:flutter/material.dart';

import 'express_interest_page.dart';
import 'member_profile_api_service.dart';
import 'member_profile_page.dart';
import 'messaging_page.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const _accent = Color(0xffE91E63);

  final _api = MemberProfileApiService();
  List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _api.fetchNotifications();
      final raw = response['notifications'];
      final notifications = raw is List
          ? raw.whereType<Map>().map(Map<String, dynamic>.from).toList()
          : <Map<String, dynamic>>[];
      final rawUnread = response['unreadCount'];
      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _unreadCount = rawUnread is num
            ? rawUnread.toInt()
            : int.tryParse('$rawUnread') ?? 0;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, dynamic> _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  void _openNotification(Map<String, dynamic> notification) {
    final type = notification['type']?.toString() ?? '';
    final meta = _map(notification['meta']);
    if (type == 'chat_message_received') {
      final id = (meta['sender_matri_id'] ?? meta['sender_id'])?.toString();
      if (id == null || id.isEmpty) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MessagingPage(initialMatriId: id)),
      );
      return;
    }
    if (type == 'interest_received' || type == 'interest_accepted') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExpressInterestPage(
            initialTab: type == 'interest_received' ? 1 : 0,
          ),
        ),
      );
      return;
    }

    final memberId =
        (meta['requester_matri_id'] ??
                meta['target_matri_id'] ??
                meta['sender_id'] ??
                meta['receiver_id'] ??
                meta['member_id'])
            ?.toString();
    if (memberId == null || memberId.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MemberProfilePage(matriId: memberId)),
    );
  }

  IconData _iconFor(String type) => switch (type) {
    'interest_received' || 'interest_accepted' => Icons.favorite_outline,
    'chat_message_received' => Icons.chat_bubble_outline,
    'contact_request_received' ||
    'contact_request_accepted' ||
    'contact_request_rejected' => Icons.contact_phone_outlined,
    'privacy_request_received' ||
    'privacy_request_granted' ||
    'privacy_request_rejected' => Icons.lock_outline,
    _ => Icons.notifications_none_rounded,
  };

  Color _colorFor(String type) => switch (type) {
    'interest_received' || 'interest_accepted' => const Color(0xffD6336C),
    'chat_message_received' => const Color(0xff2563EB),
    'contact_request_received' ||
    'contact_request_accepted' ||
    'contact_request_rejected' => const Color(0xff0F766E),
    'privacy_request_received' ||
    'privacy_request_granted' ||
    'privacy_request_rejected' => const Color(0xffA16207),
    _ => _accent,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          if (_unreadCount > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  '$_unreadCount unread',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Refresh alerts',
            onPressed: _loading ? null : _loadNotifications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading && _notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _notifications.isEmpty
          ? _buildError(theme)
          : _notifications.isEmpty
          ? _buildEmpty(isDark)
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _notifications.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  final type = notification['type']?.toString() ?? '';
                  final unread =
                      notification['unread'] == true ||
                      notification['unread']?.toString() == 'true';
                  final color = _colorFor(type);
                  final title =
                      notification['message']?.toString().trim() ?? '';
                  final time = notification['time']?.toString() ?? '';
                  return ListTile(
                    onTap: () => _openNotification(notification),
                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(_iconFor(type), color: color),
                    ),
                    title: Text(
                      title.isEmpty ? 'New notification' : title,
                      style: TextStyle(
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    subtitle: time.isEmpty ? null : Text(time),
                    trailing: unread
                        ? const Icon(Icons.circle, size: 9, color: _accent)
                        : const Icon(Icons.chevron_right, size: 20),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildError(ThemeData theme) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 42),
          const SizedBox(height: 12),
          Text(_error ?? 'Could not load alerts.', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loadNotifications,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );

  Widget _buildEmpty(bool isDark) => RefreshIndicator(
    onRefresh: _loadNotifications,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.62,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 46,
                color: isDark ? Colors.white54 : Colors.black38,
              ),
              const SizedBox(height: 12),
              const Text("You're all caught up"),
            ],
          ),
        ),
      ],
    ),
  );
}
