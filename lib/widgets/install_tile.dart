import 'package:flutter/material.dart';
import '../core/browser_features.dart';

class InstallTile extends StatelessWidget {
  const InstallTile({super.key, this.inSettings = false});
  final bool inSettings;

  static const instructions = {
    'ios':
        'Tap Share in Safari, then Add to Home Screen. Turn on Open as Web App if shown, then tap Add.',
    'mac': 'In Safari, choose File → Add to Dock.',
    'android':
        'Open the browser menu and choose Add to Home screen or Install app.',
    'chrome':
        'Open the Chrome menu, choose Cast, save, and share, then Install page as app.',
    'edge':
        'Open the Edge menu, choose Apps, then Install Daily Zikr or Install this site as an app.',
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: installChanges,
      builder: (context, _, child) {
        final mode = installMode;
        if (mode.isEmpty || (!inSettings && installDismissed)) {
          return const SizedBox.shrink();
        }
        return ListTile(
          leading: const Icon(Icons.install_mobile_outlined),
          title: Text(
            inSettings || !['android', 'ios'].contains(mode)
                ? 'Install Daily Zikr'
                : 'Add to Home Screen',
          ),
          trailing: inSettings
              ? const Icon(Icons.chevron_right)
              : IconButton(
                  tooltip: 'Dismiss install suggestion',
                  onPressed: dismissInstall,
                  icon: const Icon(Icons.close),
                ),
          onTap: () async {
            if (installMode == 'prompt') {
              try {
                await promptInstall();
                return;
              } catch (_) {
                // Use the browser menu guidance if the offer expired.
              }
            }
            final help = instructions[installMode];
            if (help == null || !context.mounted) return;
            await showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Install Daily Zikr'),
                content: Text(help),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
