import 'package:equatable/equatable.dart';
import 'package:tadaima/models/session.dart';

enum TimerStatus { initial, running, paused, completed }

class TimerState extends Equatable {
  const TimerState({
    this.session,
    this.remainingSeconds = 0,
    this.status = TimerStatus.initial,
  });

  final Session? session;
  final int remainingSeconds;
  final TimerStatus status;

  @override
  List<Object?> get props => [session, remainingSeconds, status];

  TimerState copyWith({
    Session? session,
    int? remainingSeconds,
    TimerStatus? status,
  }) {
    return TimerState(
      session: session ?? this.session,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      status: status ?? this.status,
    );
  }
}
