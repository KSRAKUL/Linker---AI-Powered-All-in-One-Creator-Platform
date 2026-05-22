import 'package:cloud_firestore/cloud_firestore.dart';

/// Analytics event model for tracking clicks and views.
class AnalyticsModel {
  final String analyticsId;
  final String userId;
  final String device;
  final String country;
  final String clickedLinkId;
  final String browser;
  final DateTime timestamp;

  const AnalyticsModel({
    required this.analyticsId,
    required this.userId,
    this.device = 'unknown',
    this.country = 'unknown',
    this.clickedLinkId = '',
    this.browser = 'unknown',
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'analyticsId': analyticsId,
      'userId': userId,
      'device': device,
      'country': country,
      'clickedLinkId': clickedLinkId,
      'browser': browser,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory AnalyticsModel.fromMap(Map<String, dynamic> map) {
    return AnalyticsModel(
      analyticsId: map['analyticsId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      device: map['device'] as String? ?? 'unknown',
      country: map['country'] as String? ?? 'unknown',
      clickedLinkId: map['clickedLinkId'] as String? ?? '',
      browser: map['browser'] as String? ?? 'unknown',
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
