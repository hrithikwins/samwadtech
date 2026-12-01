import 'package:flutter/material.dart';
import '../../../../core/theme/dharma_typography.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

class EmojiReactionPicker extends StatelessWidget {
  final void Function(String emoji) onReaction;

  static const _emojis = [
    '\u{2764}\u{FE0F}',
    '\u{1F44D}',
    '\u{1F44E}',
    '\u{1F600}',
    '\u{1F62E}',
    '\u{1F622}',
    '\u{1F632}',
    '\u{1F44F}',
    '\u{1F525}',
    '\u{1F389}',
    '\u{1F64F}',
    '\u{1F4AA}',
  ];

  const EmojiReactionPicker({super.key, required this.onReaction});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _emojis.map((emoji) {
          return GestureDetector(
            onTap: () => onReaction(emoji),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class ReactionDisplay extends StatelessWidget {
  final List<Map<String, dynamic>> reactions;
  final bool isMe;

  const ReactionDisplay({
    super.key,
    required this.reactions,
    this.isMe = false,
  });

  @override
  Widget build(BuildContext context) {
    if (reactions.isEmpty) return const SizedBox.shrink();

    final grouped = <String, int>{};
    for (final r in reactions) {
      final emoji = r['emoji'] as String? ?? '\u{2764}\u{FE0F}';
      grouped[emoji] = (grouped[emoji] ?? 0) + 1;
    }

    return Padding(
      padding: EdgeInsets.only(top: 2, right: isMe ? 0 : 12, left: isMe ? 12 : 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: grouped.entries.map((e) {
            return Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Text(
                '${e.key}${e.value > 1 ? e.value.toString() : ''}',
                style: DharmaTypography.caption(fontSize: 12),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
