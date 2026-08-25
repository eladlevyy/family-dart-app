import 'package:flutter/material.dart';
import '../design_system/tokens.dart';
import '../services/avatar_storage.dart';
import 'child_avatar.dart';

const kidEmojis = ['👶', '👦', '👧', '🧒', '🧑', '🦸', '🦹', '🧙', '🧝', '🧞', '🤖', '👽', '🐶', '🐱', '🦊', '🐼'];
const parentEmojis = ['🧑', '👩', '👨', '👪', '🦸', '🧔', '👵', '👴', '🧙', '🧑‍🍳', '🧑‍🚀', '😎'];

class AppearancePicker extends StatelessWidget {
  final String emoji;
  final String? photoPath;
  final Color color;
  final List<String> emojis;
  final ValueChanged<String> onEmojiChanged;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<String> onPhotoPicked;
  final VoidCallback onPhotoCleared;

  const AppearancePicker({
    super.key,
    required this.emoji,
    required this.photoPath,
    required this.color,
    required this.emojis,
    required this.onEmojiChanged,
    required this.onColorChanged,
    required this.onPhotoPicked,
    required this.onPhotoCleared,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: ProfileAvatar(
            emoji: emoji,
            photoPath: photoPath,
            color: color,
            radius: 40,
          ),
        ),
        const SizedBox(height: AppTokens.spaceLg),
        Text('Color', style: AppTokens.titleSmall),
        const SizedBox(height: AppTokens.spaceSm),
        Wrap(
          spacing: AppTokens.spaceSm,
          runSpacing: AppTokens.spaceSm,
          children: AppTokens.kidPalette.map((swatch) {
            final selected = swatch.toARGB32() == color.toARGB32();
            return GestureDetector(
              onTap: () => onColorChanged(swatch),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? tokens.textPrimary : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppTokens.spaceLg),
        Text('Image', style: AppTokens.titleSmall),
        const SizedBox(height: AppTokens.spaceSm),
        Wrap(
          spacing: AppTokens.spaceSm,
          runSpacing: AppTokens.spaceSm,
          children: emojis.map((item) {
            final selected = item == emoji && !AvatarStorage.fileExists(photoPath);
            return GestureDetector(
              onTap: () {
                onPhotoCleared();
                onEmojiChanged(item);
              },
              child: Container(
                padding: const EdgeInsets.all(AppTokens.spaceSm),
                decoration: BoxDecoration(
                  color: selected ? color.withValues(alpha: 0.2) : tokens.card,
                  border: Border.all(
                    color: selected ? color : tokens.divider,
                    width: selected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Text(item, style: const TextStyle(fontSize: 28)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppTokens.spaceMd),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final path = await AvatarStorage.pickAndSave(
                    DateTime.now().millisecondsSinceEpoch.toString(),
                  );
                  if (path != null) onPhotoPicked(path);
                },
                icon: const Icon(Icons.photo_outlined),
                label: const Text('Choose photo'),
              ),
            ),
            if (AvatarStorage.fileExists(photoPath)) ...[
              const SizedBox(width: AppTokens.spaceSm),
              IconButton(
                tooltip: 'Remove photo',
                onPressed: onPhotoCleared,
                icon: Icon(Icons.hide_image_outlined, color: tokens.error),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
