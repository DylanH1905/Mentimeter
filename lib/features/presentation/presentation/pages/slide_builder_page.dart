import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import '../widgets/slide_builder/slide_builder_preview.dart';
import '../widgets/slide_builder/slide_builder_top_bar.dart';
import '../widgets/slide_builder/multiple_choice_question_widget.dart';
import '../widgets/slide_builder/word_cloud_question_widget.dart';
import '../widgets/slide_builder/rating_scale_question_widget.dart';
import '../widgets/slide_builder/open_ended_question_widget.dart';
import '../widgets/slide_builder/slide_builder_fields.dart';

enum _SlideType { multipleChoice, wordCloud, scale, openEnded }

extension on _SlideType {
  String get title => switch (this) {
        _SlideType.multipleChoice => 'Multiple Choice',
        _SlideType.wordCloud => 'Word Cloud',
        _SlideType.scale => 'Rating / Scale',
        _SlideType.openEnded => 'Open-ended',
      };
  String get subtitle => switch (this) {
        _SlideType.multipleChoice => 'Choose one or more answers',
        _SlideType.wordCloud => 'Collect short, memorable responses',
        _SlideType.scale => 'Measure opinions on a scale',
        _SlideType.openEnded => 'Invite a written response',
      };
  IconData get icon => switch (this) {
        _SlideType.multipleChoice => Icons.checklist_rounded,
        _SlideType.wordCloud => Icons.cloud_outlined,
        _SlideType.scale => Icons.tune_rounded,
        _SlideType.openEnded => Icons.notes_rounded,
      };
}

class SlideBuilderPage extends StatefulWidget {
  const SlideBuilderPage({super.key, this.presentationId, this.presentationName});

  final String? presentationId;
  final String? presentationName;

  @override
  State<SlideBuilderPage> createState() => _SlideBuilderPageState();
}

class _SlideBuilderPageState extends State<SlideBuilderPage> {
  _SlideType _type = _SlideType.multipleChoice;
  final _question = TextEditingController(text: 'What helps you do your best work?');
  final _options = <TextEditingController>[
    TextEditingController(text: 'A clear goal'),
    TextEditingController(text: 'Time to focus'),
    TextEditingController(text: 'A great team'),
  ];
  bool _allowMultiple = false;
  bool _showResults = true;
  bool _showLabels = true;
  int _scaleMin = 1;
  int _scaleMax = 5;
  String _scaleStyle = 'Numbers';
  int _maxWordResponses = 3;
  String _answerLength = 'Long (up to 500 characters)';
  bool _showMobilePreview = false;

  @override
  void dispose() {
    _question.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addSlide,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add slide'),
          tooltip: 'Add slide',
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        body: SafeArea(
          child: Column(children: [
            SlideBuilderTopBar(
              presentationName: widget.presentationName ?? 'Untitled presentation',
              onDone: _save,
            ),
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) {
                final compact = constraints.maxWidth < 900;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 18 : 32,
                    compact ? 18 : 32,
                    compact ? 18 : 32,
                    compact ? 112 : 32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1320),
                      child: compact
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _mobileModeSwitch(context),
                                const SizedBox(height: 18),
                                if (_showMobilePreview) _preview() else _editor(context),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(width: 390, child: _editor(context)),
                                const SizedBox(width: 32),
                                Expanded(child: _preview()),
                              ],
                            ),
                    ),
                  ),
                );
              }),
            ),
          ]),
        ),
      );

  Widget _mobileModeSwitch(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Row(children: [
          _mobileModeButton(
            context: context,
            label: 'Build',
            icon: Icons.edit_outlined,
            selected: !_showMobilePreview,
            onTap: () => setState(() => _showMobilePreview = false),
          ),
          _mobileModeButton(
            context: context,
            label: 'Preview',
            icon: Icons.visibility_outlined,
            selected: _showMobilePreview,
            onTap: () => setState(() => _showMobilePreview = true),
          ),
        ]),
      );

  Widget _mobileModeButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) => Expanded(
        child: Material(
          color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon,
                      size: 17,
                      color: selected ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(width: 7),
                  Text(label,
                      style: TextStyle(
                        color: selected ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      )),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _editor(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SLIDE 1', style: TextStyle(fontSize: 12, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Text('Build your question', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 5),
          Text('Choose a format, then make it your own.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 22),
          _panel(context: context, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SlideBuilderFieldLabel('QUESTION TYPE'),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: _SlideType.values.map((type) => _typeChip(context, type)).toList()),
            const SizedBox(height: 20),
            const SlideBuilderFieldLabel('YOUR QUESTION'),
            const SizedBox(height: 8),
            TextField(controller: _question, maxLines: 3, minLines: 2, onChanged: (_) => setState(() {}), decoration: _inputDecoration(context, 'Ask your audience a question')),
          ])),
          const SizedBox(height: 14),
          _panel(context: context, child: _typeSettings()),
          const SizedBox(height: 14),
          _panel(context: context, child: _toggleRow(Icons.visibility_outlined, 'Show results to audience', _showResults, (v) => setState(() => _showResults = v))),
        ],
      );

  Widget _typeChip(BuildContext context, _SlideType type) {
    final colors = Theme.of(context).colorScheme;
    final selected = _type == type;
    return InkWell(
      onTap: () => setState(() => _type = type),
      borderRadius: BorderRadius.circular(11),
      child: Container(
        width: 164,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
        decoration: BoxDecoration(color: selected ? colors.secondaryContainer : colors.surface, borderRadius: BorderRadius.circular(11), border: Border.all(color: selected ? colors.primary : colors.outlineVariant, width: selected ? 1.5 : 1)),
        child: Row(children: [Icon(type.icon, size: 18, color: selected ? colors.primary : colors.onSurfaceVariant), const SizedBox(width: 8), Flexible(child: Text(type.title, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? colors.onSecondaryContainer : colors.onSurface)))]),
      ),
    );
  }

  Widget _typeSettings() => switch (_type) {
        _SlideType.multipleChoice => MultipleChoiceQuestionWidget(
            options: _options,
            allowMultiple: _allowMultiple,
            onChanged: () => setState(() {}),
            onAllowMultipleChanged: (value) => setState(() => _allowMultiple = value),
            onAddOption: () => setState(() => _options.add(TextEditingController())),
            onRemoveOption: (index) => setState(() => _options.removeAt(index).dispose()),
          ),
        _SlideType.wordCloud => WordCloudQuestionWidget(
            maxResponses: _maxWordResponses,
            onMaxResponsesChanged: (value) => setState(() => _maxWordResponses = value ?? 3),
          ),
        _SlideType.scale => RatingScaleQuestionWidget(
            minimum: _scaleMin,
            maximum: _scaleMax,
            style: _scaleStyle,
            showLabels: _showLabels,
            onMinimumChanged: (value) => setState(() { _scaleMin = value; if (_scaleMax <= value) _scaleMax = value + 1; }),
            onMaximumChanged: (value) => setState(() { _scaleMax = value; if (_scaleMin >= value) _scaleMin = value - 1; }),
            onStyleChanged: (value) => setState(() => _scaleStyle = value ?? 'Numbers'),
            onShowLabelsChanged: (value) => setState(() => _showLabels = value),
          ),
        _SlideType.openEnded => OpenEndedQuestionWidget(
            answerLength: _answerLength,
            onAnswerLengthChanged: (value) => setState(() => _answerLength = value ?? _answerLength),
          ),
      };

  Widget _preview() => SlideBuilderPreview(
        type: _type.title,
        question: _question.text,
        options: _options.map((option) => option.text).toList(),
        allowMultiple: _allowMultiple,
        showResults: _showResults,
        showLabels: _showLabels,
        scaleMin: _scaleMin,
        scaleMax: _scaleMax,
        scaleStyle: _scaleStyle,
      );

  Widget _toggleRow(IconData icon, String label, bool value, ValueChanged<bool> onChanged) => SlideBuilderToggleRow(icon: icon, label: label, value: value, onChanged: onChanged);
  Widget _panel({required BuildContext context, required Widget child}) => Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant), boxShadow: [BoxShadow(color: Theme.of(context).brightness == Brightness.dark ? Colors.transparent : AppColors.shadow, blurRadius: 14, offset: const Offset(0, 4))]), child: child);
  InputDecoration _inputDecoration(BuildContext context, String hint) => slideBuilderInputDecoration(context, hint);
  void _addSlide() => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Slide added to your presentation.')));
  void _save() => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Slide saved.')));
}
