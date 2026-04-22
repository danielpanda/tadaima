import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive.dart';

part 'session.g.dart';

@HiveType(typeId: 1)
enum SessionStatus {
  @HiveField(0)
  running,
  @HiveField(1)
  paused,
  @HiveField(2)
  completed,
}

@HiveType(typeId: 2)
class Session extends Equatable {
  const Session({
    required this.id,
    required this.taskId,
    required this.startTime,
    required this.durationSeconds,
    this.status = SessionStatus.running,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String taskId;

  @HiveField(2)
  final DateTime startTime;

  @HiveField(3)
  final int durationSeconds;

  @HiveField(4)
  final SessionStatus status;

  @override
  List<Object?> get props => [id, taskId, startTime, durationSeconds, status];

  Session copyWith({
    String? id,
    String? taskId,
    DateTime? startTime,
    int? durationSeconds,
    SessionStatus? status,
  }) {
    return Session(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      startTime: startTime ?? this.startTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      status: status ?? this.status,
    );
  }
}
