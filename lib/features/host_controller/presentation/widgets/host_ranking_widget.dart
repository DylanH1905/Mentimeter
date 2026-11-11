import 'package:flutter/material.dart';

import '../../domain/entities/live_entity.dart';

class HostRankingWidget extends StatelessWidget {
  const HostRankingWidget({super.key, required this.participants});

  final List<LiveParticipant> participants;

  @override
  Widget build(BuildContext context) {
    final rankedParticipants = participants.toList()
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        return byScore != 0 ? byScore : a.nickname.compareTo(b.nickname);
      });

    if (rankedParticipants.isEmpty) {
      return const Center(child: Text('Waiting for participants to join.'));
    }

    return Flexible(
      fit: FlexFit.loose,
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: rankedParticipants.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final participant = rankedParticipants[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(participant.nickname),
              trailing: Text('${participant.score} pts'),
            ),
          );
        },
      ),
    );
  }
}
