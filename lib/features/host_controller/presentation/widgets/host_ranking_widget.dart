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
      return const Center(
        child: Text(
          'Waiting for participants to join.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    final maxScore = rankedParticipants.first.score;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < rankedParticipants.length; index++) ...[
          _RankingBar(
            rank: index + 1,
            participant: rankedParticipants[index],
            maxScore: maxScore,
          ),
          if (index < rankedParticipants.length - 1)
            const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RankingBar extends StatelessWidget {
  const _RankingBar({
    required this.rank,
    required this.participant,
    required this.maxScore,
  });

  final int rank;
  final LiveParticipant participant;
  final int maxScore;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 30,
        child: Text(
          '$rank',
          style: const TextStyle(
            color: Color(0xFFD8F078),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    participant.nickname,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${participant.score} pts',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  children: [
                    Container(
                      height: 8,
                      color: Colors.white.withValues(alpha: .12),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      width: maxScore == 0
                          ? 0
                          : constraints.maxWidth *
                                participant.score /
                                maxScore,
                      height: 8,
                      color: const Color(0xFFD8F078),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
