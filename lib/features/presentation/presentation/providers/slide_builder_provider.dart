import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mentimeter/features/presentation/data/api/slide_api.dart';
import 'package:mentimeter/features/presentation/data/models/slide_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'slide_builder_provider.g.dart';

/// Shared editing context and autosave operations for the slide builder.
@Riverpod(keepAlive: true)
class SlideBuilderController extends _$SlideBuilderController {
  final SlideApi _api = SlideApi();
  SlideType type = SlideType.multipleChoice;
  final slides = <Map<String, dynamic>>[];
  int currentSlide = 0;
  String? presentationId;
  String saveStatus = 'All changes saved';
  Timer? _saveTimer;
  Future<void> _apiQueue = Future<void>.value();
  final Set<Future<void>> _pendingOperations = {};
  int _mutationFailureVersion = 0;
  int _loadGeneration = 0;
  bool _slidesLoaded = false;

  final question = TextEditingController();
  final options = <TextEditingController>[];
  List<String> optionImageUrls = [];
  List<int> correctOptions = [];
  int points = 1;
  bool allowMultiple = false;
  bool awardSpeedBonus = false;
  bool showResults = true;
  bool showLabels = true;
  int scaleMin = 1;
  int scaleMax = 5;
  String scaleStyle = 'Numbers';
  int maxWordResponses = 3;
  String answerLength = 'Long (up to 500 characters)';
  int questionTimeSeconds = 0;
  String? backgroundImage;

  @override
  int build() {
    ref.onDispose(_dispose);
    _setDefaultSlideFields();
    slides.add(_capture());
    return 0;
  }

  Future<void> initialize(String? id) async {
    final generation = ++_loadGeneration;
    _saveTimer?.cancel();
    presentationId = id;
    _slidesLoaded = false;
    slides.clear();
    currentSlide = 0;
    _setDefaultSlideFields();
    slides.add(_capture());
    saveStatus = 'Loading slides';
    refresh();

    if (int.tryParse(id ?? '') == null) {
      saveStatus = 'Not connected';
      refresh();
      return;
    }

    try {
      final existing = await _enqueueApi(() => _api.fetchSlides(id!));
      if (generation != _loadGeneration) return;
      _slidesLoaded = true;
      slides
        ..clear()
        ..addAll(existing.map(_fromModel));
      if (slides.isEmpty) {
        slides.add(_capture());
        saveStatus = 'Saving';
        refresh();
        await _createSlide(slides.first);
      } else {
        currentSlide = 0;
        _restore(slides.first);
        saveStatus = 'All changes saved';
        refresh();
      }
    } catch (_) {
      if (generation != _loadGeneration) return;
      saveStatus = 'Load failed';
      refresh();
    }
  }

  void _setDefaultSlideFields() {
    type = SlideType.multipleChoice;
    question.text = 'What helps you do your best work?';
    for (final option in options) {
      option.dispose();
    }
    options
      ..clear()
      ..addAll([
        TextEditingController(text: 'A clear goal'),
        TextEditingController(text: 'Time to focus'),
        TextEditingController(text: 'A great team'),
      ]);
    optionImageUrls = List<String>.filled(options.length, '');
    correctOptions = [];
    points = 1;
    allowMultiple = false;
    awardSpeedBonus = false;
    showResults = true;
    showLabels = true;
    scaleMin = 1;
    scaleMax = 5;
    scaleStyle = 'Numbers';
    maxWordResponses = 3;
    answerLength = 'Long (up to 500 characters)';
    questionTimeSeconds = 0;
    backgroundImage = null;
  }

  void refresh() => state++;

  Future<T> _enqueueApi<T>(Future<T> Function() request) {
    final completer = Completer<T>();
    _apiQueue = _apiQueue.then((_) async {
      try {
        completer.complete(await request());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<void> _trackOperation(Future<void> operation) {
    late final Future<void> tracked;
    tracked = operation.whenComplete(() {
      _pendingOperations.remove(tracked);
    });
    _pendingOperations.add(tracked);
    return tracked;
  }

  /// Notify the UI and save the active slide after the user pauses typing.
  void edit() {
    storeCurrentSlide();
    if (int.tryParse(presentationId ?? '') == null) {
      saveStatus = 'Not connected';
      refresh();
      return;
    }
    saveStatus = 'Unsaved changes';
    refresh();
    _saveTimer?.cancel();
    final slide = slides[currentSlide];
    _saveTimer = Timer(const Duration(seconds: 2), () {
      unawaited(_trackOperation(_saveSlide(slide)));
    });
  }

  Map<String, dynamic> _capture() => {
    'id': null,
    'order': slides.length,
    'type': type,
    'question': question.text,
    'options': options.map((option) => option.text).toList(),
    'optionImageUrls': List<String>.of(optionImageUrls),
    'correctOptions': List<int>.of(correctOptions),
    'points': points,
    'allowMultiple': allowMultiple,
    'awardSpeedBonus': awardSpeedBonus,
    'showResults': showResults,
    'showLabels': showLabels,
    'scaleMin': scaleMin,
    'scaleMax': scaleMax,
    'scaleStyle': scaleStyle,
    'maxWordResponses': maxWordResponses,
    'answerLength': answerLength,
    'questionTimeSeconds': questionTimeSeconds,
    'backgroundImage': backgroundImage,
  };

  Map<String, dynamic> _fromModel(SlideModel model) {
    final config = model.configuration;
    final options = List<String>.from(config['options'] as List? ?? const []);
    final imageUrls = List<String>.from(
      config['optionImageUrls'] as List? ?? const [],
    ).take(options.length).toList();
    imageUrls.addAll(
      List<String>.filled(options.length - imageUrls.length, ''),
    );
    final correctOptions = List<int>.from(
      config['correctOptions'] as List? ?? const [],
    ).where((index) => index >= 0 && index < options.length).toList();
    return {
      'id': model.id,
      'order': model.order,
      'type': SlideTypePresentation.fromApi(model.type),
      'question': model.question,
      'options': options,
      'optionImageUrls': imageUrls,
      'correctOptions': correctOptions,
      'points': config['points'] as int? ?? 1,
      'allowMultiple': config['allowMultiple'] as bool? ?? false,
      'awardSpeedBonus': config['awardSpeedBonus'] as bool? ?? false,
      'showResults': config['showResults'] as bool? ?? true,
      'showLabels': config['showLabels'] as bool? ?? true,
      'scaleMin': config['scaleMin'] as int? ?? 1,
      'scaleMax': config['scaleMax'] as int? ?? 5,
      'scaleStyle': config['scaleStyle'] as String? ?? 'Numbers',
      'maxWordResponses': config['maxWordResponses'] as int? ?? 3,
      'answerLength':
          config['answerLength'] as String? ?? 'Long (up to 500 characters)',
      'questionTimeSeconds': config['questionTimeSeconds'] as int? ?? 0,
      'backgroundImage': config['backgroundImage'] as String?,
    };
  }

  Map<String, dynamic> _requestFor(Map<String, dynamic> slide, int order) => {
    'type': (slide['type'] as SlideType).apiValue,
    'question': slide['question'] as String,
    'configurationJson': jsonEncode({
      'options': slide['options'],
      'optionImageUrls': slide['optionImageUrls'],
      'correctOptions': slide['correctOptions'],
      'points': slide['points'],
      'allowMultiple': slide['allowMultiple'],
      'awardSpeedBonus': slide['awardSpeedBonus'],
      'showResults': slide['showResults'],
      'showLabels': slide['showLabels'],
      'scaleMin': slide['scaleMin'],
      'scaleMax': slide['scaleMax'],
      'scaleStyle': slide['scaleStyle'],
      'maxWordResponses': slide['maxWordResponses'],
      'answerLength': slide['answerLength'],
      'questionTimeSeconds': slide['questionTimeSeconds'],
      'backgroundImage': slide['backgroundImage'],
    }),
    'order': order,
  };

  void storeCurrentSlide() {
    if (slides.isNotEmpty && currentSlide < slides.length) {
      final current = slides[currentSlide];
      current.addAll(
        _capture()
          ..['id'] = current['id']
          ..['order'] = currentSlide,
      );
    }
  }

  Future<void> saveCurrentSlide() async {
    _saveTimer?.cancel();
    storeCurrentSlide();
    await _saveSlide(slides[currentSlide]);
  }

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
      ..addAll(
        (slide['options'] as List<String>).map(
          (text) => TextEditingController(text: text),
        ),
      );
    optionImageUrls = List<String>.from(
      slide['optionImageUrls'] as List<String>? ??
          List<String>.filled(options.length, ''),
    );
    correctOptions = List<int>.from(
      slide['correctOptions'] as List<int>? ?? const [],
    );
    points = slide['points'] as int? ?? 1;
    allowMultiple = slide['allowMultiple'] as bool;
    awardSpeedBonus = slide['awardSpeedBonus'] as bool? ?? false;
    showResults = slide['showResults'] as bool;
    showLabels = slide['showLabels'] as bool;
    scaleMin = slide['scaleMin'] as int;
    scaleMax = slide['scaleMax'] as int;
    scaleStyle = slide['scaleStyle'] as String;
    maxWordResponses = slide['maxWordResponses'] as int;
    answerLength = slide['answerLength'] as String;
    questionTimeSeconds = slide['questionTimeSeconds'] as int? ?? 0;
    backgroundImage = slide['backgroundImage'] as String?;
  }

  Future<void> addSlide() => _trackOperation(_addSlide());

  Future<void> _addSlide() async {
    storeCurrentSlide();
    final slide = {
      'id': null,
      'order': slides.length,
      'type': SlideType.multipleChoice,
      'question': '',
      'options': <String>['', ''],
      'optionImageUrls': <String>['', ''],
      'correctOptions': <int>[],
      'points': 1,
      'allowMultiple': false,
      'awardSpeedBonus': false,
      'showResults': true,
      'showLabels': true,
      'scaleMin': 1,
      'scaleMax': 5,
      'scaleStyle': 'Numbers',
      'maxWordResponses': 3,
      'answerLength': 'Long (up to 500 characters)',
      'questionTimeSeconds': 0,
      'backgroundImage': null,
    };
    slides.add(slide);
    currentSlide = slides.length - 1;
    _restore(slide);
    saveStatus = 'Saving';
    refresh();

    final id = presentationId;
    if (id == null || int.tryParse(id) == null) {
      saveStatus = 'Not connected';
      refresh();
      return;
    }

    final createTask = _createAndAssignId(id, slide);
    slide['_createTask'] = createTask;
    try {
      await createTask;
      slide.remove('_createTask');
      saveStatus = _saveTimer?.isActive == true
          ? 'Unsaved changes'
          : 'All changes saved';
    } catch (_) {
      slide.remove('_createTask');
      _mutationFailureVersion++;
      saveStatus = 'Save failed';
    }
    refresh();
  }

  Future<void> _ensureCreated(Map<String, dynamic> slide) async {
    if (slide['id'] is int) return;
    final pending = slide['_createTask'];
    if (pending is Future<void>) return pending;
    final id = presentationId;
    if (id == null || int.tryParse(id) == null) {
      throw StateError('No presentation is available for autosave.');
    }
    final task = _createAndAssignId(id, slide);
    slide['_createTask'] = task;
    await task;
  }

  Future<void> _createAndAssignId(
    String presentationId,
    Map<String, dynamic> slide,
  ) async {
    final created = await _enqueueApi(
      () => _api.createSlide(
        presentationId,
        _requestFor(slide, slides.indexOf(slide)),
      ),
    );

    // Store the server ID before the queued create completes so any pending
    // autosave waits for this ID and updates the same persisted slide.
    slide['id'] = created.id;
    refresh();
  }

  Future<void> _createSlide(Map<String, dynamic> slide) async {
    final id = presentationId;
    if (id == null || int.tryParse(id) == null) return;
    saveStatus = 'Saving';
    refresh();
    try {
      await _ensureCreated(slide);
      slide.remove('_createTask');
      final order = slides.indexOf(slide);
      if (order >= 0 && slide['order'] != order) {
        await _enqueueApi(
          () => _api.updateSlide(
            id,
            slide['id'] as int,
            _requestFor(slide, order),
          ),
        );
        slide['order'] = order;
      }
      saveStatus = _saveTimer?.isActive == true
          ? 'Unsaved changes'
          : 'All changes saved';
    } catch (_) {
      slide.remove('_createTask');
      _mutationFailureVersion++;
      saveStatus = 'Save failed';
    }
    refresh();
  }

  Future<void> _saveSlide(Map<String, dynamic> slide) async {
    final id = presentationId;
    if (id == null || int.tryParse(id) == null || !slides.contains(slide))
      return;
    saveStatus = 'Saving';
    refresh();
    try {
      final createTask = slide['_createTask'];
      if (createTask is Future<void>) await createTask;
      if (slide['id'] is! int) {
        throw StateError('Cannot save a slide that has not been created.');
      }
      if (!slides.contains(slide)) return;
      final order = slides.indexOf(slide);
      await _enqueueApi(
        () =>
            _api.updateSlide(id, slide['id'] as int, _requestFor(slide, order)),
      );
      slide['order'] = order;
      saveStatus = _saveTimer?.isActive == true
          ? 'Unsaved changes'
          : 'All changes saved';
    } catch (_) {
      _mutationFailureVersion++;
      saveStatus = 'Save failed';
    }
    refresh();
  }

  Future<void> removeSlide(int index) => _trackOperation(_removeSlide(index));

  Future<void> _removeSlide(int index) async {
    if (slides.length <= 1) return;
    _saveTimer?.cancel();
    final slide = slides[index];
    final id = presentationId;
    final deleteRequest = id != null && int.tryParse(id) != null
        ? _deleteFromServer(id, slide)
        : null;
    final removedCurrent = index == currentSlide;
    slides.removeAt(index);
    if (removedCurrent) {
      currentSlide = index.clamp(0, slides.length - 1).toInt();
      _restore(slides[currentSlide]);
    } else if (index < currentSlide) {
      currentSlide--;
    }
    refresh();

    if (deleteRequest == null) {
      saveStatus = 'Not connected';
      refresh();
      return;
    }
    saveStatus = 'Saving';
    refresh();
    try {
      await deleteRequest;
      saveStatus = 'All changes saved';
    } catch (_) {
      _mutationFailureVersion++;
      saveStatus = 'Save failed';
    }
    refresh();
  }

  /// Wait for outstanding editor mutations, then persist every remaining slide
  /// before creating a live-session snapshot.
  Future<void> saveAllSlides() async {
    if (!_slidesLoaded) {
      throw StateError(
        'Could not load presentation slides. Reload the editor before starting.',
      );
    }

    final failureVersion = _mutationFailureVersion;
    _saveTimer?.cancel();
    storeCurrentSlide();

    while (_pendingOperations.isNotEmpty) {
      await Future.wait(_pendingOperations.toList());
    }
    if (_mutationFailureVersion != failureVersion ||
        saveStatus == 'Save failed') {
      throw StateError(
        'Could not finish pending slide changes. Try again before starting.',
      );
    }

    for (final slide in List<Map<String, dynamic>>.of(slides)) {
      await _saveSlide(slide);
      if (saveStatus == 'Save failed') {
        throw StateError(
          'Could not save every slide before starting the session.',
        );
      }
    }

    await _apiQueue;
  }

  Future<void> _deleteFromServer(
    String presentationId,
    Map<String, dynamic> slide,
  ) async {
    final createTask = slide['_createTask'];
    if (createTask is Future<void>) await createTask;
    if (slide['id'] is! int) return;
    await _enqueueApi(
      () => _api.deleteSlide(presentationId, slide['id'] as int),
    );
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
    unawaited(_trackOperation(_saveSlideOrders()));
  }

  Future<void> _saveSlideOrders() async {
    if (int.tryParse(presentationId ?? '') == null) return;
    saveStatus = 'Saving';
    refresh();
    try {
      for (var i = 0; i < slides.length; i++) {
        final slide = slides[i];
        if (slide['id'] is int) {
          final id = presentationId;
          if (id == null) return;
          await _enqueueApi(
            () =>
                _api.updateSlide(id, slide['id'] as int, _requestFor(slide, i)),
          );
          slide['order'] = i;
        }
      }
      saveStatus = _saveTimer?.isActive == true
          ? 'Unsaved changes'
          : 'All changes saved';
    } catch (_) {
      _mutationFailureVersion++;
      saveStatus = 'Save failed';
    }
    refresh();
  }

  Map<String, dynamic> currentSnapshot() => _capture();

  void _dispose() {
    _saveTimer?.cancel();
    question.dispose();
    for (final option in options) {
      option.dispose();
    }
  }
}
