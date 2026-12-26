import 'package:flutter/material.dart';

/// Destination descriptor for Safora's adaptive navigation bar / rail.
class SaforaDestination {
  const SaforaDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Adaptive scaffold using a bottom [NavigationBar] on phones and a
/// side [NavigationRail] on tablets/desktop web viewports.
class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({
    super.key,
    required this.currentIndex,
    required this.onSelected,
    required this.destinations,
    required this.body,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final List<SaforaDestination> destinations;
  final Widget body;

  Widget _buildIcon(IconData iconData, int badgeCount) {
    final icon = Icon(iconData);
    if (badgeCount <= 0) return icon;
    return Badge(
      label: Text(badgeCount > 9 ? '9+' : '$badgeCount'),
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 700;

        if (useRail) {
          final colorScheme = Theme.of(context).colorScheme;
          return Scaffold(
            body: Row(
              children: <Widget>[
                NavigationRail(
                  selectedIndex: currentIndex,
                  onDestinationSelected: onSelected,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 20),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.shield_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  destinations: destinations
                      .map(
                        (dest) => NavigationRailDestination(
                          icon: _buildIcon(dest.icon, dest.badgeCount),
                          selectedIcon:
                              _buildIcon(dest.selectedIcon, dest.badgeCount),
                          label: Text(dest.label),
                        ),
                      )
                      .toList(),
                ),
                VerticalDivider(
                  width: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: body,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onSelected,
            labelBehavior: destinations.length > 5
                ? NavigationDestinationLabelBehavior.onlyShowSelected
                : NavigationDestinationLabelBehavior.alwaysShow,
            destinations: destinations
                .map(
                  (dest) => NavigationDestination(
                    icon: _buildIcon(dest.icon, dest.badgeCount),
                    selectedIcon:
                        _buildIcon(dest.selectedIcon, dest.badgeCount),
                    label: dest.label,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}
