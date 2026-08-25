import 'package:flutter/material.dart';
import '../design_system/tokens.dart';
import '../providers/app_provider.dart';
import 'appearance_picker.dart';

class ParentLookDialog extends StatefulWidget {
  final AppProvider provider;

  const ParentLookDialog({super.key, required this.provider});

  @override
  State<ParentLookDialog> createState() => _ParentLookDialogState();
}

class _ParentLookDialogState extends State<ParentLookDialog> {
  late final TextEditingController _nameController;
  late String _emoji;
  late String _photoPath;
  late Color _color;

  @override
  void initState() {
    super.initState();
    final settings = widget.provider.settings;
    _nameController = TextEditingController(text: settings.parentName);
    _emoji = settings.parentAvatar;
    _photoPath = settings.parentPhotoPath;
    _color = settings.parentColor;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AlertDialog(
      title: Text('Parent look', style: AppTokens.titleLarge),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g., Mom, Dad, Alex',
                ),
              ),
              const SizedBox(height: AppTokens.spaceLg),
              AppearancePicker(
                emoji: _emoji,
                photoPath: _photoPath,
                color: _color,
                emojis: parentEmojis,
                onEmojiChanged: (value) => setState(() => _emoji = value),
                onColorChanged: (value) => setState(() => _color = value),
                onPhotoPicked: (value) => setState(() => _photoPath = value),
                onPhotoCleared: () => setState(() => _photoPath = ''),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            widget.provider.updateSettings(
              widget.provider.settings.copyWith(
                parentName: name.isEmpty ? 'Parent' : name,
                parentAvatar: _emoji,
                parentPhotoPath: _photoPath,
                parentColorArgb: _color.toARGB32(),
              ),
            );
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Parent look saved'),
                backgroundColor: tokens.success,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
