import '../core/browser_features.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/dhikr.dart';
import '../providers/settings_provider.dart';

class DhikrCard extends StatefulWidget {
  final Dhikr dhikr;
  final int index;

  /// Non-null only for custom (user-added) items.
  final VoidCallback? onDelete;

  /// Non-null only for built-in items — hides the dhikr from the list.
  final VoidCallback? onHide;

  const DhikrCard({
    super.key,
    required this.dhikr,
    required this.index,
    this.onDelete,
    this.onHide,
  });

  @override
  State<DhikrCard> createState() => _DhikrCardState();
}

class _DhikrCardState extends State<DhikrCard> {
  @override
  void initState() {
    super.initState();
    if (widget.index != 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        markTiming('first-dua-frame');
      }
    });
  }

  bool _showFazail = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();
    final item = widget.dhikr;
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final secondary = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: wide ? 17 : 15,
      height: 1.5,
      fontStyle: FontStyle.italic,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: wide ? 24 : 16),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: widget.index,
                child: const Tooltip(
                  message: 'Reorder supplication',
                  child: SizedBox(
                    width: 40,
                    height: 44,
                    child: Icon(Icons.drag_handle, size: 20),
                  ),
                ),
              ),
              Text(
                (widget.index + 1).toString().padLeft(2, '0'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Container(
                width: 1,
                height: 24,
                margin: EdgeInsets.symmetric(horizontal: wide ? 22 : 10),
                color: Theme.of(context).dividerTheme.color,
              ),
              Expanded(
                child: Text(
                  item.title,
                  style: TextStyle(
                    fontSize: wide ? 27 : 20,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.onSurface.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    '${item.repetitions}×',
                    semanticsLabel: 'Repeat ${item.repetitions} times',
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          item.arabicText,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: AppTheme.arabicStyle(
            fontSize: wide ? 34 : 27,
            fontFamily: settings.arabicFontFamily,
            color: colors.onSurface,
          ),
        ),
        if (settings.transliterationEnabled &&
            item.transliteration.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(item.transliteration, style: secondary),
        ],
        if (item.englishTranslation.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            item.englishTranslation,
            style: TextStyle(fontSize: wide ? 19 : 16, height: 1.55),
          ),
        ],
        if (item.reference.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            item.reference,
            style: secondary.copyWith(fontSize: wide ? 15 : 13),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            if (item.fazail.isNotEmpty)
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _showFazail = !_showFazail),
                    iconAlignment: IconAlignment.end,
                    icon: Icon(
                      _showFazail ? Icons.expand_less : Icons.chevron_right,
                      size: 20,
                    ),
                    label: Text(
                      _showFazail ? 'Hide Virtue' : 'Show Virtue (Fazilah)',
                    ),
                  ),
                ),
              ),
            if (item.fazail.isEmpty) const Spacer(),
            IconButton.outlined(
              onPressed: widget.onDelete ?? widget.onHide,
              tooltip: item.isCustom
                  ? 'Delete custom supplication'
                  : 'Hide supplication',
              icon: Icon(
                item.isCustom
                    ? Icons.delete_outline
                    : Icons.visibility_off_outlined,
                size: 19,
              ),
            ),
          ],
        ),
        if (_showFazail)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              item.fazail,
              style: const TextStyle(fontSize: 16, height: 1.55),
            ),
          ),
        const SizedBox(height: 18),
        const Divider(),
      ],
    );
  }
}
