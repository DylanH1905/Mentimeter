import 'package:flutter/material.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'slide_builder_provider.g.dart';

/// Shared editing context for the slide builder and its child widgets.
@Riverpod(keepAlive: true)
class SlideBuilderController extends _$SlideBuilderController {
  SlideType type = SlideType.multipleChoice;
  final slides = <Map<String, dynamic>>[];
  int currentSlide = 0;

  final question = TextEditingController(
    text: 'What helps you do your best work?',
  );
  final options = <TextEditingController>[
    TextEditingController(text: 'A clear goal'),
    TextEditingController(text: 'Time to focus'),
    TextEditingController(text: 'A great team'),
  ];
  bool allowMultiple = false;
  bool showResults = true;
  bool showLabels = true;
  int scaleMin = 1;
  int scaleMax = 5;
  String scaleStyle = 'Numbers';
  int maxWordResponses = 3;
  String answerLength = 'Long (up to 500 characters)';

  @override
  int build() {
    ref.onDispose(_dispose);
    slides.add(_capture());
    return 0;
  }

  void reset() {
    for (final option in options) {
      option.dispose();
    }
    slides.clear();
    currentSlide = 0;
    type = SlideType.multipleChoice;
    question.text = 'What helps you do your best work?';
    options
      ..clear()
      ..addAll([
        TextEditingController(text: 'A clear goal'),
        TextEditingController(text: 'Time to focus'),
        TextEditingController(text: 'A great team'),
      ]);
    allowMultiple = false;
    showResults = true;
    showLabels = true;
    scaleMin = 1;
    scaleMax = 5;
    scaleStyle = 'Numbers';
    maxWordResponses = 3;
    answerLength = 'Long (up to 500 characters)';
    slides.add(_capture());
    refresh();
  }

  void refresh() => state++;

  Map<String, dynamic> _capture() => {
        'type': type,
        'question': question.text,
        'options': options.map((option) => option.text).toList(),
        'allowMultiple': allowMultiple,
        'showResults': showResults,
        'showLabels': showLabels,
        'scaleMin': scaleMin,
        'scaleMax': scaleMax,
        'scaleStyle': scaleStyle,
        'maxWordResponses': maxWordResponses,
        'answerLength': answerLength,
      };

  void storeCurrentSlide() => slides[currentSlide] = _capture();

  void selectSlide(int index) {
    if (index == currentSlide) return;
    storeCurrentSlide();
    currentSlide = index;
    _restore(slides[index]);
    refresh();
  }

  void _restore(Map<String, dynamic> slide) {
    type = slide['type'] as SlideType;
    question.text = slide['question'] as String;
    for (final option in options) {
      option.dispose();
    }
    options
      ..clear()
      ..addAll((slide['options'] as List<String>)
          .map((text) => TextEditingController(text: text)));
    allowMultiple = slide['allowMultiple'] as bool;
    showResults = slide['showResults'] as bool;
    showLabels = slide['showLabels'] as bool;
    scaleMin = slide['scaleMin'] as int;
    scaleMax = slide['scaleMax'] as int;
    scaleStyle = slide['scaleStyle'] as String;
    maxWordResponses = slide['maxWordResponses'] as int;
    answerLength = slide['answerLength'] as String;
  }

  void removeSlide(int index) {
    if (slides.length <= 1) return;
    storeCurrentSlide();
    slides.removeAt(index);
    if (index == currentSlide) {
      currentSlide = index.clamp(0, slides.length - 1).toInt();
      _restore(slides[currentSlide]);
    } else if (index < currentSlide) {
      currentSlide--;
    }
    refresh();
  }

  void addSlide() {
    storeCurrentSlide();
    slides.add({
      'type': SlideType.multipleChoice,
      'question': '',
      'options': <String>['', ''],
      'allowMultiple': false,
      'showResults': true,
      'showLabels': true,
      'scaleMin': 1,
      'scaleMax': 5,
      'scaleStyle': 'Numbers',
      'maxWordResponses': 3,
      'answerLength': 'Long (up to 500 characters)',
    });
    selectSlide(slides.length - 1);
  }

  void reorderSlides(int oldIndex, int newIndex) {
    storeCurrentSlide();
    if (newIndex > oldIndex) newIndex--;
    final slide = slides.removeAt(oldIndex);
    slides.insert(newIndex, slide);
    if (currentSlide == oldIndex) {
      currentSlide = newIndex;
    } else if (oldIndex < currentSlide && newIndex >= currentSlide) {
      currentSlide--;
    } else if (oldIndex > currentSlide && newIndex <= currentSlide) {
      currentSlide++;
    }
    refresh();
  }

  Map<String, dynamic> currentSnapshot() => _capture();

  void _dispose() {
    question.dispose();
    for (final option in options) {
      option.dispose();
    }
  }
}
