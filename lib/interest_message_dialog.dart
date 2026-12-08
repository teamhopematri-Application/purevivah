import 'dart:math' as math;

import 'package:flutter/material.dart';

const _interestMessages = [
  "I'm interested in your profile and would like to connect.",
  "I think we could be a great match. Let's chat!",
  "Your profile stands out, and I'm intrigued to learn more.",
  "I'm drawn to your background and values. Let's see if we connect.",
  "You seem like someone with similar interests. Interested in talking?",
  "I admire your profile and would love to get to know you better.",
  "Let's explore if we have a connection. I'm interested!",
  "Your details caught my eye. Open to exchanging messages?",
  "I feel we might share common goals. Let's start a conversation.",
  "I'm genuinely interested in your profile. What do you think?",
  "Your smile lights up your profile. Let's get to know each other!",
  "I resonate with your story. Excited to hear more from you.",
  "You appear to have a wonderful personality. Let's connect!",
  "I'm captivated by your profile. Ready to take the next step?",
  "We might have a lot in common. Interested in finding out?",
];

Future<String?> showInterestMessageDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _InterestMessageDialog(),
  );
}

class _InterestMessageDialog extends StatefulWidget {
  const _InterestMessageDialog();

  @override
  State<_InterestMessageDialog> createState() => _InterestMessageDialogState();
}

class _InterestMessageDialogState extends State<_InterestMessageDialog> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? Colors.white : const Color(0xff111827);
    final secondary = isDark ? Colors.white70 : const Color(0xff64748B);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xffF1DDEA);
    final height = math.min(MediaQuery.sizeOf(context).height * 0.78, 620.0);

    return Dialog(
      backgroundColor: isDark ? const Color(0xff111827) : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SizedBox(
        width: 520,
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xffE91E63).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xffE91E63),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Express your interest',
                          style: TextStyle(
                            color: foreground,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Choose a message to send with your request.',
                          style: TextStyle(color: secondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Close',
                    icon: Icon(Icons.close_rounded, color: secondary),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: _interestMessages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 7),
                  itemBuilder: (context, index) {
                    final selected = _selectedIndex == index;
                    return Material(
                      color: selected
                          ? const Color(0xffE91E63).withValues(alpha: 0.09)
                          : (isDark
                                ? Colors.white.withValues(alpha: 0.035)
                                : const Color(0xffFCFCFD)),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => setState(() => _selectedIndex = index),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xffE91E63)
                                  : border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                color: selected
                                    ? const Color(0xffE91E63)
                                    : secondary,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _interestMessages[index],
                                  style: TextStyle(
                                    color: foreground,
                                    fontSize: 13,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _selectedIndex == null
                        ? null
                        : () => Navigator.pop(
                            context,
                            _interestMessages[_selectedIndex!],
                          ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xffE91E63),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send_rounded, size: 17),
                    label: const Text('Send interest'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
