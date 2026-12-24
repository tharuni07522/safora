import 'package:flutter/material.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/hazard_badge.dart';
import '../widgets/safora_card.dart';

/// Detailed offline survival guide screen with Before/During/After tabs and
/// quick Do/Don't safety rules.
class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.guide,
    required this.controller,
  });

  final SafetyGuide guide;
  final SaforaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final reviewed = controller.reviewedGuideIds.contains(guide.id);

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(guide.title),
              bottom: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: <Widget>[
                  Tab(text: 'Before'),
                  Tab(text: 'During'),
                  Tab(text: 'After'),
                  Tab(text: 'Do & Don\'t'),
                ],
              ),
            ),
            body: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: <Widget>[
                      HazardChip(hazard: guide.hazard),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          guide.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: <Widget>[
                      _StepsList(
                        steps: guide.beforeSteps,
                        accentColor: SaforaTheme.infoColor,
                        heading: 'Prepare Before It Happens',
                      ),
                      _StepsList(
                        steps: guide.duringSteps,
                        accentColor: SaforaTheme.criticalColor,
                        heading: 'Immediate Response Actions',
                      ),
                      _StepsList(
                        steps: guide.afterSteps,
                        accentColor: SaforaTheme.safeColor,
                        heading: 'Safe Recovery Steps',
                      ),
                      _DosDontsView(dos: guide.dos, donts: guide.donts),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () =>
                            controller.toggleGuideReviewed(guide.id),
                        icon: Icon(
                          reviewed
                              ? Icons.check_circle_rounded
                              : Icons.bookmark_added_outlined,
                        ),
                        label: Text(
                          reviewed
                              ? 'Guide reviewed (counts toward score)'
                              : 'Mark guide as reviewed',
                        ),
                        style: reviewed
                            ? FilledButton.styleFrom(
                                backgroundColor: SaforaTheme.safeColor,
                                foregroundColor: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StepsList extends StatelessWidget {
  const _StepsList({
    required this.steps,
    required this.accentColor,
    required this.heading,
  });

  final List<String> steps;
  final Color accentColor;
  final String heading;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          heading,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        ...List<Widget>.generate(steps.length, (index) {
          return SaforaCard(
            margin: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CircleAvatar(
                  radius: 14,
                  backgroundColor: accentColor.withValues(alpha: 0.14),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    steps[index],
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _DosDontsView extends StatelessWidget {
  const _DosDontsView({required this.dos, required this.donts});

  final List<String> dos;
  final List<String> donts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SaforaCard(
          color: SaforaTheme.safeColor.withValues(alpha: 0.08),
          borderColor: SaforaTheme.safeColor.withValues(alpha: 0.25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  Icon(Icons.check_circle, color: SaforaTheme.safeColor),
                  SizedBox(width: 8),
                  Text(
                    'Do This',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: SaforaTheme.safeColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...dos.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text('•  '),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SaforaCard(
          color: SaforaTheme.criticalColor.withValues(alpha: 0.08),
          borderColor: SaforaTheme.criticalColor.withValues(alpha: 0.25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  Icon(Icons.cancel, color: SaforaTheme.criticalColor),
                  SizedBox(width: 8),
                  Text(
                    'Avoid This',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: SaforaTheme.criticalColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...donts.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text('•  '),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
