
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
}
