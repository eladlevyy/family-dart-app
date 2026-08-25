import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/child.dart';
import '../providers/app_provider.dart';
import '../services/family_cloud.dart';

class FamilyPairingSection extends StatelessWidget {
  const FamilyPairingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final settings = provider.settings;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!settings.isPaired) ...[
              const Text(
                'Use this so a parent phone and a child phone can notify each other. Create a family code on the parent phone, then join it on the child’s phone.',
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _createFamily(context, provider),
                icon: const Icon(Icons.home_outlined),
                label: const Text('This is a parent phone — create family code'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _joinFamily(context, provider),
                icon: const Icon(Icons.child_care_outlined),
                label: const Text('This is a child phone — join with a code'),
              ),
            ] else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  settings.isChildDevice ? Icons.child_care : Icons.verified_user_outlined,
                ),
                title: Text(
                  settings.isChildDevice
                      ? 'This phone is a child device'
                      : 'This phone is a parent device',
                ),
                subtitle: Text(
                  settings.isChildDevice
                      ? 'Family code ${settings.pairCode}'
                      : 'Share this code with the child’s phone: ${settings.pairCode}',
                ),
              ),
              if (settings.isParentDevice)
                SelectableText(
                  settings.pairCode,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _createFamily(BuildContext context, AppProvider provider) async {
    try {
      await provider.createParentDevice();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Family code ${provider.settings.pairCode}. Enter it on the child’s phone.'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create family: $error')),
      );
    }
  }

  Future<void> _joinFamily(BuildContext context, AppProvider provider) async {
    final codeController = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join family'),
        content: TextField(
          controller: codeController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Family code',
            hintText: 'ABC123',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, codeController.text.trim()),
            child: const Text('Next'),
          ),
        ],
      ),
    );
    if (code == null || code.isEmpty || !context.mounted) return;

    List<Child> children;
    try {
      children = await FamilyCloud.previewFamily(code);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not find that family: $error')),
      );
      return;
    }
    if (children.isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create the family code on the parent phone first, then add kids there.'),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    Child selected = children.first;
    final child = await showDialog<Child>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Which child is this phone?'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return DropdownButton<Child>(
              isExpanded: true,
              value: children.contains(selected) ? selected : children.first,
              items: children
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: Text('${item.avatarUrl} ${item.name}'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => selected = value);
              },
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, selected),
            child: const Text('Join'),
          ),
        ],
      ),
    );
    if (child == null || !context.mounted) return;
    try {
      await provider.joinChildDevice(pairCode: code, childId: child.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('This phone will get new chores for ${child.name}.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not join: $error')),
      );
    }
  }
}
