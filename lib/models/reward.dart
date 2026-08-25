import 'package:uuid/uuid.dart';

enum RewardCategory { screenTime, toys, treats, activities, custom }

class Reward {
  final String id;
  final String title;
  final String description;
  final int cost; // points required
  final RewardCategory category;
  final String icon; // emoji or asset path
  final bool isActive;
  final int maxRedemptionsPerPeriod; // -1 for unlimited
  final String period; // daily, weekly, monthly
  final DateTime createdAt;

  Reward({
    String? id,
    required this.title,
    required this.description,
    required this.cost,
    required this.category,
    required this.icon,
    this.isActive = true,
    this.maxRedemptionsPerPeriod = -1,
    this.period = 'weekly',
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Reward copyWith({
    String? id,
    String? title,
    String? description,
    int? cost,
    RewardCategory? category,
    String? icon,
    bool? isActive,
    int? maxRedemptionsPerPeriod,
    String? period,
    DateTime? createdAt,
  }) {
    return Reward(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      isActive: isActive ?? this.isActive,
      maxRedemptionsPerPeriod: maxRedemptionsPerPeriod ?? this.maxRedemptionsPerPeriod,
      period: period ?? this.period,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'cost': cost,
      'category': category.name,
      'icon': icon,
      'isActive': isActive,
      'maxRedemptionsPerPeriod': maxRedemptionsPerPeriod,
      'period': period,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      cost: json['cost'],
      category: RewardCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => RewardCategory.custom,
      ),
      icon: json['icon'],
      isActive: json['isActive'] ?? true,
      maxRedemptionsPerPeriod: json['maxRedemptionsPerPeriod'] ?? -1,
      period: json['period'] ?? 'weekly',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  String get categoryLabel {
    switch (category) {
      case RewardCategory.screenTime:
        return 'Screen Time';
      case RewardCategory.toys:
        return 'Toys';
      case RewardCategory.treats:
        return 'Treats';
      case RewardCategory.activities:
        return 'Activities';
      case RewardCategory.custom:
        return 'Custom';
    }
  }
}