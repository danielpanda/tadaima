import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadaima/models/session.dart';
import 'package:tadaima/models/task.dart';
import 'package:tadaima/notifications/notification_service.dart';
import 'package:tadaima/storage/storage_service.dart';
import 'package:tadaima/timer/timer_state.dart';
import 'package:uuid/uuid.dart';

class TimerCubit extends Cubit<TimerState> {
  TimerCubit(this._storageService, this._notificationService)
      : super(const TimerState());

  final StorageService _storageService;
  final NotificationService _notificationService;
  Timer? _ticker;

  void loadActiveSession() {
    final session = _storageService.getActiveSession();
    if (session != null) {
      if (session.status == SessionStatus.running) {
        emit(
          state.copyWith(
            session: session,
            status: TimerStatus.running,
          ),
        );
        _tick(); // Calculate initial remaining
        _startTicker();
      } else if (session.status == SessionStatus.paused) {
        emit(
          state.copyWith(
            session: session,
            status: TimerStatus.paused,
          ),
        );
        _tick();
      }
    }
  }

  Future<void> startTask(String title, int durationSeconds) async {
    final task = Task(id: const Uuid().v4(), title: title);
    await _storageService.saveTask(task);

    final session = Session(
      id: const Uuid().v4(),
      taskId: task.id,
      startTime: DateTime.now(),
      durationSeconds: durationSeconds,
      status: SessionStatus.running,
    );
    await _storageService.saveSession(session);

    emit(
      state.copyWith(
        session: session,
        status: TimerStatus.running,
        remainingSeconds: durationSeconds,
      ),
    );

    _startTicker();

    final userName = _storageService.getUserName() ?? 'Friend';
    await _notificationService.showNotification(
      id: 0,
      title: 'Session Started',
      body: '$userName, time to focus on $title!',
    );
  }

  Future<void> pause() async {
    if (state.session == null || state.status != TimerStatus.running) return;

    _ticker?.cancel();

    final updatedSession = state.session!.copyWith(status: SessionStatus.paused);
    await _storageService.saveSession(updatedSession);

    emit(
      state.copyWith(
        session: updatedSession,
        status: TimerStatus.paused,
      ),
    );
  }

  Future<void> resume() async {
    if (state.session == null || state.status != TimerStatus.paused) return;

    // Adjust startTime so that (now - newStartTime) == elapsed
    final elapsedSeconds =
        state.session!.durationSeconds - state.remainingSeconds;
    final newStartTime =
        DateTime.now().subtract(Duration(seconds: elapsedSeconds));

    final updatedSession = state.session!.copyWith(
      startTime: newStartTime,
      status: SessionStatus.running,
    );
    await _storageService.saveSession(updatedSession);

    emit(
      state.copyWith(
        session: updatedSession,
        status: TimerStatus.running,
      ),
    );
    _startTicker();
  }

  Future<void> stop() async {
    _ticker?.cancel();
    if (state.session != null) {
      final updatedSession =
          state.session!.copyWith(status: SessionStatus.completed);
      await _storageService.saveSession(updatedSession);
    }
    emit(const TimerState());
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Future<void> _tick() async {
    final session = state.session;
    if (session == null) return;

    final now = DateTime.now();
    final elapsed = now.difference(session.startTime).inSeconds;
    final remaining = session.durationSeconds - elapsed;

    if (remaining <= 0) {
      _ticker?.cancel();
      final updatedSession = session.copyWith(status: SessionStatus.completed);
      await _storageService.saveSession(updatedSession);
      emit(
        state.copyWith(
          session: updatedSession,
          remainingSeconds: 0,
          status: TimerStatus.completed,
        ),
      );

      final userName = _storageService.getUserName() ?? 'Friend';
      await _notificationService.showNotification(
        id: 1,
        title: 'Session Completed',
        body: 'Well done $userName! Time for a break?',
      );
    } else {
      emit(state.copyWith(remainingSeconds: remaining));
    }
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
