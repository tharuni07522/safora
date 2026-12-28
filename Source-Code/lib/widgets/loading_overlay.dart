import 'package:flutter/material.dart';

/// Clean animated loading state indicator used during transitions or data sync.
class SaforaLoadingOverlay extends StatelessWidget {
  const SaforaLoadingOverlay({
    super.key,
    this.label = 'Loading safety data...',
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 38,
            height: 38,
            child: CircularProgressIndicator(
              strokeWidth: 3.5,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
