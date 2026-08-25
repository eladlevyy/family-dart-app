import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../design_system/tokens.dart';

class Child {
  final String id;
  final String name;
  final String avatarUrl; // emoji fallback
  final String photoPath;
  final int? colorArgb;
  final int totalPoints;
  final int currentStreak;
  final DateTime? lastCompletedDate;
  final List<String> completedChoreIds;
  final Map<String, int> rewardRedemptions; // rewardId -> count
  final DateTime createdAt;

  Color get color => AppTokens.fromArgb(colorArgb, AppTokens.kidColor(name));

  Child({
    String? id,
    required this.name,
    required this.avatarUrl,
    this.photoPath = '',
    this.colorArgb,
    this.totalPoints = 0,
    this.currentStreak = 0,
    this.lastCompletedDate,
    List<String>? completedChoreIds,
    Map<String, int>? rewardRedemptions,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        completedChoreIds = completedChoreIds ?? [],
        rewardRedemptions = rewardRedemptions ?? {},
        createdAt = createdAt ?? DateTime.now();

  static const Object _keep = Object();

  Child copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    Object? photoPath = _keep,
    Object? colorArgb = _keep,
    int? totalPoints,
    int? currentStreak,
    DateTime? lastCompletedDate,
    List<String>? completedChoreIds,
    Map<String, int>? rewardRedemptions,
    DateTime? createdAt,
  }) {
    return Child(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      photoPath: identical(photoPath, _keep) ? this.photoPath : photoPath as String? ?? '',
      colorArgb: identical(colorArgb, _keep) ? this.colorArgb : colorArgb as int?,
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      completedChoreIds: completedChoreIds ?? this.completedChoreIds,
      rewardRedemptions: rewardRedemptions ?? this.rewardRedemptions,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatarUrl': avatarUrl,
      'photoPath': photoPath,
      'colorArgb': colorArgb,
      'totalPoints': totalPoints,
      'currentStreak': currentStreak,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
      'completedChoreIds': completedChoreIds,
      'rewardRedemptions': rewardRedemptions,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'],
      name: json['name'],
      avatarUrl: json['avatarUrl'],
      photoPath: json['photoPath'] ?? '',
      colorArgb: json['colorArgb'] is num ? (json['colorArgb'] as num).toInt() : null,
      totalPoints: json['totalPoints'] is num ? (json['totalPoints'] as num).toInt() : 0,
      currentStreak: json['currentStreak'] is num ? (json['currentStreak'] as num).toInt() : 0,
      lastCompletedDate: json['lastCompletedDate'] != null
          ? DateTime.tryParse(json['lastCompletedDate'].toString())
          : null,
      completedChoreIds: json['completedChoreIds'] != null
          ? List<String>.from(json['completedChoreIds'])
          : [],
      rewardRedemptions: json['rewardRedemptions'] != null
          ? Map<String, int>.from(json['rewardRedemptions'])
          : {},
      createdAt: DateTime.tryParse('${json['createdAt']}') ?? DateTime.now(),
    );
  }

  void addPoints(int points) {
    // This will be handled by the provider
  }

  bool get hasCompletedChoreToday {
    if (lastCompletedDate == null) return false;
    final now = DateTime.now();
    return lastCompletedDate!.year == now.year &&
        lastCompletedDate!.month == now.month &&
        lastCompletedDate!.day == now.day;
  }
}