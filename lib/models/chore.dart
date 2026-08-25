import 'package:uuid/uuid.dart';

enum ChoreFrequency { daily, weekly, monthly, oneTime }

extension ChoreFrequencyLabels on ChoreFrequency {
  String get label {
    switch (this) {
      case ChoreFrequency.daily:
        return 'Every day';
      case ChoreFrequency.weekly:
        return 'Every week';
      case ChoreFrequency.monthly:
        return 'Every month';
      case ChoreFrequency.oneTime:
        return 'One-time';
    }
  }

  String get hint {
    switch (this) {
      case ChoreFrequency.daily:
        return 'Comes back every morning after it is due';
      case ChoreFrequency.weekly:
        return 'Comes back every 7 days after it is due';
      case ChoreFrequency.monthly:
        return 'Comes back every month after it is due';
      case ChoreFrequency.oneTime:
        return 'Stays done until you delete it';
    }
  }
}

enum ChoreStatus { pending, inProgress, completed, overdue }

class Chore {
  final String id;
  final String title;
  final String description;
  final String assignedTo; // child ID
  final int points;
  final ChoreFrequency frequency;
  final DateTime createdAt;
  final DateTime? dueDate;
  final ChoreStatus status;
  final DateTime? completedAt;
  final String? completedBy;
  final List<String>? attachments; // photo URLs for proof

  Chore({
    String? id,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.points,
    required this.frequency,
    DateTime? createdAt,
    this.dueDate,
    this.status = ChoreStatus.pending,
    this.completedAt,
    this.completedBy,
    this.attachments,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  static const Object _keep = Object();

  bool get isRecurring => frequency != ChoreFrequency.oneTime;

  Chore copyWith({
    String? id,
    String? title,
    String? description,
    String? assignedTo,
    int? points,
    ChoreFrequency? frequency,
    DateTime? createdAt,
    Object? dueDate = _keep,
    ChoreStatus? status,
    Object? completedAt = _keep,
    Object? completedBy = _keep,
    List<String>? attachments,
  }) {
    return Chore(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      points: points ?? this.points,
      frequency: frequency ?? this.frequency,
      createdAt: createdAt ?? this.createdAt,
      dueDate: identical(dueDate, _keep) ? this.dueDate : dueDate as DateTime?,
      status: status ?? this.status,
      completedAt: identical(completedAt, _keep) ? this.completedAt : completedAt as DateTime?,
      completedBy: identical(completedBy, _keep) ? this.completedBy : completedBy as String?,
      attachments: attachments ?? this.attachments,
    );
  }

  /// Moves a repeating chore into the current day/week/month once its last due date has passed.
  Chore rolledIntoCurrentPeriod(DateTime now) {
    if (!isRecurring) return this;
    final today = DateTime(now.year, now.month, now.day);
    var next = dueDate ?? createdAt;
    if (!DateTime(next.year, next.month, next.day).isBefore(today)) return this;

    while (DateTime(next.year, next.month, next.day).isBefore(today)) {
      next = addFrequencyPeriod(next, frequency);
    }

    return copyWith(
      dueDate: next,
      status: ChoreStatus.pending,
      completedAt: null,
      completedBy: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'assignedTo': assignedTo,
      'points': points,
      'frequency': frequency.name,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'status': status.name,
      'completedAt': completedAt?.toIso8601String(),
      'completedBy': completedBy,
      'attachments': attachments,
    };
  }

  factory Chore.fromJson(Map<String, dynamic> json) {
    return Chore(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      assignedTo: json['assignedTo'],
      points: json['points'] is num ? (json['points'] as num).toInt() : 0,
      frequency: ChoreFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => ChoreFrequency.daily,
      ),
      createdAt: DateTime.tryParse('${json['createdAt']}') ?? DateTime.now(),
      dueDate: json['dueDate'] != null ? DateTime.tryParse(json['dueDate'].toString()) : null,
      status: ChoreStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ChoreStatus.pending,
      ),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
      completedBy: json['completedBy'],
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'])
          : null,
    );
  }

  bool get isOverdue {
    if (dueDate == null) return false;
    return DateTime.now().isAfter(dueDate!) && status != ChoreStatus.completed;
  }

  String get frequencyLabel => frequency.label;

  String get frequencyHint => frequency.hint;
}

DateTime addFrequencyPeriod(DateTime from, ChoreFrequency frequency) {
  switch (frequency) {
    case ChoreFrequency.daily:
      return DateTime(from.year, from.month, from.day + 1, from.hour, from.minute, from.second);
    case ChoreFrequency.weekly:
      return from.add(const Duration(days: 7));
    case ChoreFrequency.monthly:
      return _addMonths(from, 1);
    case ChoreFrequency.oneTime:
      return from;
  }
}

DateTime _addMonths(DateTime from, int months) {
  final totalMonths = from.month + months;
  final year = from.year + (totalMonths - 1) ~/ 12;
  final month = (totalMonths - 1) % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  final day = from.day > lastDay ? lastDay : from.day;
  return DateTime(year, month, day, from.hour, from.minute, from.second);
}