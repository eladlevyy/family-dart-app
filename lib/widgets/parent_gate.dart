import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../design_system/tokens.dart';
import '../providers/app_provider.dart';

class ParentGate {
  static Future<bool> ensurePin(BuildContext context, AppProvider provider) async {
    if (provider.settings.hasParentPin) return true;
    final pin = await _showPinSheet(
      context,
      title: 'Create parent PIN',
      subtitle: 'Kids will need this PIN to leave child view. Choose 4 digits.',
      confirm: true,
    );
    if (pin == null) return false;
    await provider.updateSettings(provider.settings.copyWith(parentPin: pin));
    return true;
  }

  static Future<bool> unlock(BuildContext context, AppProvider provider) async {
    if (!provider.settings.hasParentPin) {
      return ensurePin(context, provider);
    }
    final pin = await _showPinSheet(
      context,
      title: 'Parents only',
      subtitle: 'Enter the parent PIN to go back.',
      expectedPin: provider.settings.parentPin,
    );
    return pin != null;
  }

  static Future<void> changePin(BuildContext context, AppProvider provider) async {
    if (provider.settings.hasParentPin) {
      final ok = await unlock(context, provider);
      if (!ok) return;
    }
    if (!context.mounted) return;
    final pin = await _showPinSheet(
      context,
      title: provider.settings.hasParentPin ? 'New parent PIN' : 'Create parent PIN',
      subtitle: 'Enter 4 digits, then enter them again.',
      confirm: true,
    );
    if (pin == null) return;
    await provider.updateSettings(provider.settings.copyWith(parentPin: pin));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Parent PIN saved'),
          backgroundColor: context.tokens.success,
        ),
      );
    }
  }

  static Future<String?> _showPinSheet(
    BuildContext context, {
    required String title,
    required String subtitle,
    bool confirm = false,
    String? expectedPin,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      showDragHandle: true,
      builder: (context) => _PinPad(
        title: title,
        subtitle: subtitle,
        confirm: confirm,
        expectedPin: expectedPin,
      ),
    );
  }
}

class _PinPad extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool confirm;
  final String? expectedPin;

  const _PinPad({
    required this.title,
    required this.subtitle,
    required this.confirm,
    this.expectedPin,
  });

  @override
  State<_PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<_PinPad> {
  String _first = '';
  String _current = '';
  bool _confirming = false;
  String? _error;

  void _tap(String digit) {
    if (_current.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() {
      _current += digit;
      _error = null;
    });
    if (_current.length == 4) {
      _onComplete();
    }
  }

  void _backspace() {
    if (_current.isEmpty) return;
    setState(() => _current = _current.substring(0, _current.length - 1));
  }

  void _onComplete() {
    if (widget.expectedPin != null) {
      if (_current == widget.expectedPin) {
        Navigator.pop(context, _current);
        return;
      }
      setState(() {
        _error = 'Wrong PIN. Try again.';
        _current = '';
      });
      return;
    }
    if (!widget.confirm) {
      Navigator.pop(context, _current);
      return;
    }
    if (!_confirming) {
      setState(() {
        _first = _current;
        _current = '';
        _confirming = true;
      });
      return;
    }
    if (_current != _first) {
      setState(() {
        _error = 'PINs did not match. Try again.';
        _first = '';
        _current = '';
        _confirming = false;
      });
      return;
    }
    Navigator.pop(context, _current);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final prompt = _confirming ? 'Enter the same PIN again' : widget.subtitle;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_rounded, color: tokens.primary, size: AppTokens.iconXl),
            const SizedBox(height: AppTokens.spaceSm),
            Text(widget.title, style: AppTokens.titleLarge),
            const SizedBox(height: AppTokens.spaceXs),
            Text(
              prompt,
              textAlign: TextAlign.center,
              style: AppTokens.bodyMedium.copyWith(color: tokens.textMuted),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final filled = i < _current.length;
                return Container(
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? tokens.primary : tokens.divider,
                  ),
                );
              }),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppTokens.spaceSm),
              Text(_error!, style: AppTokens.bodySmall.copyWith(color: tokens.error)),
            ],
            const SizedBox(height: AppTokens.spaceLg),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['', '0', 'del'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: row.map((key) {
                    if (key.isEmpty) return const SizedBox(width: 72, height: 56);
                    if (key == 'del') {
                      return SizedBox(
                        width: 72,
                        height: 56,
                        child: IconButton(
                          onPressed: _backspace,
                          icon: Icon(Icons.backspace_outlined, color: tokens.textPrimary),
                        ),
                      );
                    }
                    return SizedBox(
                      width: 72,
                      height: 56,
                      child: FilledButton.tonal(
                        onPressed: () => _tap(key),
                        child: Text(key, style: AppTokens.headlineSmall),
                      ),
                    );
                  }).toList(),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
