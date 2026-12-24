import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../theme/app_theme.dart';

/// Semantic pill badge for disaster severity levels.
class SeverityBadge extends StatelessWidget {
  const SeverityBadge({super.key, required this.severity});

  final AlertSeverity severity;

  static Color colorFor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return SaforaTheme.criticalColor;
      case AlertSeverity.warning:
        return SaforaTheme.warningColor;
      case AlertSeverity.advisory:
        return SaforaTheme.infoColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = colorFor(severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: baseColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: baseColor.withValues(alpha: 0.35)),
      ),
      child: Text(
        severity.label.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: baseColor,
        ),
      ),
    );
  }
}

/// Compact pill displaying a hazard category icon and label.
class HazardChip extends StatelessWidget {
  const HazardChip({super.key, required this.hazard});

  final HazardType hazard;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(hazard.icon, size: 13, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            hazard.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
