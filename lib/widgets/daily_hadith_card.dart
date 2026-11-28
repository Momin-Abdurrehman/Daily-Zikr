import '../core/browser_features.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/hadith.dart';
import '../providers/hadith_provider.dart';
import '../providers/settings_provider.dart';

class DailyHadithCard extends StatelessWidget {
  const DailyHadithCard({super.key});

  @override
  Widget build(BuildContext context) {
    final hadith = context.watch<HadithProvider>().todaysHadith;
    final font = context.watch<SettingsProvider>().arabicFontFamily;
    final colors = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? colors.outlineVariant : const Color(0xffd6cec1);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: dark ? colors.surfaceContainerLow : const Color(0xfffbf8f3),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(wide ? 24 : 18),
      ),
      child: CustomPaint(
        painter: _CornerPattern(border),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 48 : 20,
            vertical: wide ? 30 : 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Hadees of the Day',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'SourceSerif4',
                    fontSize: wide ? 41 : 31,
                    fontWeight: FontWeight.w600,
                    height: 1.12,
                    letterSpacing: -1.5,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 42, child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 19,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 42, child: Divider()),
                ],
              ),
              if (hadith != null)
                _Passage(
                  key: ValueKey(hadith.id),
                  hadith: hadith,
                  font: font,
                  wide: wide,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Passage extends StatefulWidget {
  const _Passage({
    super.key,
    required this.hadith,
    required this.font,
    required this.wide,
  });
  final Hadith hadith;
  final String font;
  final bool wide;

  @override
  State<_Passage> createState() => _PassageState();
}

class _PassageState extends State<_Passage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        markTiming('hadees-frame');
      }
    });
  }

  bool expanded = false;
  static const previewLines = 2;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hadith = widget.hadith;
    final base = DefaultTextStyle.of(context).style;
    final arabic = base.merge(
      AppTheme.arabicStyle(
        fontFamily: widget.font,
        fontSize: widget.wide ? 41 : 30,
        color: colors.primary,
      ),
    );
    final english = base.merge(
      TextStyle(
        fontFamily: 'SourceSerif4',
        height: 1.45,
        fontSize: widget.wide ? 23 : 18,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        bool overflows(String text, TextStyle style, TextDirection direction) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: direction,
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: previewLines,
            ellipsis: '…',
          )..layout(maxWidth: constraints.maxWidth);
          final result = painter.didExceedMaxLines;
          painter.dispose();
          return result;
        }

        final long =
            overflows(hadith.arabicText, arabic, TextDirection.rtl) ||
            overflows(hadith.englishTranslation, english, TextDirection.ltr);
        final collapsed = long && !expanded;
        final lines = collapsed ? previewLines : null;
        final overflow = collapsed
            ? TextOverflow.ellipsis
            : TextOverflow.visible;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                hadith.arabicText,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: arabic,
                maxLines: lines,
                overflow: overflow,
              ),
            ),
            Text(
              hadith.englishTranslation,
              textAlign: TextAlign.center,
              style: english,
              maxLines: lines,
              overflow: overflow,
            ),
            const SizedBox(height: 8),
            Text(
              [
                hadith.narrator,
                hadith.reference,
              ].where((s) => s.isNotEmpty).join(' · '),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
            if (long)
              Center(
                child: Semantics(
                  expanded: expanded,
                  child: TextButton.icon(
                    onPressed: () => setState(() => expanded = !expanded),
                    icon: Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                    ),
                    label: Text(expanded ? 'Show less' : 'Read full Hadees'),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Interlocking eight-point rosettes fade into the paper at both upper corners.
class _CornerPattern extends CustomPainter {
  const _CornerPattern(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final extent = math.min(195.0, size.width * .25);
    for (final mirror in [false, true]) {
      canvas.save();
      if (mirror) {
        canvas.translate(size.width, 0);
        canvas.scale(-1, 1);
      }
      canvas.scale(extent / 180);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader =
            RadialGradient(
              colors: [
                color.withValues(alpha: .85),
                color.withValues(alpha: .40),
                color.withValues(alpha: 0),
              ],
              stops: const [0, .54, 1],
            ).createShader(
              Rect.fromCircle(center: const Offset(20, 14), radius: 165),
            );
      for (int row = -1; row < 4; row++) {
        for (int col = -1; col < 4; col++) {
          final center = Offset(34 + col * 63.0, 28 + row * 63.0);
          final star = Path();
          for (int i = 0; i < 16; i++) {
            final angle = i * math.pi / 8;
            final radius = i.isEven ? 31.5 : 17.0;
            final point =
                center + Offset(math.cos(angle), math.sin(angle)) * radius;
            if (i == 0) {
              star.moveTo(point.dx, point.dy);
            } else {
              star.lineTo(point.dx, point.dy);
            }
          }
          canvas.drawPath(star..close(), paint);
          canvas.drawRect(
            Rect.fromCenter(center: center, width: 44.5, height: 44.5),
            paint,
          );
          final diamond = Path()
            ..addPolygon([
              center + const Offset(0, -31.5),
              center + const Offset(31.5, 0),
              center + const Offset(0, 31.5),
              center + const Offset(-31.5, 0),
            ], true);
          canvas.drawPath(diamond, paint);
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CornerPattern oldDelegate) => oldDelegate.color != color;
}
