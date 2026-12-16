import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_x.dart';
import '../../core/theme/app_spacing.dart';
import '../gallery/gallery_service.dart';

// The album's name; '' to drop the album, null when dismissed.
// removeLabel names the drop action (default: "Don't add to an album").
Future<String?> showAlbumSheet(
  BuildContext context, {
  String? initial,
  String? removeLabel,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _AlbumSheet(initial: initial, removeLabel: removeLabel),
  );
}

final _albumNamesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.read(galleryServiceProvider).albumNames(),
);

class _AlbumSheet extends ConsumerStatefulWidget {
  const _AlbumSheet({this.initial, this.removeLabel});

  final String? initial;
  final String? removeLabel;

  @override
  ConsumerState<_AlbumSheet> createState() => _AlbumSheetState();
}

class _AlbumSheetState extends ConsumerState<_AlbumSheet> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    final names = ref.watch(_albumNamesProvider).value ?? const <String>[];
    final android = context.theme.platform == TargetPlatform.android;
    final typed = _name.text.trim();

    return Padding(
      // Stay above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.albumAdd,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.albumSheetHint,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _done(),
                decoration: InputDecoration(
                  labelText: l10n.albumSheetField,
                  hintText: l10n.albumSheetExample,
                ),
              ),
              if (names.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in names)
                      ChoiceChip(
                        label: Text(name),
                        selected: name == typed,
                        onSelected: (_) => setState(() {
                          _name.text = name;
                          _name.selection = TextSelection.collapsed(
                            offset: name.length,
                          );
                        }),
                      ),
                  ],
                ),
              ],
              if (android && typed.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.albumSheetAndroidNote(typed),
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.secondaryLabel,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: typed.isEmpty ? null : _done,
                child: Text(l10n.albumSheetDone),
              ),
              if (widget.initial != null)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(''),
                  child: Text(
                    widget.removeLabel ?? l10n.albumRemove,
                    style: TextStyle(color: palette.tertiaryLabel),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
