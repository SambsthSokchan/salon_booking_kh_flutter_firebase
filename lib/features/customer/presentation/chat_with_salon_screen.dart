import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/mock_salon_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_top_bar.dart';

class ChatWithSalonScreen extends ConsumerStatefulWidget {
  const ChatWithSalonScreen({
    super.key,
    required this.threadId,
    this.isOwnerView = false,
  });

  final String threadId;
  final bool isOwnerView;

  @override
  ConsumerState<ChatWithSalonScreen> createState() =>
      _ChatWithSalonScreenState();
}

class _ChatWithSalonScreenState extends ConsumerState<ChatWithSalonScreen> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    ref.read(appDataProvider.notifier).sendMessage(
          threadId: widget.threadId,
          text: text,
          isFromCustomer: !widget.isOwnerView,
        );
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataProvider);
    final thread =
        data.chatThreads.where((t) => t.id == widget.threadId).firstOrNull ??
            data.chatThreads.firstOrNull;
    final messages = data.chatMessages
        .where((m) => m.threadId == (thread?.id ?? widget.threadId))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar(
        title: thread == null
            ? 'សារ'
            : (widget.isOwnerView ? thread.customerName : thread.salonNameKm),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, i) {
                final m = messages[i];
                final isMe =
                    widget.isOwnerView ? !m.isFromCustomer : m.isFromCustomer;
                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: isMe
                          ? AppColors.primarySoft
                          : AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppColors.radiusMd),
                      border: Border.all(
                        color: isMe
                            ? AppColors.outlineVariant
                            : AppColors.outline,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.text, style: AppTypography.bodyMedium),
                        const SizedBox(height: 4),
                        Text(m.timeLabel, style: AppTypography.labelSmall),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              border: Border(top: BorderSide(color: AppColors.outline)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: const InputDecoration(
                        hintText: 'សរសេរសារ...',
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: _send,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                    ),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
