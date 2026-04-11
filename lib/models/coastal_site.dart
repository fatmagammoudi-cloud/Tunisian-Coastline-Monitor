import 'package:flutter/material.dart';

/// Enum representing the risk level of a coastal site
/// Used for color-coding and priority classification
enum RiskLevel { normal, medium, high }

/// Extension on RiskLevel to provide additional functionality
extension RiskLevelExtension on RiskLevel {
  /// Returns the color associated with each risk level
  Color get color {
    switch (this) {
      case RiskLevel.normal:
        return Colors.green;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.high:
        return Colors.red;
    }
  }

  /// Returns the display name for each risk level
  String get displayName {
    switch (this) {
      case RiskLevel.normal:
        return 'Normal';
      case RiskLevel.medium:
        return 'Medium';
      case RiskLevel.high:
        return 'High';
    }
  }

  /// Returns the icon associated with each risk level
  IconData get icon {
    switch (this) {
      case RiskLevel.normal:
        return Icons.check_circle;
      case RiskLevel.medium:
        return Icons.warning;
      case RiskLevel.high:
        return Icons.error;
    }
  }
}

/// Model class representing a coastal monitoring site
/// Contains all relevant information about a specific location
class CoastalSite {
  /// Unique identifier for the site
  final String id;

  /// Name of the coastal site
  final String name;

  /// Description of the site
  final String description;

  /// Latitude coordinate
  final double latitude;

  /// Longitude coordinate
  final double longitude;

  /// Current risk level of the site
  RiskLevel riskLevel;

  /// Erosion rate in meters per year
  final double erosionRate;

  /// Direction of erosion in degrees (0-360)
  final double erosionDirection;

  /// Last updated timestamp
  final DateTime lastUpdated;

  /// List of recent alerts for this site
  final List<Alert> alerts;

  CoastalSite({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.riskLevel,
    required this.erosionRate,
    required this.erosionDirection,
    required this.lastUpdated,
    this.alerts = const [],
  });

  /// Creates a CoastalSite from JSON data
  factory CoastalSite.fromJson(Map<String, dynamic> json) {
    return CoastalSite(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      riskLevel: RiskLevel.values.firstWhere(
        (e) => e.name == json['riskLevel'],
        orElse: () => RiskLevel.normal,
      ),
      erosionRate: json['erosionRate'] as double,
      erosionDirection: json['erosionDirection'] as double,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      alerts:
          (json['alerts'] as List<dynamic>?)
              ?.map((e) => Alert.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Converts CoastalSite to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'riskLevel': riskLevel.name,
      'erosionRate': erosionRate,
      'erosionDirection': erosionDirection,
      'lastUpdated': lastUpdated.toIso8601String(),
      'alerts': alerts.map((e) => e.toJson()).toList(),
    };
  }

  /// Creates a copy of this CoastalSite with updated fields
  CoastalSite copyWith({
    String? id,
    String? name,
    String? description,
    double? latitude,
    double? longitude,
    RiskLevel? riskLevel,
    double? erosionRate,
    double? erosionDirection,
    DateTime? lastUpdated,
    List<Alert>? alerts,
  }) {
    return CoastalSite(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      riskLevel: riskLevel ?? this.riskLevel,
      erosionRate: erosionRate ?? this.erosionRate,
      erosionDirection: erosionDirection ?? this.erosionDirection,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      alerts: alerts ?? this.alerts,
    );
  }
}

/// Model class representing an alert for a coastal site
class Alert {
  /// Unique identifier for the alert
  final String id;

  /// Title of the alert
  final String title;

  /// Detailed message of the alert
  final String message;

  /// Severity level of the alert
  final RiskLevel severity;

  /// Timestamp when the alert was created
  final DateTime timestamp;

  /// Whether the alert has been read
  bool isRead;

  Alert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.timestamp,
    this.isRead = false,
  });

  /// Creates an Alert from JSON data
  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      severity: RiskLevel.values.firstWhere(
        (e) => e.name == json['severity'],
        orElse: () => RiskLevel.normal,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  /// Converts Alert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'severity': severity.name,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }

  /// Creates a copy of this Alert with updated fields
  Alert copyWith({
    String? id,
    String? title,
    String? message,
    RiskLevel? severity,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return Alert(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      severity: severity ?? this.severity,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
