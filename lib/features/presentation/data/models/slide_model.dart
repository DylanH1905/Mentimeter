import 'dart:convert';
import 'package:flutter/material.dart';

enum SlideType { multipleChoice, wordCloud, scale, openEnded }

extension SlideTypePresentation on SlideType {
  String get title => switch (this) {
        SlideType.multipleChoice => 'Multiple Choice',
        SlideType.wordCloud => 'Word Cloud',
        SlideType.scale => 'Rating / Scale',
        SlideType.openEnded => 'Open-ended',
      };

  String get subtitle => switch (this) {
        SlideType.multipleChoice => 'Choose one or more answers',
        SlideType.wordCloud => 'Collect short, memorable responses',
        SlideType.scale => 'Measure opinions on a scale',
        SlideType.openEnded => 'Invite a written response',
      };

  IconData get icon => switch (this) {
        SlideType.multipleChoice => Icons.checklist_rounded,
        SlideType.wordCloud => Icons.cloud_outlined,
        SlideType.scale => Icons.tune_rounded,
        SlideType.openEnded => Icons.notes_rounded,
      };

  String get apiValue => switch (this) {
        SlideType.multipleChoice => 'multiple_choice',
        SlideType.wordCloud => 'word_cloud',
        SlideType.scale => 'scale',
        SlideType.openEnded => 'open_ended',
      };

  static SlideType fromApi(String value) => switch (value) {
        'word_cloud' => SlideType.wordCloud,
        'scale' => SlideType.scale,
        'open_ended' => SlideType.openEnded,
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
