import 'coastal_site.dart';

/// Enum representing the time period for statistics
enum StatisticsPeriod { daily, weekly, monthly }

/// Extension on StatisticsPeriod to provide additional functionality
extension StatisticsPeriodExtension on StatisticsPeriod {
  /// Returns the display name for each period
  String get displayName {
    switch (this) {
      case StatisticsPeriod.daily:
        return 'Daily';
      case StatisticsPeriod.weekly:
        return 'Weekly';
      case StatisticsPeriod.monthly:
        return 'Monthly';
    }
  }

  /// Returns the number of data points for each period
  int get dataPoints {
    switch (this) {
      case StatisticsPeriod.daily:
        return 24; // Hours in a day
      case StatisticsPeriod.weekly:
        return 7; // Days in a week
      case StatisticsPeriod.monthly:
        return 30; // Days in a month
    }
  }
}

/// Model class representing erosion statistics for a specific time period
class ErosionStatistics {
  /// The time period these statistics cover
  final StatisticsPeriod period;

  /// List of data points representing erosion over time
  final List<ErosionDataPoint> dataPoints;

  /// Average erosion rate across the period
  final double averageErosionRate;

  /// Maximum erosion rate recorded
  final double maxErosionRate;

  /// Minimum erosion rate recorded
  final double minErosionRate;

  /// Total erosion in meters
  final double totalErosion;

  /// Most at-risk site ID
  final String? mostAtRiskSiteId;

  /// Most at-risk site name
  final String? mostAtRiskSiteName;

  ErosionStatistics({
    required this.period,
    required this.dataPoints,
    required this.averageErosionRate,
    required this.maxErosionRate,
    required this.minErosionRate,
    required this.totalErosion,
    this.mostAtRiskSiteId,
    this.mostAtRiskSiteName,
  });

  /// Creates ErosionStatistics from JSON data
  factory ErosionStatistics.fromJson(Map<String, dynamic> json) {
    return ErosionStatistics(
      period: StatisticsPeriod.values.firstWhere(
        (e) => e.name == json['period'],
        orElse: () => StatisticsPeriod.daily,
      ),
      dataPoints: (json['dataPoints'] as List<dynamic>)
          .map((e) => ErosionDataPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      averageErosionRate: json['averageErosionRate'] as double,
      maxErosionRate: json['maxErosionRate'] as double,
      minErosionRate: json['minErosionRate'] as double,
      totalErosion: json['totalErosion'] as double,
      mostAtRiskSiteId: json['mostAtRiskSiteId'] as String?,
      mostAtRiskSiteName: json['mostAtRiskSiteName'] as String?,
    );
  }

  /// Converts ErosionStatistics to JSON
  Map<String, dynamic> toJson() {
    return {
      'period': period.name,
      'dataPoints': dataPoints.map((e) => e.toJson()).toList(),
      'averageErosionRate': averageErosionRate,
      'maxErosionRate': maxErosionRate,
      'minErosionRate': minErosionRate,
      'totalErosion': totalErosion,
      'mostAtRiskSiteId': mostAtRiskSiteId,
      'mostAtRiskSiteName': mostAtRiskSiteName,
    };
  }
}

/// Model class representing a single data point in erosion statistics
class ErosionDataPoint {
  /// Timestamp of the data point
  final DateTime timestamp;

  /// Erosion rate at this point
  final double erosionRate;

  /// Direction of erosion in degrees
  final double erosionDirection;

  /// Site ID this data point belongs to
  final String siteId;

  ErosionDataPoint({
    required this.timestamp,
    required this.erosionRate,
    required this.erosionDirection,
    required this.siteId,
  });

  /// Creates ErosionDataPoint from JSON data
  factory ErosionDataPoint.fromJson(Map<String, dynamic> json) {
    return ErosionDataPoint(
      timestamp: DateTime.parse(json['timestamp'] as String),
      erosionRate: json['erosionRate'] as double,
      erosionDirection: json['erosionDirection'] as double,
      siteId: json['siteId'] as String,
    );
  }

  /// Converts ErosionDataPoint to JSON
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'erosionRate': erosionRate,
      'erosionDirection': erosionDirection,
      'siteId': siteId,
    };
  }
}

/// Model class representing site-specific statistics
class SiteStatistics {
  /// Site ID
  final String siteId;

  /// Site name
  final String siteName;

  /// Current risk level
  final RiskLevel riskLevel;

  /// Erosion trend (positive = increasing, negative = decreasing)
  final double erosionTrend;

  /// Percentage change from previous period
  final double percentageChange;

  /// Number of alerts in the period
  final int alertCount;

  SiteStatistics({
    required this.siteId,
    required this.siteName,
    required this.riskLevel,
    required this.erosionTrend,
    required this.percentageChange,
    required this.alertCount,
  });

  /// Creates SiteStatistics from JSON data
  factory SiteStatistics.fromJson(Map<String, dynamic> json) {
    return SiteStatistics(
      siteId: json['siteId'] as String,
      siteName: json['siteName'] as String,
      riskLevel: RiskLevel.values.firstWhere(
        (e) => e.name == json['riskLevel'],
        orElse: () => RiskLevel.normal,
      ),
      erosionTrend: json['erosionTrend'] as double,
      percentageChange: json['percentageChange'] as double,
      alertCount: json['alertCount'] as int,
    );
  }

  /// Converts SiteStatistics to JSON
  Map<String, dynamic> toJson() {
    return {
      'siteId': siteId,
      'siteName': siteName,
      'riskLevel': riskLevel.name,
      'erosionTrend': erosionTrend,
      'percentageChange': percentageChange,
      'alertCount': alertCount,
    };
  }
}
