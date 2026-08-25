import 'package:flutter/material.dart';
import '../design_system/tokens.dart';
import '../models/child.dart';
import '../providers/app_provider.dart';
import 'appearance_picker.dart';

class ChildEditorDialog extends StatefulWidget {
  final AppProvider provider;
  final Child? child;

  const ChildEditorDialog({super.key, required this.provider, this.child});

  @override
  State<ChildEditorDialog> createState() => _ChildEditorDialogState();
}

class _ChildEditorDialogState extends State<ChildEditorDialog> {
  late final TextEditingController _nameController;
  late String _emoji;
  late String _photoPath;
  late Color _color;

  bool get _isEditing => widget.child != null;

  @override
  void initState() {
    super.initState();
    final child = widget.child;
    _nameController = TextEditingController(text: child?.name ?? '');
    _emoji = child?.avatarUrl ?? '👶';
    _photoPath = child?.photoPath ?? '';
    _color = child?.color ?? AppTokens.kidPalette.first;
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
      title: Text(_isEditing ? 'Edit child' : 'Add child', style: AppTokens.titleLarge),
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
                  hintText: 'e.g., Alex',
                ),
              ),
              const SizedBox(height: AppTokens.spaceLg),
              AppearancePicker(
                emoji: _emoji,
                photoPath: _photoPath,
                color: _color,
                emojis: kidEmojis,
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
            if (name.isEmpty) return;
            if (_isEditing) {
              widget.provider.updateChild(
                widget.child!.copyWith(
                  name: name,
                  avatarUrl: _emoji,
                  photoPath: _photoPath,
                  colorArgb: _color.toARGB32(),
                ),
              );
            } else {
              widget.provider.addChild(
                Child(
                  name: name,
                  avatarUrl: _emoji,
                  photoPath: _photoPath,
                  colorArgb: _color.toARGB32(),
                ),
              );
            }
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_isEditing ? 'Child updated!' : 'Child added!'),
                backgroundColor: tokens.success,
              ),
            );
          },
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
