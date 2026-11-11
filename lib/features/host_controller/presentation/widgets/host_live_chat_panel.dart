import 'package:flutter/material.dart';

import '../../domain/entities/live_entity.dart';

class HostLiveChatPanel extends StatelessWidget {
  const HostLiveChatPanel({
    super.key,
    required this.messages,
    this.width = 300,
  });

  final List<LiveChatMessage> messages;
  final double width;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF29372E),
    elevation: 12,
    borderRadius: BorderRadius.circular(14),
    child: SizedBox(
      width: width,
      height: 360,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Audience chat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${messages.length}',
                  style: const TextStyle(color: Colors.white60),
                ),
              ],
            ),
            const Divider(color: Colors.white24),
            Expanded(
              child: messages.isEmpty
                  ? const Center(
                      child: Text(
                        'No messages yet.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.name,
                                style: const TextStyle(
                                  color: Color(0xFFD8F078),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                message.content,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}
