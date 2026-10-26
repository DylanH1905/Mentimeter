import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/participant_provider.dart';
import 'participant_session_page.dart';

class ParticipantProfileSetupPage extends ConsumerStatefulWidget {
  const ParticipantProfileSetupPage({super.key, required this.pin});
  final String pin;

  @override
  ConsumerState<ParticipantProfileSetupPage> createState() =>
      _ParticipantProfileSetupPageState();
}

class _ParticipantProfileSetupPageState extends ConsumerState<ParticipantProfileSetupPage> {
  static const _avatars = [
    '\u{1F43C}', '\u{1F98A}', '\u{1F438}', '\u{1F42F}',
    '\u{1F428}', '\u{1F419}', '\u{1F984}', '\u{1F427}',
  ];
  final _nameController = TextEditingController();
  String _avatar = _avatars.first;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(participantSessionProvider);
    _nameController.text = profile.nickname;
    _avatar = profile.avatar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (ref.read(participantSessionProvider).isJoining) return;
    try {
      await ref.read(participantSessionProvider.notifier).joinSession(
        widget.pin,
        _nameController.text.trim(),
        _avatar,
      );
    } catch (_) {
      // The provider exposes the error to this form.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final participantState = ref.watch(participantSessionProvider);
    final participant = participantState.participant;
    if (participant != null && participant.pin == widget.pin) {
      return const ParticipantSessionPage();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your participant profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Choose your name and avatar', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 10),
                    Text('Joining session ${widget.pin}', style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _join(),
                      onChanged: (nickname) => ref
                          .read(participantSessionProvider.notifier)
                          .updateProfile(nickname: nickname),
                      decoration: const InputDecoration(
                        labelText: 'Your name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text('Choose an avatar', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _avatars.map((avatar) => ChoiceChip(
                            label: Text(avatar, style: const TextStyle(fontSize: 22)),
                            selected: _avatar == avatar,
                            onSelected: (_) {
                              setState(() => _avatar = avatar);
                              ref
                                  .read(participantSessionProvider.notifier)
                                  .updateProfile(avatar: avatar);
                            },
                          )).toList(),
                    ),
                    if (participantState.error != null) ...[
                      const SizedBox(height: 16),
                      Text(participantState.error!, style: TextStyle(color: theme.colorScheme.error)),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: participantState.isJoining ? null : _join,
                      child: participantState.isJoining
                          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Join session'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
