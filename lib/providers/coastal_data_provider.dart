import 'package:flutter/material.dart';
import '../models/coastal_site.dart';
import '../models/erosion_statistics.dart';

/// Provider for managing coastal site data
/// Handles site filtering, statistics, and data updates
class CoastalDataProvider extends ChangeNotifier {
  /// List of all coastal sites
  List<CoastalSite> _sites = [];

  /// Currently selected risk level filter
  RiskLevel? _selectedRiskFilter;

  /// Currently selected site
  CoastalSite? _selectedSite;

  /// Statistics for different time periods
  final Map<StatisticsPeriod, ErosionStatistics> _statistics = {};

  /// Loading state
  bool _isLoading = false;

  /// Error message if any
  String? _errorMessage;

  /// Getters for provider state
  List<CoastalSite> get sites => _sites;
  RiskLevel? get selectedRiskFilter => _selectedRiskFilter;
  CoastalSite? get selectedSite => _selectedSite;
  Map<StatisticsPeriod, ErosionStatistics> get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Returns filtered sites based on selected risk level
  List<CoastalSite> get filteredSites {
    if (_selectedRiskFilter == null) {
      return _sites;
    }
    return _sites
        .where((site) => site.riskLevel == _selectedRiskFilter)
        .toList();
  }

  /// Constructor - initializes with sample data
  CoastalDataProvider() {
    _initializeSampleData();
  }

  /// Initializes sample coastal site data
  void _initializeSampleData() {
    _sites = [
      CoastalSite(
        id: '1',
        name: 'Hammamet Beach',
        description: 'Popular tourist beach in northeast Tunisia',
        latitude: 36.3989,
        longitude: 10.6167,
        riskLevel: RiskLevel.normal,
        erosionRate: 0.5,
        erosionDirection: 45.0,
        lastUpdated: DateTime.now(),
        alerts: [],
      ),
      CoastalSite(
        id: '2',
        name: 'Sousse Coast',
        description: 'Historic coastal city with significant erosion concerns',
        latitude: 35.8256,
        longitude: 10.6084,
        riskLevel: RiskLevel.medium,
        erosionRate: 1.2,
        erosionDirection: 90.0,
        lastUpdated: DateTime.now().subtract(const Duration(hours: 2)),
        alerts: [
          Alert(
            id: 'alert-1',
            title: 'Medium Risk Alert',
            message: 'Erosion rate has increased in the past 24 hours',
            severity: RiskLevel.medium,
            timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ],
      ),
      CoastalSite(
        id: '3',
        name: 'Monastir Beach',
        description: 'Coastal area near the historic Ribat',
        latitude: 35.7792,
        longitude: 10.8267,
        riskLevel: RiskLevel.normal,
        erosionRate: 0.3,
        erosionDirection: 30.0,
        lastUpdated: DateTime.now().subtract(const Duration(hours: 4)),
        alerts: [],
      ),
      CoastalSite(
        id: '4',
        name: 'Mahdia Coast',
        description: 'Eastern coastal city with high erosion risk',
        latitude: 35.5047,
        longitude: 11.0622,
        riskLevel: RiskLevel.high,
        erosionRate: 2.5,
        erosionDirection: 120.0,
        lastUpdated: DateTime.now().subtract(const Duration(minutes: 30)),
        alerts: [
          Alert(
            id: 'alert-2',
            title: 'High Risk Alert',
            message: 'Critical erosion detected - immediate attention required',
            severity: RiskLevel.high,
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
          ),
          Alert(
            id: 'alert-3',
            title: 'Warning',
            message: 'Storm surge expected in the next 24 hours',
            severity: RiskLevel.high,
            timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          ),
        ],
      ),
      CoastalSite(
        id: '5',
        name: 'Djerba Island',
        description: 'Island destination with stable coastline',
        latitude: 33.8075,
        longitude: 10.8458,
        riskLevel: RiskLevel.normal,
        erosionRate: 0.2,
        erosionDirection: 180.0,
        lastUpdated: DateTime.now().subtract(const Duration(hours: 6)),
        alerts: [],
      ),
      CoastalSite(
        id: '6',
        name: 'Bizerte Coast',
        description: 'Northern coastal area with moderate erosion',
        latitude: 37.2744,
        longitude: 9.8739,
        riskLevel: RiskLevel.medium,
        erosionRate: 0.9,
        erosionDirection: 60.0,
        lastUpdated: DateTime.now().subtract(const Duration(hours: 1)),
        alerts: [
          Alert(
            id: 'alert-4',
            title: 'Medium Risk Alert',
            message: 'Erosion rate approaching threshold',
            severity: RiskLevel.medium,
            timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ],
      ),
    ];

    // Initialize sample statistics
    _initializeSampleStatistics();

    notifyListeners();
  }

  /// Initializes sample statistics data
  void _initializeSampleStatistics() {
    final now = DateTime.now();

    // Daily statistics
    final dailyDataPoints = List.generate(24, (index) {
      return ErosionDataPoint(
        timestamp: now.subtract(Duration(hours: 23 - index)),
        erosionRate: 0.5 + (index * 0.1) + (index % 3 == 0 ? 0.5 : 0),
        erosionDirection: 45.0 + (index * 5),
        siteId: '1',
      );
    });

    _statistics[StatisticsPeriod.daily] = ErosionStatistics(
      period: StatisticsPeriod.daily,
      dataPoints: dailyDataPoints,
      averageErosionRate: 1.2,
      maxErosionRate: 2.5,
      minErosionRate: 0.5,
      totalErosion: 28.8,
      mostAtRiskSiteId: '4',
      mostAtRiskSiteName: 'Mahdia Coast',
    );

    // Weekly statistics
    final weeklyDataPoints = List.generate(7, (index) {
      return ErosionDataPoint(
        timestamp: now.subtract(Duration(days: 6 - index)),
        erosionRate: 0.8 + (index * 0.2),
        erosionDirection: 45.0 + (index * 10),
        siteId: '1',
      );
    });

    _statistics[StatisticsPeriod.weekly] = ErosionStatistics(
      period: StatisticsPeriod.weekly,
      dataPoints: weeklyDataPoints,
      averageErosionRate: 1.5,
      maxErosionRate: 2.8,
      minErosionRate: 0.8,
      totalErosion: 10.5,
      mostAtRiskSiteId: '4',
      mostAtRiskSiteName: 'Mahdia Coast',
    );

    // Monthly statistics
    final monthlyDataPoints = List.generate(30, (index) {
      return ErosionDataPoint(
        timestamp: now.subtract(Duration(days: 29 - index)),
        erosionRate: 0.6 + (index * 0.15),
        erosionDirection: 45.0 + (index * 8),
        siteId: '1',
      );
    });

    _statistics[StatisticsPeriod.monthly] = ErosionStatistics(
      period: StatisticsPeriod.monthly,
      dataPoints: monthlyDataPoints,
      averageErosionRate: 1.8,
      maxErosionRate: 3.2,
      minErosionRate: 0.6,
      totalErosion: 54.0,
      mostAtRiskSiteId: '4',
      mostAtRiskSiteName: 'Mahdia Coast',
    );
  }

  /// Sets the risk level filter
  void setRiskFilter(RiskLevel? level) {
    _selectedRiskFilter = level;
    notifyListeners();
  }

  /// Clears the risk level filter
  void clearRiskFilter() {
    _selectedRiskFilter = null;
    notifyListeners();
  }

  /// Selects a site for detailed view
  void selectSite(CoastalSite site) {
    _selectedSite = site;
    notifyListeners();
  }

  /// Clears the selected site
  void clearSelectedSite() {
    _selectedSite = null;
    notifyListeners();
  }

  /// Updates a site's risk level
  void updateSiteRiskLevel(String siteId, RiskLevel newLevel) {
    final index = _sites.indexWhere((site) => site.id == siteId);
    if (index != -1) {
      _sites[index] = _sites[index].copyWith(riskLevel: newLevel);
      notifyListeners();
    }
  }

  /// Adds an alert to a site
  void addAlertToSite(String siteId, Alert alert) {
    final index = _sites.indexWhere((site) => site.id == siteId);
    if (index != -1) {
      final updatedAlerts = [..._sites[index].alerts, alert];
      _sites[index] = _sites[index].copyWith(alerts: updatedAlerts);
      notifyListeners();
    }
  }

  /// Marks an alert as read
  void markAlertAsRead(String siteId, String alertId) {
    final siteIndex = _sites.indexWhere((site) => site.id == siteId);
    if (siteIndex != -1) {
      final alertIndex = _sites[siteIndex].alerts.indexWhere(
        (alert) => alert.id == alertId,
      );
      if (alertIndex != -1) {
        final updatedAlerts = [..._sites[siteIndex].alerts];
        updatedAlerts[alertIndex] = updatedAlerts[alertIndex].copyWith(
          isRead: true,
        );
        _sites[siteIndex] = _sites[siteIndex].copyWith(alerts: updatedAlerts);
        notifyListeners();
      }
    }
  }

  /// Gets statistics for a specific period
  ErosionStatistics? getStatistics(StatisticsPeriod period) {
    return _statistics[period];
  }

  /// Gets site statistics
  List<SiteStatistics> getSiteStatistics() {
    return _sites.map((site) {
      return SiteStatistics(
        siteId: site.id,
        siteName: site.name,
        riskLevel: site.riskLevel,
        erosionTrend: site.erosionRate,
        percentageChange: (site.erosionRate * 10).roundToDouble(),
        alertCount: site.alerts.length,
      );
    }).toList();
  }

  /// Refreshes data (simulated)
  Future<void> refreshData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Update last updated times
    _sites = _sites.map((site) {
      return site.copyWith(lastUpdated: DateTime.now());
    }).toList();

    _isLoading = false;
    notifyListeners();
  }
}
