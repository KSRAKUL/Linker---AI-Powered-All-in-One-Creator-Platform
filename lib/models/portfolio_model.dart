import 'package:cloud_firestore/cloud_firestore.dart';

/// Portfolio model containing projects, skills, and experience.
class PortfolioModel {
  final String portfolioId;
  final String userId;
  final List<Map<String, dynamic>> projects;
  final List<String> skills;
  final List<Map<String, dynamic>> experience;

  const PortfolioModel({
    required this.portfolioId,
    required this.userId,
    this.projects = const [],
    this.skills = const [],
    this.experience = const [],
  });

  PortfolioModel copyWith({
    List<Map<String, dynamic>>? projects,
    List<String>? skills,
    List<Map<String, dynamic>>? experience,
  }) {
    return PortfolioModel(
      portfolioId: portfolioId,
      userId: userId,
      projects: projects ?? this.projects,
      skills: skills ?? this.skills,
      experience: experience ?? this.experience,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'portfolioId': portfolioId,
      'userId': userId,
      'projects': projects,
      'skills': skills,
      'experience': experience,
      'updatedAt': Timestamp.now(),
    };
  }

  factory PortfolioModel.fromMap(Map<String, dynamic> map) {
    return PortfolioModel(
      portfolioId: map['portfolioId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      projects: List<Map<String, dynamic>>.from(
        (map['projects'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
      ),
      skills: List<String>.from(map['skills'] as List? ?? []),
      experience: List<Map<String, dynamic>>.from(
        (map['experience'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
      ),
    );
  }

  factory PortfolioModel.empty(String userId) {
    return PortfolioModel(portfolioId: userId, userId: userId);
  }
}
