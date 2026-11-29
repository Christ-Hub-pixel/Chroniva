import 'package:flutter/material.dart';
import '../../../core/theme/chroniva_colors.dart';

enum TaskPriority { basse, normale, haute, urgente }

extension TaskPriorityX on TaskPriority {
  String get label => switch (this) {
        TaskPriority.basse => 'Basse',
        TaskPriority.normale => 'Normale',
        TaskPriority.haute => 'Haute',
        TaskPriority.urgente => 'Urgente',
      };

  Color get color => switch (this) {
        TaskPriority.basse => ChronivaColors.muted,
        TaskPriority.normale => ChronivaColors.primaryBlue,
        TaskPriority.haute => ChronivaColors.warning,
        TaskPriority.urgente => ChronivaColors.danger,
      };
}

class SubTask {
  final String id;
  final String title;
  final bool done;

  const SubTask({required this.id, required this.title, this.done = false});

  SubTask copyWith({String? title, bool? done}) =>
      SubTask(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory SubTask.fromJson(Map<String, dynamic> json) => SubTask(
        id: json['id'] as String,
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
      );
}

class ChronivaTask {
  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final String projectTag;
  final String dueLabel;
  final bool isOverdue;
  final bool isToday;
  final int estimatedMinutes;
  final bool completed;
  final List<SubTask> subtasks;

  const ChronivaTask({
    required this.id,
    required this.title,
    this.description = '',
    required this.priority,
    required this.projectTag,
    required this.dueLabel,
    this.isOverdue = false,
    this.isToday = true,
    this.estimatedMinutes = 45,
    this.completed = false,
    this.subtasks = const [],
  });

  int get completedSubtasks => subtasks.where((s) => s.done).length;

  ChronivaTask copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    String? projectTag,
    String? dueLabel,
    bool? isOverdue,
    bool? isToday,
    int? estimatedMinutes,
    bool? completed,
    List<SubTask>? subtasks,
  }) {
    return ChronivaTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      projectTag: projectTag ?? this.projectTag,
      dueLabel: dueLabel ?? this.dueLabel,
      isOverdue: isOverdue ?? this.isOverdue,
      isToday: isToday ?? this.isToday,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      completed: completed ?? this.completed,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'priority': priority.name,
        'projectTag': projectTag,
        'dueLabel': dueLabel,
        'isOverdue': isOverdue,
        'isToday': isToday,
        'estimatedMinutes': estimatedMinutes,
        'completed': completed,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
      };

  factory ChronivaTask.fromJson(Map<String, dynamic> json) => ChronivaTask(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        priority: TaskPriority.values.firstWhere(
          (p) => p.name == json['priority'],
          orElse: () => TaskPriority.normale,
        ),
        projectTag: json['projectTag'] as String? ?? '#Refonte Web',
        dueLabel: json['dueLabel'] as String? ?? "Aujourd'hui",
        isOverdue: json['isOverdue'] as bool? ?? false,
        isToday: json['isToday'] as bool? ?? true,
        estimatedMinutes: json['estimatedMinutes'] as int? ?? 45,
        completed: json['completed'] as bool? ?? false,
        subtasks: ((json['subtasks'] as List?) ?? [])
            .map((e) => SubTask.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CalendarEvent {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final Color accentColor;
  final bool isFocusBlock;
  final bool hasConflict;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.accentColor,
    this.isFocusBlock = false,
    this.hasConflict = false,
  });

  String get timeRange =>
      '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')} – '
      '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';

  CalendarEvent copyWith({
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
    bool? hasConflict,
  }) {
    return CalendarEvent(
      id: id,
      title: title,
      subtitle: subtitle,
      category: category,
      startHour: startHour ?? this.startHour,
      startMinute: startMinute ?? this.startMinute,
      endHour: endHour ?? this.endHour,
      endMinute: endMinute ?? this.endMinute,
      accentColor: accentColor,
      isFocusBlock: isFocusBlock,
      hasConflict: hasConflict ?? this.hasConflict,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'category': category,
        'startHour': startHour,
        'startMinute': startMinute,
        'endHour': endHour,
        'endMinute': endMinute,
        'accentColor': accentColor.toARGB32(),
        'isFocusBlock': isFocusBlock,
        'hasConflict': hasConflict,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        category: json['category'] as String? ?? 'Projet',
        startHour: json['startHour'] as int? ?? 9,
        startMinute: json['startMinute'] as int? ?? 0,
        endHour: json['endHour'] as int? ?? 10,
        endMinute: json['endMinute'] as int? ?? 0,
        accentColor: Color(json['accentColor'] as int? ?? ChronivaColors.primaryBlue.toARGB32()),
        isFocusBlock: json['isFocusBlock'] as bool? ?? false,
        hasConflict: json['hasConflict'] as bool? ?? false,
      );
}

class ChronivaProject {
  final String id;
  final String name;
  final String tag;
  final String dueDate;
  final TaskPriority priority;
  final Color color;
  final int baseCompleted;
  final int baseTotal;

  const ChronivaProject({
    required this.id,
    required this.name,
    required this.tag,
    required this.dueDate,
    required this.priority,
    required this.color,
    required this.baseCompleted,
    required this.baseTotal,
  });
}

class ChronivaGoal {
  final String id;
  final String title;
  final String category;
  final int current;
  final int target;
  final String unit;
  final String dueDate;

  const ChronivaGoal({
    required this.id,
    required this.title,
    required this.category,
    required this.current,
    required this.target,
    required this.unit,
    required this.dueDate,
  });

  double get progress => target == 0 ? 0 : (current / target).clamp(0.0, 1.0);
}

class ChronivaHabit {
  final String id;
  final String title;
  final String schedule;
  final String iconKey;
  final int streakDays;
  final bool completedToday;

  const ChronivaHabit({
    required this.id,
    required this.title,
    required this.schedule,
    required this.iconKey,
    required this.streakDays,
    this.completedToday = false,
  });

  IconData get icon => switch (iconKey) {
        'run' => Icons.directions_run_rounded,
        'book' => Icons.menu_book_rounded,
        'mind' => Icons.self_improvement_rounded,
        'water' => Icons.water_drop_rounded,
        _ => Icons.bolt_rounded,
      };

  ChronivaHabit copyWith({int? streakDays, bool? completedToday}) => ChronivaHabit(
        id: id,
        title: title,
        schedule: schedule,
        iconKey: iconKey,
        streakDays: streakDays ?? this.streakDays,
        completedToday: completedToday ?? this.completedToday,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'schedule': schedule,
        'iconKey': iconKey,
        'streakDays': streakDays,
        'completedToday': completedToday,
      };

  factory ChronivaHabit.fromJson(Map<String, dynamic> json) => ChronivaHabit(
        id: json['id'] as String,
        title: json['title'] as String,
        schedule: json['schedule'] as String? ?? 'Tous les jours',
        iconKey: json['iconKey'] as String? ?? 'bolt',
        streakDays: json['streakDays'] as int? ?? 0,
        completedToday: json['completedToday'] as bool? ?? false,
      );
}

class ChronivaNote {
  final String id;
  final String title;
  final String excerpt;
  final String projectTag;
  final String updatedLabel;
  final bool pinned;

  const ChronivaNote({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.projectTag,
    required this.updatedLabel,
    this.pinned = false,
  });

  ChronivaNote copyWith({bool? pinned}) => ChronivaNote(
        id: id,
        title: title,
        excerpt: excerpt,
        projectTag: projectTag,
        updatedLabel: updatedLabel,
        pinned: pinned ?? this.pinned,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'excerpt': excerpt,
        'projectTag': projectTag,
        'updatedLabel': updatedLabel,
        'pinned': pinned,
      };

  factory ChronivaNote.fromJson(Map<String, dynamic> json) => ChronivaNote(
        id: json['id'] as String,
        title: json['title'] as String,
        excerpt: json['excerpt'] as String? ?? '',
        projectTag: json['projectTag'] as String? ?? '#Refonte Web',
        updatedLabel: json['updatedLabel'] as String? ?? "À l'instant",
        pinned: json['pinned'] as bool? ?? false,
      );
}

class ChronivaNotification {
  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool unread;
  final Color accent;

  const ChronivaNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.unread = true,
    required this.accent,
  });

  ChronivaNotification copyWith({bool? unread}) => ChronivaNotification(
        id: id,
        title: title,
        body: body,
        timeLabel: timeLabel,
        unread: unread ?? this.unread,
        accent: accent,
      );
}
