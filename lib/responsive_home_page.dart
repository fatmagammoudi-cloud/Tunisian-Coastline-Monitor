import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'models/coastal_site.dart';
import 'providers/coastal_data_provider.dart';
import 'providers/notification_provider.dart';
import 'widgets/risk_indicator.dart';

/// Breakpoints for responsive layout.
enum AppBreakpoint { mobile, tablet, desktop }

AppBreakpoint _breakpointForWidth(double width) {
  if (width < 800) return AppBreakpoint.mobile;
  if (width < 1200) return AppBreakpoint.tablet;
  return AppBreakpoint.desktop;
}

/// Top-level responsive home page that chooses the correct layout
/// for mobile, tablet, and desktop/web.
class ResponsiveHomePage extends StatelessWidget {
  const ResponsiveHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final breakpoint = _breakpointForWidth(constraints.maxWidth);
        switch (breakpoint) {
          case AppBreakpoint.mobile:
            return const HomeScreen();
          case AppBreakpoint.tablet:
            return const TabletHomeLayout();
          case AppBreakpoint.desktop:
            return const DesktopDashboardLayout();
        }
      },
    );
  }
}

/// Tablet layout with a side navigation rail and main content area.
class TabletHomeLayout extends StatefulWidget {
  const TabletHomeLayout({super.key});

  @override
  State<TabletHomeLayout> createState() => _TabletHomeLayoutState();
}

class _TabletHomeLayoutState extends State<TabletHomeLayout> {
  int _selectedIndex = 0;

  static const _pages = [
    MapScreen(),
    StatisticsScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.all(16),
              child: Icon(
                Icons.waves,
                color: theme.colorScheme.primary,
                size: 32,
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map),
                label: Text('Map'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: Text('Stats'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.notifications_outlined),
                selectedIcon: Icon(Icons.notifications),
                label: Text('Alerts'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: Text('Profile'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _pages[_selectedIndex],
          ),
        ],
      ),
    );
  }
}

/// Desktop / web dashboard layout with a persistent sidebar and
/// main map + statistics content.
class DesktopDashboardLayout extends StatefulWidget {
  const DesktopDashboardLayout({super.key});

  @override
  State<DesktopDashboardLayout> createState() =>
      _DesktopDashboardLayoutState();
}

class _DesktopDashboardLayoutState extends State<DesktopDashboardLayout> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const _DashboardSidebar(),
          const VerticalDivider(width: 1),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _buildMainContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0:
        return const _DashboardMainContent(key: ValueKey('dashboard'));
      case 1:
        return const NotificationsScreen(key: ValueKey('notifications'));
      case 2:
        return const ProfileScreen(key: ValueKey('profile'));
      default:
        return const _DashboardMainContent(key: ValueKey('dashboard-default'));
    }
  }

  void _onNavSelected(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }
}

/// Left sidebar for desktop with navigation, filters, and recent alerts.
class _DashboardSidebar extends StatelessWidget {
  const _DashboardSidebar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 320,
      child: ColoredBox(
        color: theme.colorScheme.surface,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.waves,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Coastline Monitor',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Tunisian shoreline',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _SidebarNavSection(),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _RiskFilterSection(),
                      SizedBox(height: 24),
                      _RecentAlertsSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Navigation section inside the sidebar.
class _SidebarNavSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state =
        context.findAncestorStateOfType<_DesktopDashboardLayoutState>();
    final selectedIndex = state?._selectedIndex ?? 0;

    Widget buildItem({
      required int index,
      required IconData icon,
      required String label,
    }) {
      final isSelected = index == selectedIndex;
      return InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => state?._onNavSelected(index),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primary.withOpacity(0.12)
                      : theme.colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Navigation',
          style: theme.textTheme.labelMedium?.copyWith(
            letterSpacing: 0.5,
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 8),
        buildItem(index: 0, icon: Icons.dashboard, label: 'Dashboard'),
        buildItem(index: 1, icon: Icons.notifications, label: 'Notifications'),
        buildItem(index: 2, icon: Icons.person, label: 'Profile'),
      ],
    );
  }
}

/// Risk filter chips bound to CoastalDataProvider.
class _RiskFilterSection extends StatelessWidget {
  const _RiskFilterSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<CoastalDataProvider>(
      builder: (context, provider, child) {
        final selected = provider.selectedRiskFilter;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Risk filters',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: selected == null,
                  onSelected: (_) => provider.clearRiskFilter(),
                ),
                ...RiskLevel.values.map(
                  (level) => ChoiceChip(
                    label: Text(level.displayName),
                    selected: selected == level,
                    onSelected: (_) => provider.setRiskFilter(level),
                    avatar: Icon(
                      level.icon,
                      size: 16,
                      color: level.color,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Recent alerts summary list.
class _RecentAlertsSection extends StatelessWidget {
  const _RecentAlertsSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        final recent = provider.getRecentNotifications(24).take(5).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent alerts',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (recent.isEmpty)
              Text(
                'No alerts in the last 24 hours.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              )
            else
              ...recent.map(
                (alert) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        alert.severity.icon,
                        size: 18,
                        color: alert.severity.color,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.title,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              alert.message,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withOpacity(0.7),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Main dashboard content area with map and statistics panels.
class _DashboardMainContent extends StatelessWidget {
  const _DashboardMainContent({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surfaceVariant.withOpacity(0.1),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tunisian Coastline Dashboard',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Live overview of coastal risk, erosion trends, and alerts.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: const MapScreen(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: const StatisticsScreen(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            flex: 2,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: const _KeySitesPanel(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact list of high-risk sites for the dashboard.
class _KeySitesPanel extends StatelessWidget {
  const _KeySitesPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<CoastalDataProvider>(
      builder: (context, provider, child) {
        final highRiskSites = provider.sites
            .where((s) => s.riskLevel == RiskLevel.high)
            .take(5)
            .toList();

        if (highRiskSites.isEmpty) {
          return Text(
            'No sites currently marked as high risk.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          );
        }

        return ListView.separated(
          itemCount: highRiskSites.length,
          itemBuilder: (context, index) {
            final site = highRiskSites[index];
            return Row(
              children: [
                RiskIndicator(
                  riskLevel: site.riskLevel,
                  showLabel: false,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${site.erosionRate.toStringAsFixed(1)} m/yr • ${site.erosionDirection.toStringAsFixed(0)}°',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 8),
        );
      },
    );
  }
}

