import 'package:cloud_firestore/cloud_firestore.dart';

/// User profile model.
class UserModel {
  final String uid;
  final String username;
  final String displayName;
  final String bio;
  final String photoUrl;
  final String coverUrl;
  final String theme;
  final String category;
  final Map<String, String> socialLinks;
  final DateTime createdAt;
  final int profileViews;

  const UserModel({
    required this.uid,
    required this.username,
    required this.displayName,
    this.bio = '',
    this.photoUrl = '',
    this.coverUrl = '',
    this.theme = 'Indigo Pro',
    this.category = 'Creator',
    this.socialLinks = const {},
    required this.createdAt,
    this.profileViews = 0,
  });

  UserModel copyWith({
    String? username,
    String? displayName,
    String? bio,
    String? photoUrl,
    String? coverUrl,
    String? theme,
    String? category,
    Map<String, String>? socialLinks,
    int? profileViews,
  }) {
    return UserModel(
      uid: uid,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      theme: theme ?? this.theme,
      category: category ?? this.category,
      socialLinks: socialLinks ?? this.socialLinks,
      createdAt: createdAt,
      profileViews: profileViews ?? this.profileViews,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'displayName': displayName,
      'bio': bio,
      'photoUrl': photoUrl,
      'coverUrl': coverUrl,
      'theme': theme,
      'category': category,
      'socialLinks': socialLinks,
      'createdAt': Timestamp.fromDate(createdAt),
      'profileViews': profileViews,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      username: map['username'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      coverUrl: map['coverUrl'] as String? ?? '',
      theme: map['theme'] as String? ?? 'Indigo Pro',
      category: map['category'] as String? ?? 'Creator',
      socialLinks: Map<String, String>.from(map['socialLinks'] as Map? ?? {}),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      profileViews: map['profileViews'] as int? ?? 0,
    );
  }

  /// Creates an empty model for a new user.
  factory UserModel.empty(String uid) {
    return UserModel(
      uid: uid,
      username: '',
      displayName: '',
      createdAt: DateTime.now(),
    );
  }
}
