import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:hijri/hijri_calendar.dart';
import '../core/theme.dart';
import '../providers/adhkar_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/daily_hadith_card.dart';
import '../core/browser_features.dart';
import '../widgets/install_tile.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getIslamicDate() {
    final hijri = HijriCalendar.now();
    return '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} AH';
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<AdhkarProvider>();
    final colors = Theme.of(context).colorScheme;
    final font = context.watch<SettingsProvider>().arabicFontFamily;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/brand/tasbih.png',
          height: wide ? 46 : 40,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
          color: dark ? colors.primary : const Color(0xff174a22),
          semanticLabel: 'Daily Zikr',
        ),
        actions: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.wb_sunny_outlined, size: 18),
                tooltip: 'Light mode',
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.dark_mode_outlined, size: 18),
                tooltip: 'Dark mode',
              ),
            ],
            selected: {dark},
            onSelectionChanged: (value) =>
                context.read<SettingsProvider>().setThemeMode(
                  value.single ? AppThemeMode.dark : AppThemeMode.light,
                ),
            style: SegmentedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              selectedBackgroundColor: dark
                  ? colors.surfaceContainerHigh
                  : Colors.white,
              selectedForegroundColor: colors.primary,
              backgroundColor: dark ? colors.surface : const Color(0xffece8df),
              side: BorderSide(color: colors.outlineVariant),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter =
                (constraints.maxWidth - 1140).clamp(0.0, double.infinity) / 2 +
                (wide ? 36 : 16);
            return ListView(
              padding: EdgeInsets.fromLTRB(gutter, wide ? 32 : 20, gutter, 40),
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 3,
                  children: [
                    Text(
                      DateFormat('EEEE, MMMM d').format(DateTime.now()),
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    if (wide)
                      Text('│', style: TextStyle(color: colors.outline)),
                    Text(
                      _getIslamicDate(),
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const DailyHadithCard(),
                const SizedBox(height: 32),
                const Text(
                  'Daily sessions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.35,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                for (final morning in [true, false]) ...[
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    leading: Icon(
                      morning
                          ? Icons.wb_sunny_outlined
                          : Icons.nightlight_outlined,
                      color: colors.primary,
                    ),
                    title: Text(
                      morning ? 'Morning Adhkar' : 'Evening Adhkar',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        morning ? 'أذكار الصباح' : 'أذكار المساء',
                        textDirection: TextDirection.rtl,
                        style: AppTheme.arabicStyle(
                          fontFamily: font,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    trailing:
                        (morning
                            ? progress.morningCompleted
                            : progress.eveningCompleted)
                        ? const Icon(Icons.check, semanticLabel: 'Completed')
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      markTiming('session-tap');
                      Navigator.pushNamed(
                        context,
                        morning ? '/morning' : '/evening',
                      );
                    },
                  ),
                  const Divider(),
                ],
                const InstallTile(),
                if (progress.streak > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text('${progress.streak}-day streak'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
