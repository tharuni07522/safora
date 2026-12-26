import 'package:flutter/material.dart';

/// Data point for [SaforaBarChart].
class BarChartEntry {
  const BarChartEntry({
    required this.label,
    required this.value,
    required this.color,
    this.maxValue = 100,
    this.suffix = '%',
  });

  final String label;
  final double value;
  final Color color;
  final double maxValue;
  final String suffix;
}

/// Interactive horizontal/vertical bar chart built with pure Flutter widgets &
/// [TweenAnimationBuilder] (no heavy external chart dependencies).
class SaforaBarChart extends StatefulWidget {
  const SaforaBarChart({
    super.key,
    required this.entries,
    this.height = 170,
  });

  final List<BarChartEntry> entries;
  final double height;

  @override
  State<SaforaBarChart> createState() => _SaforaBarChartState();
}

class _SaforaBarChartState extends State<SaforaBarChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (widget.entries.isEmpty) {
      return const SizedBox.shrink();
    }

    final selected = (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.entries.length)
        ? widget.entries[_selectedIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List<Widget>.generate(widget.entries.length, (index) {
              final entry = widget.entries[index];
              final ratio = entry.maxValue <= 0
                  ? 0.0
                  : (entry.value / entry.maxValue).clamp(0.0, 1.0);
              final isSelected = _selectedIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = isSelected ? null : index;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          '${entry.value.round()}${entry.suffix}',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? entry.color
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: ratio),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder: (context, animatedRatio, _) {
                                return FractionallySizedBox(
                                  heightFactor:
                                      animatedRatio == 0 ? 0.04 : animatedRatio,
                                  widthFactor: 0.72,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? entry.color
                                          : entry.color.withValues(alpha: 0.82),
                                      borderRadius: BorderRadius.circular(10),
                                      border: isSelected
                                          ? Border.all(
                                              color: colorScheme.onSurface,
                                              width: 1.5,
                                            )
                                          : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          entry.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (selected != null) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${selected.label}: ${selected.value.round()}${selected.suffix} of ${selected.maxValue.round()}${selected.suffix}',
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected.color,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Stacked horizontal segment bar showing counts across statuses.
class StackedStatusSegment {
  const StackedStatusSegment({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

class TaskDistributionBar extends StatelessWidget {
  const TaskDistributionBar({
    super.key,
    required this.segments,
  });

  final List<StackedStatusSegment> segments;

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<int>(0, (sum, item) => sum + item.count);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 12,
            child: total == 0
                ? ColoredBox(color: colorScheme.surfaceContainerHighest)
                : Row(
                    children: segments
                        .where((s) => s.count > 0)
                        .map(
                          (s) => Expanded(
                            flex: s.count,
                            child: ColoredBox(color: s.color),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: segments
              .map(
                (s) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${s.label}: ${s.count}',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
