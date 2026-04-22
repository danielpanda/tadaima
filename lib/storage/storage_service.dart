import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:tadaima/models/session.dart';
import 'package:tadaima/models/task.dart';

class StorageService {
  static const String _tasksBoxName = 'tasks';
  static const String _sessionsBoxName = 'sessions';
  static const String _settingsBoxName = 'settings';

  static const String _userNameKey = 'user_name';

  Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive
      ..registerAdapter(TaskAdapter())
      ..registerAdapter(SessionStatusAdapter())
      ..registerAdapter(SessionAdapter());

    // Open boxes
    await Hive.openBox<Task>(_tasksBoxName);
    await Hive.openBox<Session>(_sessionsBoxName);
    await Hive.openBox<dynamic>(_settingsBoxName);
  }

  // Task methods
  Box<Task> get _tasksBox => Hive.box<Task>(_tasksBoxName);
  
  Future<void> saveTask(Task task) async {
    await _tasksBox.put(task.id, task);
  }

  List<Task> getTasks() {
    return _tasksBox.values.toList();
  }

  // Session methods
  Box<Session> get _sessionsBox => Hive.box<Session>(_sessionsBoxName);

  Future<void> saveSession(Session session) async {
    await _sessionsBox.put(session.id, session);
  }

  Session? getActiveSession() {
    try {
      return _sessionsBox.values.firstWhere(
        (s) =>
            s.status == SessionStatus.running ||
            s.status == SessionStatus.paused,
      );
    } on StateError catch (_) {
      return null;
    }
  }

  List<Session> getSessions() {
    return _sessionsBox.values.toList();
  }

  // Settings
  Box<dynamic> get _settingsBox => Hive.box<dynamic>(_settingsBoxName);

  String? getUserName() {
    return _settingsBox.get(_userNameKey) as String?;
  }

  Future<void> setUserName(String name) async {
    await _settingsBox.put(_userNameKey, name);
  }
}
