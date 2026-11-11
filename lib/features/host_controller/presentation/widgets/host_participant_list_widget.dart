import 'package:flutter/material.dart';

import '../../domain/entities/live_entity.dart';

class HostParticipantListWidget extends StatelessWidget {
  const HostParticipantListWidget({
    super.key,
    required this.participants,
  });

  final List<LiveParticipant> participants;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Participants',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Chip(label: Text('${participants.length}')),
            ],
          ),
          const Divider(),
          if (participants.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Waiting for people to join…')),
            )
          else
            ...participants.map(
              (participant) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundImage:
                      participant.avatarUrl == null ||
                          !participant.avatarUrl!.startsWith('http')
                      ? null
                      : NetworkImage(participant.avatarUrl!),
                  child:
                      participant.avatarUrl != null &&
                          !participant.avatarUrl!.startsWith('http')
                      ? Text(participant.avatarUrl!)
                      : participant.avatarUrl == null
                      ? Text(
                          participant.nickname.isEmpty
                              ? '?'
                              : participant.nickname[0].toUpperCase(),
                        )
                      : null,
                ),
                title: Text(participant.nickname),
              ),
            ),
        ],
      ),
    ),
  );
}
