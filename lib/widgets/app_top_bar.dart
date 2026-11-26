import 'package:flutter/material.dart';
import '../auth_service.dart';
import '../login_screen.dart';

class AppTopBar extends StatelessWidget {
  final String title;
  final bool isDark;
  final String? name;
  final String? matriId;
  final String? photoUrl;
  final VoidCallback? onNotificationTap;

  const AppTopBar({
    super.key,
    required this.title,
    required this.isDark,
    this.name,
    this.matriId,
    this.photoUrl,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xff111827);
    final cardBg = isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white;
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xffECE9F3);
    final auth = AuthService();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
        Row(
          children: [
            _iconButton(
              icon: Icons.notifications_none_rounded,
              isDark: isDark,
              bg: cardBg,
              borderColor: borderColor,
              onTap: onNotificationTap ?? () {},
              badge: '3',
            ),
            const SizedBox(width: 10),
            PopupMenuButton<String>(
              tooltip: 'Account menu',
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: borderColor),
              ),
              offset: const Offset(0, 52),
              onSelected: (value) async {
                if (value == 'logout') {
                  await auth.clearAuth();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundImage:
                            (photoUrl != null && photoUrl!.isNotEmpty) ? NetworkImage(photoUrl!) : null,
                        backgroundColor: const Color(0xffDE1C51).withValues(alpha: 0.15),
                        child: (photoUrl == null || photoUrl!.isEmpty)
                            ? Text(
                                _initials(name),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : const Color(0xffDE1C51),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name ?? 'Member',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : const Color(0xff111827),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              matriId ?? '—',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.white70 : const Color(0xff6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person_outline, size: 18, color: isDark ? Colors.white : Colors.black87),
                      const SizedBox(width: 10),
                      const Text('Profile'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout, size: 18, color: Colors.red),
                      const SizedBox(width: 10),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: const Color(0xffDE1C51).withValues(alpha: 0.15),
                      backgroundImage:
                          (photoUrl != null && photoUrl!.isNotEmpty) ? NetworkImage(photoUrl!) : null,
                      child: (photoUrl == null || photoUrl!.isEmpty)
                          ? Text(
                              _initials(name),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : const Color(0xffDE1C51),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: isDark ? Colors.white : const Color(0xff111827),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _iconButton({
    required IconData icon,
    required bool isDark,
    required Color bg,
    required Color borderColor,
    required VoidCallback onTap,
    String? badge,
  }) {
    final iconColor = isDark ? Colors.white : const Color(0xff111827);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(icon, color: iconColor),
          ),
        ),
        if (badge != null)
          Positioned(
            top: -4,
            right: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _initials(String? value) {
    final nameValue = (value ?? '').trim();
    if (nameValue.isEmpty) return 'U';
    final parts = nameValue.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    final first = parts[0][0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }
}