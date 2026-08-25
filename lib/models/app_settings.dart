import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../design_system/tokens.dart';

class AppSettings {
  final String id;
  final bool autoAssignDailyChores;
  final bool requireApprovalForRewards;
  final bool enableNotifications;
  final String parentPin;
  final String parentName;
  final String parentAvatar;
  final String parentPhotoPath;
  final int? parentColorArgb;
  final String householdId;
  final String pairCode;
  final String deviceRole;
  final String deviceChildId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasParentPin => parentPin.length == 4;
  bool get isPaired => householdId.isNotEmpty;
  bool get isParentDevice => deviceRole == 'parent';
  bool get isChildDevice => deviceRole == 'child';

  Color get parentColor =>
      AppTokens.fromArgb(parentColorArgb, AppTokens.primary);

  AppSettings({
    String? id,
    this.autoAssignDailyChores = true,
    this.requireApprovalForRewards = true,
    this.enableNotifications = true,
    this.parentPin = '',
    this.parentName = 'Parent',
    this.parentAvatar = '🧑',
    this.parentPhotoPath = '',
    this.parentColorArgb,
    this.householdId = '',
    this.pairCode = '',
    this.deviceRole = '',
    this.deviceChildId = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  static const Object _keep = Object();

  AppSettings copyWith({
    String? id,
    bool? autoAssignDailyChores,
    bool? requireApprovalForRewards,
    bool? enableNotifications,
    String? parentPin,
    String? parentName,
    String? parentAvatar,
    Object? parentPhotoPath = _keep,
    Object? parentColorArgb = _keep,
    String? householdId,
    String? pairCode,
    String? deviceRole,
    String? deviceChildId,
    DateTime? updatedAt,
  }) {
    return AppSettings(
      id: id ?? this.id,
      autoAssignDailyChores: autoAssignDailyChores ?? this.autoAssignDailyChores,
      requireApprovalForRewards: requireApprovalForRewards ?? this.requireApprovalForRewards,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      parentPin: parentPin ?? this.parentPin,
      parentName: parentName ?? this.parentName,
      parentAvatar: parentAvatar ?? this.parentAvatar,
      parentPhotoPath: identical(parentPhotoPath, _keep)
          ? this.parentPhotoPath
          : parentPhotoPath as String? ?? '',
      parentColorArgb: identical(parentColorArgb, _keep)
          ? this.parentColorArgb
          : parentColorArgb as int?,
      householdId: householdId ?? this.householdId,
      pairCode: pairCode ?? this.pairCode,
      deviceRole: deviceRole ?? this.deviceRole,
      deviceChildId: deviceChildId ?? this.deviceChildId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'autoAssignDailyChores': autoAssignDailyChores,
      'requireApprovalForRewards': requireApprovalForRewards,
      'enableNotifications': enableNotifications,
      'parentPin': parentPin,
      'parentName': parentName,
      'parentAvatar': parentAvatar,
      'parentPhotoPath': parentPhotoPath,
      'parentColorArgb': parentColorArgb,
      'householdId': householdId,
      'pairCode': pairCode,
      'deviceRole': deviceRole,
      'deviceChildId': deviceChildId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      id: json['id'],
      autoAssignDailyChores: json['autoAssignDailyChores'] ?? true,
      requireApprovalForRewards: json['requireApprovalForRewards'] ?? true,
      enableNotifications: json['enableNotifications'] ?? true,
      parentPin: json['parentPin'] ?? '',
      parentName: json['parentName'] ?? 'Parent',
      parentAvatar: json['parentAvatar'] ?? '🧑',
      parentPhotoPath: json['parentPhotoPath'] ?? '',
      parentColorArgb: json['parentColorArgb'] as int?,
      householdId: json['householdId'] ?? '',
      pairCode: json['pairCode'] ?? '',
      deviceRole: json['deviceRole'] ?? '',
      deviceChildId: json['deviceChildId'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
