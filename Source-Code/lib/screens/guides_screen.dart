import 'package:flutter/material.dart';

import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/safora_card.dart';
import 'guide_detail_screen.dart';

/// Offline-first disaster survival library with searchable guide cards.
class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key, required this.controller});

  final SaforaController controller;

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final colorScheme = Theme.of(context).colorScheme;
    final normalized = _query.trim().toLowerCase();
    final guides = controller.guides.where((guide) {
      if (normalized.isEmpty) return true;
      return '${guide.title} ${guide.subtitle} ${guide.hazard.label}'
          .toLowerCase()
          .contains(normalized);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Survival Guides'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: <Widget>[
          SaforaCard(
            padding: const EdgeInsets.all(14),
            color: colorScheme.primaryContainer.withValues(alpha: 0.45),
            borderColor: colorScheme.primary.withValues(alpha: 0.2),
            child: Row(
              children: <Widget>[
                Icon(Icons.offline_pin_outlined, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '100% offline-ready. ${controller.reviewedGuidesCount} of ${controller.guides.length} guides reviewed.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Search earthquake, flood, fire, first aid...',
            ),
          ),
          const SizedBox(height: 14),
          if (guides.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 42),
              child: Center(
                child: Text('No survival guides match your search.'),
              ),
            )
          else
            ...guides.map((guide) {
              final reviewed = controller.reviewedGuideIds.contains(guide.id);
              return SaforaCard(
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GuideDetailScreen(
                        guide: guide,
                        controller: controller,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        guide.hazard.icon,
                        color: colorScheme.onPrimaryContainer,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  guide.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (reviewed)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: SaforaTheme.safeColor,
                                  size: 18,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            guide.subtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Before • During • After • Do & Don\'t',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
