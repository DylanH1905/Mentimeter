import 'dart:convert';

import 'package:flutter/material.dart';

enum SlideType {
  multipleChoice,
  wordCloud,
  scale,
  openEnded,
  ranking,
  luckydraw,
}

extension SlideTypePresentation on SlideType {
  String get title => switch (this) {
    SlideType.multipleChoice => 'Multiple Choice',
    SlideType.wordCloud => 'Word Cloud',
    SlideType.scale => 'Rating / Scale',
    SlideType.openEnded => 'Q&A',
    SlideType.ranking => 'Ranking',
    SlideType.luckydraw => 'Luckydraw',
  };

  String get subtitle => switch (this) {
    SlideType.multipleChoice => 'Choose one or more answers',
    SlideType.wordCloud => 'Collect short, memorable responses',
    SlideType.scale => 'Measure opinions on a scale',
    SlideType.openEnded => 'Invite participants to share a written response',
    SlideType.ranking => 'Show scores from earlier scored questions',
    SlideType.luckydraw => 'Randomly draw a winner from live participants',
  };

  IconData get icon => switch (this) {
    SlideType.multipleChoice => Icons.checklist_rounded,
    SlideType.wordCloud => Icons.cloud_outlined,
    SlideType.scale => Icons.tune_rounded,
    SlideType.openEnded => Icons.question_answer_outlined,
    SlideType.ranking => Icons.leaderboard_outlined,
    SlideType.luckydraw => Icons.casino_outlined,
  };

  String get apiValue => switch (this) {
    SlideType.multipleChoice => 'multiple_choice',
    SlideType.wordCloud => 'word_cloud',
    SlideType.scale => 'scale',
    SlideType.openEnded => 'open_ended',
    SlideType.ranking => 'ranking',
    SlideType.luckydraw => 'luckydraw',
  };

  static SlideType fromApi(String value) => switch (value) {
    'word_cloud' => SlideType.wordCloud,
    'scale' => SlideType.scale,
    'open_ended' => SlideType.openEnded,
    'ranking' => SlideType.ranking,
    'luckydraw' => SlideType.luckydraw,
    _ => SlideType.multipleChoice,
  };
}

class SlideModel {
  const SlideModel({
    required this.id,
    required this.order,
    required this.type,
    required this.question,
    required this.configuration,
  });

  final int id;
  final int order;
  final String type;
  final String question;
  final Map<String, dynamic> configuration;

  factory SlideModel.fromJson(Map<String, dynamic> json) {
    final rawConfiguration =
        json['configurationJson'] ?? json['ConfigurationJson'] ?? '{}';
    final decoded = rawConfiguration is String
        ? jsonDecode(rawConfiguration)
        : rawConfiguration;
    return SlideModel(
      id: (json['id'] ?? json['Id']) as int,
      order: (json['order'] ?? json['Order'] ?? 0) as int,
      type: (json['type'] ?? json['Type'] ?? 'multiple_choice') as String,
      question: (json['question'] ?? json['Question'] ?? '') as String,
      configuration: decoded is Map<String, dynamic>
          ? decoded
          : const <String, dynamic>{},
    );
  }
}
