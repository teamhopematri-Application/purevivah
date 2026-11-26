import 'package:flutter/material.dart';

class InterestPopupReg extends StatefulWidget {
  final bool isOpen;
  final VoidCallback onClose;
  final String receiverId;
  final String? receiverName;
  final Future<void> Function(String message) onSend;

  const InterestPopupReg({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.receiverId,
    required this.receiverName,
    required this.onSend,
  });

  @override
  State<InterestPopupReg> createState() => _InterestPopupRegState();
}

class _InterestPopupRegState extends State<InterestPopupReg> {
  final List<String> messages = const [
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

  String selectedMessage = '';
  bool loading = false;

  @override
  void didUpdateWidget(covariant InterestPopupReg oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isOpen) {
      selectedMessage = '';
      loading = false;
    }
  }

  Future<void> _send() async {
    if (selectedMessage.isEmpty || loading) return;
    setState(() => loading = true);
    try {
      await widget.onSend(selectedMessage);
      widget.onClose();
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOpen) return const SizedBox.shrink();

    return Material(
      color: Colors.black54,
      child: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(16),
            constraints: const BoxConstraints(maxWidth: 620),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xff171a22)
                  : Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 30,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Express Your Interest',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.receiverName == null || widget.receiverName!.isEmpty
                                ? 'Choose a heartfelt message to send.'
                                : 'Send a message to ${widget.receiverName}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SizedBox(
                  height: 420,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final msg = messages[index];
                      final active = msg == selectedMessage;

                      return InkWell(
                        onTap: () => setState(() => selectedMessage = msg),
                        borderRadius: BorderRadius.circular(18),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xffffedf4)
                                : Theme.of(context).brightness == Brightness.dark
                                    ? const Color(0xff202531)
                                    : const Color(0xfffafafa),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: active ? const Color(0xffe91e63) : const Color(0xffe5e7eb),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                active ? Icons.radio_button_checked : Icons.radio_button_off,
                                color: active ? const Color(0xffe91e63) : Colors.grey,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  msg,
                                  style: const TextStyle(fontSize: 13.5, height: 1.45),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: loading || selectedMessage.isEmpty ? null : _send,
                      icon: loading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(loading ? 'Sending...' : 'Send Interest'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffe91e63),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}