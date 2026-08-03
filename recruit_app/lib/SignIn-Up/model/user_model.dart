// lib/SignIn-Up/model/user_model.dart
import 'package:hive/hive.dart';

part 'user_model.g.dart'; // This line is crucial!

@HiveType(typeId: 0)
class User {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String role;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime? updatedAt;

  // Personal Information
  @HiveField(6)
  final String? firstName;

  @HiveField(7)
  final String? lastName;

  @HiveField(8)
  final String? nickname;

  @HiveField(9)
  final String? pronouns;

  // Professional Information
  @HiveField(10)
  final String? headline;

  @HiveField(11)
  final String? title;

  @HiveField(12)
  final String? company;

  @HiveField(13)
  final String? companyTag;

  @HiveField(14)
  final String? industry;

  // Location
  @HiveField(15)
  final String? location;

  @HiveField(16)
  final String? city;

  // Links & Social
  @HiveField(17)
  final String? githubUrl;

  @HiveField(18)
  final String? publicProfileUrl;

  @HiveField(19)
  final String? profileImageUrl;

  @HiveField(20)
  final int? connections;

  // Arrays
  @HiveField(21)
  final List<Experience>? experience;

  @HiveField(22)
  final List<Education>? education;

  @HiveField(23)
  final List<Skill>? skills;

  // Counts
  @HiveField(24)
  final int? totalEducationCount;

  @HiveField(25)
  final int? totalSkillCount;

  @HiveField(26)
  final bool? verified;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.createdAt,
    this.updatedAt,
    this.firstName,
    this.lastName,
    this.nickname,
    this.pronouns,
    this.headline,
    this.title,
    this.company,
    this.companyTag,
    this.industry,
    this.location,
    this.city,
    this.githubUrl,
    this.publicProfileUrl,
    this.profileImageUrl,
    this.connections,
    this.experience,
    this.education,
    this.skills,
    this.totalEducationCount,
    this.totalSkillCount,
    this.verified,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? 'user',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      firstName: json['first_name'],
      lastName: json['last_name'],
      nickname: json['nickname'],
      pronouns: json['pronouns'],
      headline: json['headline'],
      title: json['title'],
      company: json['company'],
      companyTag: json['company_tag'],
      industry: json['industry'],
      location: json['location'],
      city: json['city'],
      githubUrl: json['github_url'],
      publicProfileUrl: json['public_profile_url'],
      profileImageUrl: json['profile_image_url'],
      connections: json['connections'] ?? 0,
      experience: json['experience'] != null
          ? (json['experience'] as List)
                .map((e) => Experience.fromJson(e))
                .toList()
          : null,
      education: json['education'] != null
          ? (json['education'] as List)
                .map((e) => Education.fromJson(e))
                .toList()
          : null,
      skills: json['skills'] != null
          ? (json['skills'] as List).map((e) => Skill.fromJson(e)).toList()
          : null,
      totalEducationCount: json['total_education_count'] ?? 0,
      totalSkillCount: json['total_skill_count'] ?? 0,
      verified: json['verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'first_name': firstName,
      'last_name': lastName,
      'nickname': nickname,
      'pronouns': pronouns,
      'headline': headline,
      'title': title,
      'company': company,
      'company_tag': companyTag,
      'industry': industry,
      'location': location,
      'city': city,
      'github_url': githubUrl,
      'public_profile_url': publicProfileUrl,
      'profile_image_url': profileImageUrl,
      'connections': connections,
      'experience': experience?.map((e) => e.toJson()).toList(),
      'education': education?.map((e) => e.toJson()).toList(),
      'skills': skills?.map((e) => e.toJson()).toList(),
      'total_education_count': totalEducationCount,
      'total_skill_count': totalSkillCount,
      'verified': verified,
    };
  }

  // Helper Methods
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return name;
  }

  String get displayName {
    if (nickname != null && nickname!.isNotEmpty) {
      return '$firstName ($nickname) $lastName';
    }
    return fullName;
  }

  bool get hasProfileImage =>
      profileImageUrl != null && profileImageUrl!.isNotEmpty;

  bool get hasExperience => experience != null && experience!.isNotEmpty;

  bool get hasEducation => education != null && education!.isNotEmpty;

  bool get hasSkills => skills != null && skills!.isNotEmpty;

  int get experienceCount => experience?.length ?? 0;

  int get educationCount => education?.length ?? 0;

  int get skillCount => skills?.length ?? 0;
}

// Experience Model
@HiveType(typeId: 1)
class Experience {
  @HiveField(0)
  final String? title;

  @HiveField(1)
  final String? company;

  @HiveField(2)
  final String? summary;

  @HiveField(3)
  final String? location;

  @HiveField(4)
  final String? dateRange;

  @HiveField(5)
  final String? companyTag;

  @HiveField(6)
  final String? skillsNote;

  @HiveField(7)
  final String? employmentType;

  Experience({
    this.title,
    this.company,
    this.summary,
    this.location,
    this.dateRange,
    this.companyTag,
    this.skillsNote,
    this.employmentType,
  });

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      title: json['title'],
      company: json['company'],
      summary: json['summary'],
      location: json['location'],
      dateRange: json['dateRange'],
      companyTag: json['companyTag'],
      skillsNote: json['skillsNote'],
      employmentType: json['employmentType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'company': company,
      'summary': summary,
      'location': location,
      'dateRange': dateRange,
      'companyTag': companyTag,
      'skillsNote': skillsNote,
      'employmentType': employmentType,
    };
  }
}

// Education Model
@HiveType(typeId: 2)
class Education {
  @HiveField(0)
  final String? degree;

  @HiveField(1)
  final String? school;

  @HiveField(2)
  final String? dateRange;

  @HiveField(3)
  final String? skillsNote;

  Education({this.degree, this.school, this.dateRange, this.skillsNote});

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      degree: json['degree'],
      school: json['school'],
      dateRange: json['dateRange'],
      skillsNote: json['skillsNote'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'degree': degree,
      'school': school,
      'dateRange': dateRange,
      'skillsNote': skillsNote,
    };
  }
}

// Skill Model
@HiveType(typeId: 3)
class Skill {
  @HiveField(0)
  final String? name;

  @HiveField(1)
  final String? context;

  Skill({this.name, this.context});

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(name: json['name'], context: json['context']);
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'context': context};
  }
}
