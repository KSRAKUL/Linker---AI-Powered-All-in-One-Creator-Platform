import 'package:cloud_firestore/cloud_firestore.dart';

/// Link model for user's link items.
class LinkModel {
  final String linkId;
  final String userId;
  final String title;
  final String url;
  final String icon;
  final int clicks;
  final bool isActive;
  final int position;
  final DateTime createdAt;

  const LinkModel({
    required this.linkId,
    required this.userId,
    required this.title,
    required this.url,
    this.icon = 'link',
    this.clicks = 0,
    this.isActive = true,
    this.position = 0,
    required this.createdAt,
  });

  LinkModel copyWith({
    String? title,
    String? url,
    String? icon,
    int? clicks,
    bool? isActive,
    int? position,
  }) {
    return LinkModel(
      linkId: linkId,
      userId: userId,
      title: title ?? this.title,
      url: url ?? this.url,
      icon: icon ?? this.icon,
      clicks: clicks ?? this.clicks,
      isActive: isActive ?? this.isActive,
      position: position ?? this.position,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'linkId': linkId,
      'userId': userId,
      'title': title,
      'url': url,
      'icon': icon,
      'clicks': clicks,
      'isActive': isActive,
      'position': position,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory LinkModel.fromMap(Map<String, dynamic> map) {
    return LinkModel(
      linkId: map['linkId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      url: map['url'] as String? ?? '',
      icon: map['icon'] as String? ?? 'link',
      clicks: map['clicks'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      position: map['position'] as int? ?? 0,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
