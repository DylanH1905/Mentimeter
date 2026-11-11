import 'package:flutter/material.dart';

class HostMultipleChoiceWidget extends StatelessWidget {
  const HostMultipleChoiceWidget({
    super.key,
    required this.options,
    required this.optionImageUrls,
  });

  final List options;
  final List optionImageUrls;

  @override
  Widget build(BuildContext context) => Column(
    children: options.asMap().entries.map((entry) {
      final imageUrl = entry.key < optionImageUrls.length
          ? optionImageUrls[entry.key]
          : null;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            leading: CircleAvatar(child: Text('${entry.key + 1}')),
            title: Text(entry.value.toString()),
            subtitle: imageUrl is String && imageUrl.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Image.network(
                      imageUrl,
                      height: 100,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
                  )
                : null,
          ),
        ),
      );
    }).toList(),
  );
}
