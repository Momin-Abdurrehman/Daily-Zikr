import 'package:flutter/material.dart';

class ProgressHeader extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final Widget? trailing;

  const ProgressHeader({
    super.key,
    required this.title,
    required this.isCompleted,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const BackButton(),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Today’s session',
                      style: TextStyle(fontSize: 12),
                    ),
                    Text(
                      isCompleted ? 'Complete' : 'In progress',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }
}
