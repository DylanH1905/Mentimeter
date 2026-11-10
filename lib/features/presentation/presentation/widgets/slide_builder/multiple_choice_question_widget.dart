import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mentimeter/features/presentation/data/api/image_upload_api.dart';

import 'multiple_choice_config.dart';
import 'slide_builder_fields.dart';

class MultipleChoiceQuestionWidget extends StatefulWidget {
  const MultipleChoiceQuestionWidget({
    super.key,
    required this.config,
  });

  final MultipleChoiceConfig config;

  @override
  State<MultipleChoiceQuestionWidget> createState() =>
      _MultipleChoiceQuestionWidgetState();
}

class _MultipleChoiceQuestionWidgetState
    extends State<MultipleChoiceQuestionWidget> {
  final Set<int> _uploadingOptions = {};
  final ImagePicker _imagePicker = ImagePicker();
  final ImageUploadApi _imageUploadApi = ImageUploadApi();

  Future<void> _pickAndUploadImage(int index) async {
    if (_uploadingOptions.contains(index)) return;
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (image == null || !mounted) return;

      setState(() => _uploadingOptions.add(index));
      final url = await _imageUploadApi.uploadOptionImage(image);
      if (mounted) widget.config.onOptionImageChanged(index, url);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not upload image: $error')),
        );
      }
    } finally {
      if (mounted && _uploadingOptions.remove(index)) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(child: SlideBuilderFieldLabel('ANSWER OPTIONS')),
          Text(
            '${widget.config.options.length} options',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      ...List.generate(widget.config.options.length, (i) {
        final isCorrect = widget.config.correctOptions.contains(i);
        final imageUrl = i < widget.config.optionImageUrls.length
            ? widget.config.optionImageUrls[i]
            : '';
        final isUploading = _uploadingOptions.contains(i);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      String.fromCharCode(65 + i),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: widget.config.options[i],
                      onChanged: (_) => widget.config.onChanged(),
                      decoration: slideBuilderInputDecoration(
                        context,
                        'Option ${i + 1}',
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => widget.config.onCorrectOptionChanged(i),
                    icon: Icon(
                      isCorrect
                          ? (widget.config.allowMultiple
                                ? Icons.check_box
                                : Icons.check_circle)
                          : (widget.config.allowMultiple
                                ? Icons.check_box_outline_blank
                                : Icons.radio_button_unchecked),
                      size: 20,
                      color: isCorrect
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    tooltip: isCorrect
                        ? 'Correct answer'
                        : 'Mark as correct answer',
                  ),
                  IconButton(
                    onPressed: widget.config.options.length <= 2 ||
                            _uploadingOptions.isNotEmpty
                        ? null
                        : () => widget.config.onRemoveOption(i),
                    icon: const Icon(Icons.close, size: 18),
                    tooltip: 'Remove option',
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 34, top: 4),
                child: Row(
                  children: [
                    if (imageUrl.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          imageUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    TextButton.icon(
                      onPressed: isUploading
                          ? null
                          : () => _pickAndUploadImage(i),
                      icon: isUploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              imageUrl.isEmpty
                                  ? Icons.add_photo_alternate_outlined
                                  : Icons.edit_outlined,
                              size: 17,
                            ),
                      label: Text(
                        isUploading
                            ? 'Uploading...'
                            : imageUrl.isEmpty
                            ? 'Add image'
                            : 'Change image',
                      ),
                    ),
                    if (imageUrl.isNotEmpty)
                      IconButton(
                        onPressed: isUploading
                            ? null
                            : () =>
                                  widget.config.onOptionImageChanged(i, ''),
                        icon: const Icon(Icons.delete_outline, size: 19),
                        tooltip: 'Remove image',
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
      TextButton.icon(
        onPressed: widget.config.onAddOption,
        icon: const Icon(Icons.add, size: 17),
        label: const Text('Add option'),
      ),
      const Divider(height: 22),
      SlideBuilderToggleRow(
        icon: Icons.check_circle_outline,
        label: 'Allow multiple selections',
        value: widget.config.allowMultiple,
        onChanged: widget.config.onAllowMultipleChanged,
      ),
      const SizedBox(height: 12),
      SlideBuilderToggleRow(
        icon: Icons.bolt_outlined,
        label: 'Give more points for faster answers',
        value: widget.config.awardSpeedBonus,
        onChanged: widget.config.onAwardSpeedBonusChanged,
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          const Expanded(child: Text('Points for a correct answer')),
          SizedBox(
            width: 88,
            child: _PointsField(
              points: widget.config.points,
              onChanged: widget.config.onPointsChanged,
            ),
          ),
        ],
      ),
    ],
  );
}

class _PointsField extends StatefulWidget {
  const _PointsField({required this.points, required this.onChanged});

  final int points;
  final ValueChanged<int> onChanged;

  @override
  State<_PointsField> createState() => _PointsFieldState();
}

class _PointsFieldState extends State<_PointsField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.points.toString());
  }

  @override
  void didUpdateWidget(covariant _PointsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.points != oldWidget.points &&
        _controller.text != widget.points.toString()) {
      _controller.text = widget.points.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    onChanged: (value) {
      final parsed = int.tryParse(value);
      if (parsed != null) widget.onChanged(parsed);
    },
    decoration: slideBuilderInputDecoration(context, '100'),
  );
}
