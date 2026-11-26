import 'package:flutter/material.dart';

const Color kProfilePrimary = Color(0xffE91E63);
const Color kProfileBackground = Color(0xffFFF8FB);
const Color kProfileCardBorder = Color(0xffECE9F3);
const Color kProfileTextDark = Color(0xff111827);
const Color kProfileTextMuted = Color(0xff6B7280);

class NoDowryPledgePage extends StatefulWidget {
  const NoDowryPledgePage({super.key});

  @override
  State<NoDowryPledgePage> createState() => _NoDowryPledgePageState();
}

class _NoDowryPledgePageState extends State<NoDowryPledgePage> {
  static const Color _background = Color(0xffFFF8FB);
  static const Color _cardBorder = Color(0xffECE9F3);
  static const Color _textDark = Color(0xff111827);
  static const Color _textMuted = Color(0xff6B7280);

  bool _pledged = false;
  bool _agreed = false;
  bool _loading = false;
  bool _showModal = false;
  bool _showThankYou = false;
  String _note = '';

  void _openModal() {
    setState(() {
      _showModal = true;
      _agreed = false;
      _note = '';
      _showThankYou = false;
    });
  }

  void _takePledgeInline() {
    if (!_agreed) return;
    _submitPledge();
  }

  void _closeModal() {
    setState(() => _showModal = false);
  }

  void _submitPledge() {
    if (!_agreed) return;
    setState(() {
      _loading = true;
    });

    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _pledged = true;
        _loading = false;
        _showThankYou = true;
      });
    });
  }

  void _ignoreCard() {
    setState(() {
      _pledged = false;
      _showModal = false;
      _showThankYou = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xff0F172A) : _background;
    final primaryText = isDark ? Colors.white : _textDark;
    final secondaryText = isDark ? Colors.white70 : _textMuted;
    final cardSurface = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                isDark ? const Color(0xff111827) : const Color(0xffFFF6FA),
                background,
              ],
            ),
          ),
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverAppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    pinned: true,
                    centerTitle: false,
                    leading: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: primaryText,
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    title: Text(
                      'No Dowry Pledge',
                      style: TextStyle(
                        color: primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _HeroCard(
                          cardSurface: cardSurface,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          pledged: _pledged,
                          onAction: _pledged ? null : _openModal,
                        ),
                        const SizedBox(height: 16),
                        _PledgeActionCard(
                          cardSurface: cardSurface,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          darkMode: isDark,
                          agreed: _agreed,
                          loading: _loading,
                          note: _note,
                          onAgreedChanged: (value) =>
                              setState(() => _agreed = value),
                          onNoteChanged: (value) =>
                              setState(() => _note = value),
                          onSubmit: _takePledgeInline,
                          pledged: _pledged,
                        ),
                        const SizedBox(height: 16),
                        _ValueCard(
                          cardSurface: cardSurface,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          title: 'Why it matters',
                          body:
                              'A dowry-free promise supports dignity, trust, and respectful matchmaking.',
                        ),
                        const SizedBox(height: 12),
                        _ValueCard(
                          cardSurface: cardSurface,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          title: 'Public badge',
                          body:
                              'Your profile can display a No Dowry Pledge badge for others to see.',
                        ),
                        const SizedBox(height: 12),
                        _ValueCard(
                          cardSurface: cardSurface,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                          title: 'Search visibility',
                          body:
                              'You can appear in searches that filter for pledged members.',
                        ),
                        const SizedBox(height: 18),
                        if (_pledged)
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xff0B1220)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : _cardBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0xffDCFCE7),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.verified_rounded,
                                        color: Color(0xff16A34A),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Pledge active',
                                        style: TextStyle(
                                          color: primaryText,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Your badge is active on your profile.',
                                  style: TextStyle(color: secondaryText),
                                ),
                                if (_note.trim().isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    '“$_note”',
                                    style: TextStyle(
                                      color: primaryText,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 40),
                      ]),
                    ),
                  ),
                ],
              ),
              if (_showModal)
                Positioned.fill(
                  child: _PledgeModal(
                    darkMode: isDark,
                    note: _note,
                    agreed: _agreed,
                    loading: _loading,
                    showThankYou: _showThankYou,
                    onClose: _closeModal,
                    onAgreedChanged: (value) => setState(() => _agreed = value),
                    onNoteChanged: (value) => setState(() => _note = value),
                    onSubmit: _takePledgeInline,
                    onIgnore: _ignoreCard,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final Color cardSurface;
  final Color primaryText;
  final Color secondaryText;
  final bool pledged;
  final VoidCallback? onAction;

  const _HeroCard({
    required this.cardSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.pledged,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: kProfilePrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.handshake_rounded, color: kProfilePrimary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Public commitment to a dowry-free marriage',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pledged
                      ? 'Your pledge badge is active.'
                      : 'Take the pledge and show your values publicly.',
                  style: TextStyle(color: secondaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  final Color cardSurface;
  final Color primaryText;
  final Color secondaryText;
  final String title;
  final String body;

  const _ValueCard({
    required this.cardSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kProfileCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: primaryText,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(body, style: TextStyle(color: secondaryText, height: 1.45)),
        ],
      ),
    );
  }
}

class _PledgeActionCard extends StatelessWidget {
  final Color cardSurface;
  final Color primaryText;
  final Color secondaryText;
  final bool darkMode;
  final bool agreed;
  final bool loading;
  final bool pledged;
  final String note;
  final ValueChanged<bool> onAgreedChanged;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onSubmit;

  const _PledgeActionCard({
    required this.cardSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.darkMode,
    required this.agreed,
    required this.loading,
    required this.pledged,
    required this.note,
    required this.onAgreedChanged,
    required this.onNoteChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kProfileCardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xffFCE7F3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.checklist_rtl_rounded,
                  color: kProfilePrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  pledged ? 'Pledge active' : 'Take the pledge now',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: agreed,
            onChanged: pledged
                ? null
                : (value) => onAgreedChanged(value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'I understand this pledge is public and I commit to a dowry-free marriage.',
              style: TextStyle(color: secondaryText),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            enabled: !pledged,
            maxLines: 3,
            onChanged: onNoteChanged,
            decoration: const InputDecoration(
              labelText: 'Optional note',
              hintText: 'Marriage should be based on values, not transactions.',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This note and pledge action are shown on the main page.',
            style: TextStyle(color: secondaryText, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: pledged || loading || !agreed ? null : onSubmit,
              child: Text(
                loading
                    ? 'Submitting...'
                    : pledged
                    ? 'Pledged'
                    : 'Yes, I Pledge',
              ),
            ),
          ),
          if (pledged && note.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '“$note”',
              style: TextStyle(color: primaryText, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }
}

class _PledgeModal extends StatelessWidget {
  final bool darkMode;
  final String note;
  final bool agreed;
  final bool loading;
  final bool showThankYou;
  final VoidCallback onClose;
  final ValueChanged<bool> onAgreedChanged;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onSubmit;
  final VoidCallback onIgnore;

  const _PledgeModal({
    required this.darkMode,
    required this.note,
    required this.agreed,
    required this.loading,
    required this.showThankYou,
    required this.onClose,
    required this.onAgreedChanged,
    required this.onNoteChanged,
    required this.onSubmit,
    required this.onIgnore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 740),
          decoration: BoxDecoration(
            color: darkMode ? const Color(0xff111827) : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: darkMode
                  ? Colors.white.withValues(alpha: 0.08)
                  : kProfileCardBorder,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 10, 0),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xffFCE7F3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.handshake_outlined,
                        color: kProfilePrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No Dowry Pledge',
                            style: TextStyle(
                              color: darkMode ? Colors.white : kProfileTextDark,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'A public commitment to a dignified, dowry-free marriage.',
                            style: TextStyle(
                              color: darkMode
                                  ? Colors.white70
                                  : kProfileTextMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onClose,
                      icon: Icon(
                        Icons.close_rounded,
                        color: darkMode ? Colors.white : kProfileTextDark,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: showThankYou
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: const Color(0xffDCFCE7),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xff16A34A),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Thank you for taking the pledge',
                                    style: TextStyle(
                                      color: darkMode
                                          ? Colors.white
                                          : kProfileTextDark,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Your pledge reflects integrity, responsibility, and respect for the true values of marriage.',
                              style: TextStyle(
                                color: darkMode
                                    ? Colors.white70
                                    : kProfileTextMuted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: darkMode
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : const Color(0xffFFF1F5),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: darkMode
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : const Color(0xffFBCFE8),
                                ),
                              ),
                              child: Text(
                                'Make your values visible.',
                                style: TextStyle(
                                  color: darkMode
                                      ? Colors.white
                                      : kProfileTextDark,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            CheckboxListTile(
                              value: agreed,
                              onChanged: (value) =>
                                  onAgreedChanged(value ?? false),
                              title: Text(
                                'I understand this pledge is public and I commit to a dowry-free marriage.',
                                style: TextStyle(
                                  color: darkMode
                                      ? Colors.white70
                                      : kProfileTextMuted,
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              maxLines: 3,
                              onChanged: onNoteChanged,
                              decoration: InputDecoration(
                                labelText: 'Optional note',
                                hintText:
                                    'Marriage should be based on values, not transactions.',
                                labelStyle: TextStyle(
                                  color: darkMode
                                      ? Colors.white70
                                      : kProfileTextMuted,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Timestamp is shown on the page as read-only after submission.',
                              style: TextStyle(
                                color: darkMode
                                    ? Colors.white54
                                    : kProfileTextMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onIgnore,
                        child: const Text('Ignore'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: loading || !agreed ? null : onSubmit,
                        child: Text(
                          loading ? 'Submitting...' : 'Yes, I Pledge',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
