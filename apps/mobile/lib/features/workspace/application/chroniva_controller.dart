import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../domain/chroniva_models.dart';

const _storageKey = 'chroniva_mobile_state_v2_fresh';

class ChronivaState {
  final bool isInitializing;
  final bool isAuthenticated;
  final bool onboardingCompleted;
  final bool isDarkMode;
  final bool faceIdEnabled;
  final int currentTabIndex;
  final String userName;
  final String userEmail;
  final String userRole;
  final String workStartTime;
  final String workEndTime;
  final int defaultFocusMinutes;
  final String planName;
  final List<ChronivaTask> tasks;
  final List<CalendarEvent> events;
  final List<ChronivaProject> projects;
  final List<ChronivaGoal> goals;
  final List<ChronivaHabit> habits;
  final List<ChronivaNote> notes;
  final List<ChronivaNotification> notifications;
  final int focusMinutesCompletedToday;
  final int focusSecondsRemaining;
  final bool isFocusRunning;
  final String activeFocusTaskTitle;
  final bool aiSuggestionDismissed;
  final bool aiSuggestionApplied;

  const ChronivaState({
    required this.isInitializing,
    required this.isAuthenticated,
    required this.onboardingCompleted,
    required this.isDarkMode,
    required this.faceIdEnabled,
    required this.currentTabIndex,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    required this.workStartTime,
    required this.workEndTime,
    required this.defaultFocusMinutes,
    required this.planName,
    required this.tasks,
    required this.events,
    required this.projects,
    required this.goals,
    required this.habits,
    required this.notes,
    required this.notifications,
    required this.focusMinutesCompletedToday,
    required this.focusSecondsRemaining,
    required this.isFocusRunning,
    required this.activeFocusTaskTitle,
    required this.aiSuggestionDismissed,
    required this.aiSuggestionApplied,
  });

  int get completedTasksCount => tasks.where((t) => t.completed).length;
  int get overdueTasksCount => tasks.where((t) => t.isOverdue && !t.completed).length;
  int get unreadNotificationsCount => notifications.where((n) => n.unread).length;
  bool get hasScheduleConflict => events.any((e) => e.hasConflict);

  double get dailyProgress {
    if (tasks.isEmpty) return 0;
    return (completedTasksCount / tasks.length).clamp(0.0, 1.0);
  }

  int get habitsCompletionPercent {
    if (habits.isEmpty) return 0;
    final done = habits.where((h) => h.completedToday).length;
    return ((done / habits.length) * 100).round();
  }

  String get formattedFocusRemaining {
    final m = (focusSecondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (focusSecondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get formattedFocusToday {
    final h = focusMinutesCompletedToday ~/ 60;
    final m = focusMinutesCompletedToday % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  ChronivaState copyWith({
    bool? isInitializing,
    bool? isAuthenticated,
    bool? onboardingCompleted,
    bool? isDarkMode,
    bool? faceIdEnabled,
    int? currentTabIndex,
    String? userName,
    String? userEmail,
    String? userRole,
    String? workStartTime,
    String? workEndTime,
    int? defaultFocusMinutes,
    String? planName,
    List<ChronivaTask>? tasks,
    List<CalendarEvent>? events,
    List<ChronivaProject>? projects,
    List<ChronivaGoal>? goals,
    List<ChronivaHabit>? habits,
    List<ChronivaNote>? notes,
    List<ChronivaNotification>? notifications,
    int? focusMinutesCompletedToday,
    int? focusSecondsRemaining,
    bool? isFocusRunning,
    String? activeFocusTaskTitle,
    bool? aiSuggestionDismissed,
    bool? aiSuggestionApplied,
  }) {
    return ChronivaState(
      isInitializing: isInitializing ?? this.isInitializing,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      faceIdEnabled: faceIdEnabled ?? this.faceIdEnabled,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userRole: userRole ?? this.userRole,
      workStartTime: workStartTime ?? this.workStartTime,
      workEndTime: workEndTime ?? this.workEndTime,
      defaultFocusMinutes: defaultFocusMinutes ?? this.defaultFocusMinutes,
      planName: planName ?? this.planName,
      tasks: tasks ?? this.tasks,
      events: events ?? this.events,
      projects: projects ?? this.projects,
      goals: goals ?? this.goals,
      habits: habits ?? this.habits,
      notes: notes ?? this.notes,
      notifications: notifications ?? this.notifications,
      focusMinutesCompletedToday: focusMinutesCompletedToday ?? this.focusMinutesCompletedToday,
      focusSecondsRemaining: focusSecondsRemaining ?? this.focusSecondsRemaining,
      isFocusRunning: isFocusRunning ?? this.isFocusRunning,
      activeFocusTaskTitle: activeFocusTaskTitle ?? this.activeFocusTaskTitle,
      aiSuggestionDismissed: aiSuggestionDismissed ?? this.aiSuggestionDismissed,
      aiSuggestionApplied: aiSuggestionApplied ?? this.aiSuggestionApplied,
    );
  }
}

class ChronivaController extends Notifier<ChronivaState> {
  Timer? _focusTimer;

  @override
  ChronivaState build() {
    ref.onDispose(() => _focusTimer?.cancel());
    Future.microtask(_hydrateFromStorage);
    return _freshState();
  }

  /// État 100 % vierge pour un nouvel utilisateur.
  ChronivaState _freshState() => const ChronivaState(
        isInitializing: true,
        isAuthenticated: false,
        onboardingCompleted: false,
        isDarkMode: false,
        faceIdEnabled: false,
        currentTabIndex: 0,
        userName: '',
        userEmail: '',
        userRole: 'Personnel',
        workStartTime: '08:30',
        workEndTime: '18:00',
        defaultFocusMinutes: 25,
        planName: 'Chroniva Free · 0 FCFA',
        focusMinutesCompletedToday: 0,
        focusSecondsRemaining: 25 * 60,
        isFocusRunning: false,
        activeFocusTaskTitle: 'Session libre',
        aiSuggestionDismissed: false,
        aiSuggestionApplied: false,
        tasks: [],
        events: [],
        projects: [],
        goals: [],
        habits: [],
        notes: [],
        notifications: [],
      );

  Future<void> _hydrateFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        state = state.copyWith(
          isAuthenticated: data['isAuthenticated'] as bool? ?? false,
          onboardingCompleted: data['onboardingCompleted'] as bool? ?? false,
          isDarkMode: data['isDarkMode'] as bool? ?? false,
          faceIdEnabled: data['faceIdEnabled'] as bool? ?? false,
          userName: data['userName'] as String? ?? '',
          userEmail: data['userEmail'] as String? ?? '',
          userRole: data['userRole'] as String? ?? 'Personnel',
          workStartTime: data['workStartTime'] as String? ?? '08:30',
          workEndTime: data['workEndTime'] as String? ?? '18:00',
          defaultFocusMinutes: data['defaultFocusMinutes'] as int? ?? 25,
          focusMinutesCompletedToday: data['focusMinutesCompletedToday'] as int? ?? 0,
          tasks: data['tasks'] != null
              ? (data['tasks'] as List).map((e) => ChronivaTask.fromJson(e as Map<String, dynamic>)).toList()
              : const [],
          events: data['events'] != null
              ? (data['events'] as List).map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>)).toList()
              : const [],
          habits: data['habits'] != null
              ? (data['habits'] as List).map((e) => ChronivaHabit.fromJson(e as Map<String, dynamic>)).toList()
              : const [],
          notes: data['notes'] != null
              ? (data['notes'] as List).map((e) => ChronivaNote.fromJson(e as Map<String, dynamic>)).toList()
              : const [],
        );
      }
    } catch (_) {
      // Ignore cache read error
    } finally {
      await Future.delayed(const Duration(milliseconds: 550));
      state = state.copyWith(isInitializing: false);
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode({
          'isAuthenticated': state.isAuthenticated,
          'onboardingCompleted': state.onboardingCompleted,
          'isDarkMode': state.isDarkMode,
          'faceIdEnabled': state.faceIdEnabled,
          'userName': state.userName,
          'userEmail': state.userEmail,
          'userRole': state.userRole,
          'workStartTime': state.workStartTime,
          'workEndTime': state.workEndTime,
          'defaultFocusMinutes': state.defaultFocusMinutes,
          'focusMinutesCompletedToday': state.focusMinutesCompletedToday,
          'tasks': state.tasks.map((t) => t.toJson()).toList(),
          'events': state.events.map((e) => e.toJson()).toList(),
          'habits': state.habits.map((h) => h.toJson()).toList(),
          'notes': state.notes.map((n) => n.toJson()).toList(),
        }),
      );
    } catch (_) {
      // Ignore persistence error
    }
  }

  void login({
    bool skipOnboarding = false,
    String? name,
    String? email,
    String? role,
  }) {
    final cleanEmail = (email ?? '').trim();
    final derivedName = cleanEmail.contains('@') ? cleanEmail.split('@').first : '';
    final cleanName = (name ?? '').trim().isNotEmpty ? name!.trim() : derivedName;
    state = state.copyWith(
      isAuthenticated: true,
      onboardingCompleted: skipOnboarding ? true : state.onboardingCompleted,
      userName: cleanName.isNotEmpty ? cleanName : state.userName,
      userEmail: cleanEmail.isNotEmpty ? cleanEmail : state.userEmail,
      userRole: role ?? state.userRole,
    );
    _persist();
  }

  void completeOnboarding({
    String? workStart,
    String? workEnd,
    int? focusMinutes,
  }) {
    final mins = focusMinutes ?? state.defaultFocusMinutes;
    state = state.copyWith(
      isAuthenticated: true,
      onboardingCompleted: true,
      workStartTime: workStart ?? state.workStartTime,
      workEndTime: workEnd ?? state.workEndTime,
      defaultFocusMinutes: mins,
      focusSecondsRemaining: mins * 60,
    );
    _persist();
  }

  Future<void> resetAllData() async {
    _focusTimer?.cancel();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    state = _freshState().copyWith(isInitializing: false);
  }

  void logout() {
    _focusTimer?.cancel();
    state = state.copyWith(
      isAuthenticated: false,
      onboardingCompleted: false,
      isFocusRunning: false,
      currentTabIndex: 0,
    );
    _persist();
  }

  void setTab(int index) => state = state.copyWith(currentTabIndex: index);

  void toggleDarkMode(bool value) {
    state = state.copyWith(isDarkMode: value);
    _persist();
  }

  void toggleFaceId(bool value) {
    state = state.copyWith(faceIdEnabled: value);
    _persist();
  }

  void toggleTask(String taskId) {
    final updated = state.tasks
        .map((t) => t.id == taskId ? t.copyWith(completed: !t.completed) : t)
        .toList();
    state = state.copyWith(tasks: updated);
    _persist();
  }

  void deleteTask(String taskId) {
    state = state.copyWith(tasks: state.tasks.where((t) => t.id != taskId).toList());
    _persist();
  }

  void restoreTask(ChronivaTask task) {
    state = state.copyWith(tasks: [task, ...state.tasks]);
    _persist();
  }

  void toggleSubtask(String taskId, String subtaskId) {
    final updated = state.tasks.map((t) {
      if (t.id != taskId) return t;
      final subs = t.subtasks
          .map((s) => s.id == subtaskId ? s.copyWith(done: !s.done) : s)
          .toList();
      return t.copyWith(subtasks: subs);
    }).toList();
    state = state.copyWith(tasks: updated);
    _persist();
  }

  void addSubtask(String taskId, String title) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final updated = state.tasks.map((t) {
      if (t.id != taskId) return t;
      final newSub = SubTask(id: 'sub_${DateTime.now().millisecondsSinceEpoch}', title: clean);
      return t.copyWith(subtasks: [...t.subtasks, newSub]);
    }).toList();
    state = state.copyWith(tasks: updated);
    _persist();
  }

  void addTask({
    required String title,
    required TaskPriority priority,
    required String projectTag,
    String dueLabel = "Aujourd'hui",
  }) {
    final task = ChronivaTask(
      id: 't_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      priority: priority,
      projectTag: projectTag,
      dueLabel: dueLabel,
    );
    state = state.copyWith(
      tasks: [task, ...state.tasks],
      activeFocusTaskTitle: state.activeFocusTaskTitle == 'Session libre' ? title : state.activeFocusTaskTitle,
    );
    _persist();
  }

  void addProject({
    required String name,
    required String dueDate,
    TaskPriority priority = TaskPriority.normale,
  }) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    final colors = [ChronivaColors.primaryBlue, ChronivaColors.accentViolet, ChronivaColors.success];
    final project = ChronivaProject(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      name: clean,
      tag: '#${clean.split(' ').first}',
      dueDate: dueDate,
      priority: priority,
      color: colors[state.projects.length % colors.length],
      baseCompleted: 0,
      baseTotal: 0,
    );
    state = state.copyWith(projects: [...state.projects, project]);
  }

  void addGoal({
    required String title,
    required int target,
    required String unit,
    String category = 'Personnel',
  }) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final goal = ChronivaGoal(
      id: 'g_${DateTime.now().millisecondsSinceEpoch}',
      title: clean,
      category: category,
      current: 0,
      target: target > 0 ? target : 10,
      unit: unit.isEmpty ? 'unités' : unit,
      dueDate: 'Cette année',
    );
    state = state.copyWith(goals: [...state.goals, goal]);
  }

  void addEvent({
    required String title,
    required String category,
    required int startHour,
    required int endHour,
  }) {
    final validEnd = endHour > startHour ? endHour : startHour + 1;
    final hasConflict = state.events.any(
      (e) => startHour < e.endHour && validEnd > e.startHour,
    );
    final event = CalendarEvent(
      id: 'e_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subtitle: 'Planifié sur mobile · UTC+0',
      category: category,
      startHour: startHour,
      startMinute: 0,
      endHour: validEnd,
      endMinute: 0,
      accentColor: category == 'Focus'
          ? ChronivaColors.accentViolet
          : category == 'Réunion'
              ? ChronivaColors.success
              : ChronivaColors.primaryBlue,
      isFocusBlock: category == 'Focus',
      hasConflict: hasConflict,
    );
    final list = [...state.events, event]
      ..sort((a, b) => (a.startHour * 60 + a.startMinute)
          .compareTo(b.startHour * 60 + b.startMinute));
    state = state.copyWith(events: list);
    _persist();
  }

  void deleteEvent(String eventId) {
    state = state.copyWith(events: state.events.where((e) => e.id != eventId).toList());
    _persist();
  }

  void resolveScheduleConflict() {
    if (state.events.isEmpty) return;
    final sorted = [...state.events]
      ..sort((a, b) => a.startHour.compareTo(b.startHour));
    final resolved = <CalendarEvent>[];
    int lastEnd = 8;
    for (final ev in sorted) {
      final duration = (ev.endHour - ev.startHour).clamp(1, 4);
      final start = ev.startHour < lastEnd ? lastEnd : ev.startHour;
      final end = start + duration;
      resolved.add(ev.copyWith(startHour: start, endHour: end, hasConflict: false));
      lastEnd = end;
    }
    state = state.copyWith(events: resolved, aiSuggestionApplied: true);
    _persist();
  }

  void dismissAiSuggestion() => state = state.copyWith(aiSuggestionDismissed: true);

  void toggleHabit(String habitId) {
    final updated = state.habits.map((h) {
      if (h.id != habitId) return h;
      final nowDone = !h.completedToday;
      return h.copyWith(
        completedToday: nowDone,
        streakDays: nowDone ? h.streakDays + 1 : (h.streakDays > 0 ? h.streakDays - 1 : 0),
      );
    }).toList();
    state = state.copyWith(habits: updated);
    _persist();
  }

  void addHabit(String title, String schedule) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final habit = ChronivaHabit(
      id: 'h_${DateTime.now().millisecondsSinceEpoch}',
      title: clean,
      schedule: schedule.isEmpty ? 'Tous les jours' : schedule,
      iconKey: 'bolt',
      streakDays: 0,
    );
    state = state.copyWith(habits: [...state.habits, habit]);
    _persist();
  }

  void addNote({required String title, required String excerpt, required String projectTag}) {
    final note = ChronivaNote(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      excerpt: excerpt,
      projectTag: projectTag,
      updatedLabel: "À l'instant",
    );
    state = state.copyWith(notes: [note, ...state.notes]);
    _persist();
  }

  void togglePinNote(String noteId) {
    final updated = state.notes
        .map((n) => n.id == noteId ? n.copyWith(pinned: !n.pinned) : n)
        .toList();
    state = state.copyWith(notes: updated);
    _persist();
  }

  void markAllNotificationsRead() {
    final updated = state.notifications.map((n) => n.copyWith(unread: false)).toList();
    state = state.copyWith(notifications: updated);
  }

  void startFocusForTask(String taskTitle) {
    state = state.copyWith(activeFocusTaskTitle: taskTitle);
    if (!state.isFocusRunning) {
      toggleFocusTimer();
    }
  }

  void toggleFocusTimer() {
    if (state.isFocusRunning) {
      _focusTimer?.cancel();
      state = state.copyWith(isFocusRunning: false);
    } else {
      state = state.copyWith(isFocusRunning: true);
      _focusTimer?.cancel();
      _focusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (state.focusSecondsRemaining <= 1) {
          completeFocusSession();
        } else {
          state = state.copyWith(
            focusSecondsRemaining: state.focusSecondsRemaining - 1,
          );
        }
      });
    }
  }

  void resetFocusTimer() {
    _focusTimer?.cancel();
    state = state.copyWith(
      isFocusRunning: false,
      focusSecondsRemaining: state.defaultFocusMinutes * 60,
    );
  }

  void completeFocusSession() {
    _focusTimer?.cancel();
    final totalSecs = state.defaultFocusMinutes * 60;
    final elapsedMinutes = ((totalSecs - state.focusSecondsRemaining) / 60)
        .ceil()
        .clamp(1, state.defaultFocusMinutes);
    state = state.copyWith(
      isFocusRunning: false,
      focusSecondsRemaining: totalSecs,
      focusMinutesCompletedToday: state.focusMinutesCompletedToday + elapsedMinutes,
    );
    _persist();
  }
}

final chronivaProvider =
    NotifierProvider<ChronivaController, ChronivaState>(ChronivaController.new);
