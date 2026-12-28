import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../theme/app_theme.dart';

/// Interactive 5×5 Likelihood × Impact Risk Priority Matrix built with pure
/// Flutter widgets. Tapping a cell displays the risks mapped to that score.
class RiskPriorityMatrix extends StatefulWidget {
  const RiskPriorityMatrix({
    super.key,
    required this.risks,
  });

  final List<HazardRisk> risks;

  @override
  State<RiskPriorityMatrix> createState() => _RiskPriorityMatrixState();
}

class _RiskPriorityMatrixState extends State<RiskPriorityMatrix> {
  String? _selectedCell; // "L-I"

  static Color _cellColor(int score) {
    if (score >= 16) return SaforaTheme.criticalColor;
    if (score >= 10) return SaforaTheme.warningColor;
    if (score >= 5) return SaforaTheme.seedColor;
    return SaforaTheme.infoColor;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final openRisks = widget.risks.where((r) => !r.resolved).toList();

    final cellCounts = <String, List<HazardRisk>>{};
    for (final risk in openRisks) {
      final key = '${risk.likelihood}-${risk.impact}';
      cellCounts.putIfAbsent(key, () => <HazardRisk>[]).add(risk);
    }

    final selectedRisks =
        _selectedCell == null ? const <HazardRisk>[] : (cellCounts[_selectedCell] ?? const <HazardRisk>[]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Interactive Risk Priority Matrix (Likelihood × Impact)',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Column(
          children: List<Widget>.generate(5, (rowIdx) {
            final likelihood = 5 - rowIdx; // Top row = 5 (High)
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 24,
                    child: Text(
                      'L$likelihood',
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ...List<Widget>.generate(5, (colIdx) {
                    final impact = colIdx + 1;
                    final score = likelihood * impact;
                    final key = '$likelihood-$impact';
                    final count = cellCounts[key]?.length ?? 0;
                    final baseColor = _cellColor(score);
                    final isSelected = _selectedCell == key;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCell = isSelected ? null : key;
                          });
                        },
                        child: Container(
                          height: 32,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: baseColor.withValues(
                              alpha: count > 0 ? 0.78 : 0.16,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            border: isSelected
                                ? Border.all(
                                    color: colorScheme.onSurface,
                                    width: 2,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            count > 0 ? '$count' : '$score',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: count > 0
                                  ? Colors.white
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 2),
        Row(
          children: <Widget>[
            const SizedBox(width: 24),
            ...List<Widget>.generate(
              5,
              (i) => Expanded(
                child: Text(
                  'I${i + 1}',
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_selectedCell != null) ...<Widget>[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: selectedRisks.isEmpty
                ? Text(
                    'No active risks at cell $_selectedCell.',
                    style: textTheme.bodySmall,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: selectedRisks
                        .map(
                          (r) => Text(
                            '• ${r.title} (${r.severity.label}, Score ${r.riskScore}/25)',
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ],
    );
  }
}
