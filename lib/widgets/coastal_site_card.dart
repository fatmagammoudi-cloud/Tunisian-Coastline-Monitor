import 'package:flutter/material.dart';
import '../models/coastal_site.dart';
import 'risk_indicator.dart';

/// Custom Badge widget for displaying notification counts
class Badge extends StatelessWidget {
  /// The label to display inside the badge
  final Widget label;

  /// The child widget to display the badge on
  final Widget child;

  const Badge({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -8,
          top: -8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: label,
          ),
        ),
      ],
    );
  }
}

/// Reusable card widget for displaying coastal site information
/// Shows site details, risk level, and quick actions
class CoastalSiteCard extends StatelessWidget {
  /// The coastal site to display
  final CoastalSite site;

  /// Callback when card is tapped
  final VoidCallback? onTap;

  /// Callback when alert button is tapped
  final VoidCallback? onAlertTap;

  /// Whether to show the alert count badge
  final bool showAlertCount;

  const CoastalSiteCard({
    super.key,
    required this.site,
    this.onTap,
    this.onAlertTap,
    this.showAlertCount = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unreadAlerts = site.alerts.where((alert) => !alert.isRead).length;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with name and risk level
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          site.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          site.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  RiskIndicator(riskLevel: site.riskLevel),
                ],
              ),

              const SizedBox(height: 12),

              // Statistics row
              Row(
                children: [
                  _buildStatItem(
                    context,
                    icon: Icons.speed,
                    label: 'Erosion Rate',
                    value: '${site.erosionRate.toStringAsFixed(1)} m/yr',
                  ),
                  const SizedBox(width: 16),
                  _buildStatItem(
                    context,
                    icon: Icons.explore,
                    label: 'Direction',
                    value: '${site.erosionDirection.toStringAsFixed(0)}°',
                  ),
                  const Spacer(),
                  if (showAlertCount && site.alerts.isNotEmpty)
                    _buildAlertBadge(context, unreadAlerts),
                ],
              ),

              const SizedBox(height: 8),

              // Footer with last updated time
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Updated ${_formatLastUpdated(site.lastUpdated)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a stat item widget
  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Builds an alert badge widget
  Widget _buildAlertBadge(BuildContext context, int count) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onAlertTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: count > 0
              ? theme.colorScheme.error.withOpacity(0.1)
              : theme.colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: count > 0
                ? theme.colorScheme.error.withOpacity(0.5)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              count > 0 ? Icons.notifications_active : Icons.notifications_none,
              size: 16,
              color: count > 0
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(width: 4),
            Text(
              count > 0 ? '$count Alert${count > 1 ? 's' : ''}' : 'No Alerts',
              style: theme.textTheme.bodySmall?.copyWith(
                color: count > 0
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurface.withOpacity(0.5),
                fontWeight: count > 0 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Formats the last updated timestamp
  String _formatLastUpdated(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    }
  }
}

/// Compact version of the coastal site card for list views
class CompactCoastalSiteCard extends StatelessWidget {
  /// The coastal site to display
  final CoastalSite site;

  /// Callback when card is tapped
  final VoidCallback? onTap;

  const CompactCoastalSiteCard({super.key, required this.site, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: site.riskLevel.color.withOpacity(0.2),
        child: Icon(site.riskLevel.icon, color: site.riskLevel.color),
      ),
      title: Text(
        site.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${site.erosionRate.toStringAsFixed(1)} m/yr • ${_formatLastUpdated(site.lastUpdated)}',
      ),
      trailing: site.alerts.isNotEmpty
          ? Badge(
              label: Text('${site.alerts.length}'),
              child: const Icon(Icons.notifications),
            )
          : null,
      onTap: onTap,
    );
  }

  /// Formats the last updated timestamp
  String _formatLastUpdated(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
