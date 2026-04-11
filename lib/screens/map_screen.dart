import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/coastal_data_provider.dart';
import '../models/coastal_site.dart';
import '../widgets/risk_indicator.dart';

/// Screen displaying an interactive map of coastal sites
/// Shows color-coded markers based on risk levels
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  /// Map controller for programmatic control
  final MapController _mapController = MapController();

  static const double _defaultZoom = 6.5;
  static const double _minZoom = 5.0;
  static const double _maxZoom = 15.0;

  /// Currently selected site
  CoastalSite? _selectedSite;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coastal Map'),
        actions: [
          // Filter button
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
            tooltip: 'Filter by Risk Level',
          ),
          // Center map button
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            onPressed: _centerMap,
            tooltip: 'Center Map',
          ),
        ],
      ),
      body: Consumer<CoastalDataProvider>(
        builder: (context, provider, child) {
          final sites = provider.filteredSites;

          if (sites.isEmpty) {
            return const Center(child: Text('No sites to display'));
          }

          return Stack(
            children: [
              // Map widget
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  // Center on Tunisia
                  initialCenter: const LatLng(34.0, 9.0),
                  initialZoom: _defaultZoom,
                  minZoom: _minZoom,
                  maxZoom: _maxZoom,
                  onTap: (tapPosition, point) {
                    // Deselect site when tapping on empty space
                    setState(() {
                      _selectedSite = null;
                    });
                  },
                ),
                children: [
                  // Tile layer (OpenStreetMap)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName:
                        'com.example.tunisian_coastline_monitor',
                    maxZoom: 19,
                  ),

                  // Marker layer
                  MarkerLayer(
                    markers: sites.map((site) {
                      return Marker(
                        point: LatLng(site.latitude, site.longitude),
                        width: 50,
                        height: 50,
                        child: _buildMarker(site),
                      );
                    }).toList(),
                  ),
                ],
              ),

              Positioned(
                top: 16,
                right: 16,
                child: _buildZoomControls(),
              ),

              // Site detail sheet (shows when a site is selected)
              if (_selectedSite != null) _buildSiteDetailSheet(_selectedSite!),
            ],
          );
        },
      ),
    );
  }

  Widget _buildZoomControls() {
    final theme = Theme.of(context);
    final borderColor = theme.colorScheme.outline.withOpacity(0.25);

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withOpacity(0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.16),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildZoomButton(
              icon: Icons.add,
              onPressed: _zoomIn,
              tooltip: 'Zoom in',
            ),
            Container(
              width: 44,
              height: 1,
              color: borderColor,
            ),
            _buildZoomButton(
              icon: Icons.remove,
              onPressed: _zoomOut,
              tooltip: 'Zoom out',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    final theme = Theme.of(context);

    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      tooltip: tooltip,
      iconSize: 26,
      splashRadius: 24,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        minimumSize: const Size(52, 52),
        foregroundColor: theme.colorScheme.primary,
        shape: const CircleBorder(),
      ),
    );
  }

  void _zoomIn() {
    _updateZoom(1.0);
  }

  void _zoomOut() {
    _updateZoom(-1.0);
  }

  void _updateZoom(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(_minZoom, _maxZoom).toDouble();

    if (nextZoom == camera.zoom) return;
    _mapController.move(camera.center, nextZoom);
  }

  /// Builds a marker for a coastal site
  Widget _buildMarker(CoastalSite site) {
    final isSelected = _selectedSite?.id == site.id;
    final color = site.riskLevel.color;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSite = site;
        });

        // Move map to center on the selected site
        _mapController.move(LatLng(site.latitude, site.longitude), 10.0);
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: isSelected ? 12 : 6,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
          border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
        ),
        child: Icon(
          site.riskLevel.icon,
          color: Colors.white,
          size: isSelected ? 28 : 20,
        ),
      ),
    );
  }

  /// Builds a bottom sheet showing site details
  Widget _buildSiteDetailSheet(CoastalSite site) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Site details
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with name and risk level
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            site.name,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              _selectedSite = null;
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Description
                    Text(
                      site.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Risk level badge
                    RiskBadge(riskLevel: site.riskLevel),

                    const SizedBox(height: 16),

                    // Statistics grid
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            icon: Icons.speed,
                            label: 'Erosion Rate',
                            value:
                                '${site.erosionRate.toStringAsFixed(1)} m/yr',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            icon: Icons.explore,
                            label: 'Direction',
                            value:
                                '${site.erosionDirection.toStringAsFixed(0)}°',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Alerts section
                    if (site.alerts.isNotEmpty) ...[
                      Text(
                        'Recent Alerts',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...site.alerts
                          .take(2)
                          .map((alert) => _buildAlertItem(context, alert)),
                      if (site.alerts.length > 2)
                        Text(
                          '+ ${site.alerts.length - 2} more alerts',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                    ],

                    const SizedBox(height: 16),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // Navigate to detailed view
                              Navigator.pop(context, site);
                            },
                            icon: const Icon(Icons.info_outline),
                            label: const Text('View Details'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // Navigate to statistics
                              Navigator.pop(context, site);
                            },
                            icon: const Icon(Icons.bar_chart),
                            label: const Text('Statistics'),
                          ),
                        ),
                      ],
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

  /// Builds a stat card widget
  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds an alert item widget
  Widget _buildAlertItem(BuildContext context, Alert alert) {
    final theme = Theme.of(context);
    final color = alert.severity.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(alert.severity.icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _formatTimestamp(alert.timestamp),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Shows a filter dialog for risk levels
  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Consumer<CoastalDataProvider>(
        builder: (context, provider, child) {
          return AlertDialog(
            title: const Text('Filter by Risk Level'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  RiskLevel.values.map((level) {
                    return RadioListTile<RiskLevel?>(
                      title: Text(level.displayName),
                      value: level,
                      groupValue: provider.selectedRiskFilter,
                      onChanged: (value) {
                        provider.setRiskFilter(value);
                        Navigator.pop(context);
                      },
                    );
                  }).toList()..insert(
                    0,
                    RadioListTile<RiskLevel?>(
                      title: const Text('All Levels'),
                      value: null,
                      groupValue: provider.selectedRiskFilter,
                      onChanged: (value) {
                        provider.clearRiskFilter();
                        Navigator.pop(context);
                      },
                    ),
                  ),
            ),
          );
        },
      ),
    );
  }

  /// Centers the map on all sites
  void _centerMap() {
    final provider = context.read<CoastalDataProvider>();
    final sites = provider.filteredSites;

    if (sites.isEmpty) return;

    // Calculate bounds
    double minLat = sites.first.latitude;
    double maxLat = sites.first.latitude;
    double minLng = sites.first.longitude;
    double maxLng = sites.first.longitude;

    for (final site in sites) {
      minLat = minLat < site.latitude ? minLat : site.latitude;
      maxLat = maxLat > site.latitude ? maxLat : site.latitude;
      minLng = minLng < site.longitude ? minLng : site.longitude;
      maxLng = maxLng > site.longitude ? maxLng : site.longitude;
    }

    // Center map
    final center = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
    _mapController.move(center, 7.0);
  }

  /// Formats the timestamp
  String _formatTimestamp(DateTime dateTime) {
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
