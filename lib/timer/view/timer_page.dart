import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadaima/storage/storage_service.dart';
import 'package:tadaima/timer/timer_cubit.dart';
import 'package:tadaima/timer/timer_state.dart';
import 'package:window_manager/window_manager.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TimerView();
  }
}

class TimerView extends StatefulWidget {
  const TimerView({super.key});

  @override
  State<TimerView> createState() => _TimerViewState();
}

class _TimerViewState extends State<TimerView> {
  final _taskController = TextEditingController();
  int _selectedDuration = 25 * 60; // default 25 mins
  bool _isAlwaysOnTop = false;
  bool _isWidgetMode = false;

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _toggleAlwaysOnTop() async {
    final newValue = !_isAlwaysOnTop;
    await windowManager.setAlwaysOnTop(newValue);
    setState(() => _isAlwaysOnTop = newValue);
  }

  Future<void> _toggleWidgetMode() async {
    final newValue = !_isWidgetMode;
    if (newValue) {
      await windowManager.setSize(const Size(300, 300));
      await windowManager.setResizable(false);
    } else {
      await windowManager.setSize(const Size(800, 600));
      await windowManager.setResizable(true);
      await windowManager.center();
    }
    setState(() => _isWidgetMode = newValue);
  }

  @override
  Widget build(BuildContext context) {
    final userName = context.read<StorageService>().getUserName() ?? 'Friend';

    return Scaffold(
      appBar: AppBar(
        title: _isWidgetMode ? null : Text('Tadaima, $userName'),
        actions: [
          IconButton(
            icon: Icon(_isAlwaysOnTop ? Icons.push_pin : Icons.push_pin_outlined),
            onPressed: _toggleAlwaysOnTop,
            tooltip: 'Toggle Always on Top',
          ),
          IconButton(
            icon: Icon(_isWidgetMode ? Icons.fullscreen : Icons.widgets),
            onPressed: _toggleWidgetMode,
            tooltip: 'Toggle Widget Mode',
          ),
        ],
      ),
      body: BlocBuilder<TimerCubit, TimerState>(
        builder: (context, state) {
          if (state.status == TimerStatus.initial || 
              state.status == TimerStatus.completed) {
            return _buildSetupView(context);
          }
          return _buildTimerView(context, state);
        },
      ),
    );
  }

  Widget _buildSetupView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            controller: _taskController,
            decoration: const InputDecoration(
              labelText: 'What are you working on?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _durationButton(25 * 60, 'Focus (25m)'),
              _durationButton(5 * 60, 'Short Break (5m)'),
              _durationButton(15 * 60, 'Long Break (15m)'),
            ],
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {
              final taskName = _taskController.text.trim();
              if (taskName.isNotEmpty) {
                context.read<TimerCubit>().startTask(taskName, _selectedDuration);
              }
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 50),
            ),
            child: const Text('Start Session'),
          ),
        ],
      ),
    );
  }

  Widget _durationButton(int seconds, String label) {
    final isSelected = _selectedDuration == seconds;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedDuration = seconds);
        }
      },
    );
  }

  Widget _buildTimerView(BuildContext context, TimerState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            state.session?.taskId != null 
                ? 'Task in progress...'
                : 'Session in progress',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 40),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 250,
                height: 250,
                child: CircularProgressIndicator(
                  value: state.session != null 
                      ? state.remainingSeconds / state.session!.durationSeconds
                      : 0,
                  strokeWidth: 10,
                ),
              ),
              Text(
                _formatTime(state.remainingSeconds),
                style: Theme.of(context).textTheme.displayLarge,
              ),
            ],
          ),
          const SizedBox(height: 60),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (state.status == TimerStatus.running)
                IconButton(
                  iconSize: 64,
                  onPressed: () => context.read<TimerCubit>().pause(),
                  icon: const Icon(Icons.pause_circle_filled),
                )
              else if (state.status == TimerStatus.paused)
                IconButton(
                  iconSize: 64,
                  onPressed: () => context.read<TimerCubit>().resume(),
                  icon: const Icon(Icons.play_circle_filled),
                ),
              const SizedBox(width: 24),
              IconButton(
                iconSize: 64,
                onPressed: () => context.read<TimerCubit>().stop(),
                icon: const Icon(Icons.stop_circle),
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
