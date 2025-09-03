import 'package:flutter/material.dart';
import 'dart:async';
import '../models/timer.dart' as timer_model;

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final List<timer_model.TimerModel> _timers = [];
  final Map<String, Timer> _activeTimers = {};

  @override
  void initState() {
    super.initState();
    _loadTimers();
  }

  void _loadTimers() {
    _timers.addAll([
      timer_model.TimerModel(
        id: '1',
        duration: const Duration(minutes: 25),
        remainingTime: const Duration(minutes: 25),
        isRunning: false,
        isPaused: false,
        label: 'Pomodoro Focus',
        sound: 'gentle',
        vibration: true,
      ),
      timer_model.TimerModel(
        id: '2',
        duration: const Duration(minutes: 5),
        remainingTime: const Duration(minutes: 5),
        isRunning: false,
        isPaused: false,
        label: 'Quick Break',
        sound: 'upbeat',
        vibration: false,
      ),
    ]);
  }

  @override
  void dispose() {
    for (final timer in _activeTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  void _addTimer() {
    _showAddTimerDialog();
  }

  void _startTimer(String id) {
    final timerIndex = _timers.indexWhere((t) => t.id == id);
    if (timerIndex == -1) return;

    final timer = _timers[timerIndex];
    if (timer.isRunning) return;

    _timers[timerIndex] = timer.copyWith(
      isRunning: true,
      isPaused: false,
      startTime: DateTime.now(),
    );

    final activeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTimer(id);
    });

    _activeTimers[id] = activeTimer;
    setState(() {});
  }

  void _pauseTimer(String id) {
    final timerIndex = _timers.indexWhere((t) => t.id == id);
    if (timerIndex == -1) return;

    final timer = _timers[timerIndex];
    if (!timer.isRunning || timer.isPaused) return;

    _timers[timerIndex] = timer.copyWith(isPaused: true);
    _activeTimers[id]?.cancel();
    _activeTimers.remove(id);

    setState(() {});
  }

  void _resumeTimer(String id) {
    final timerIndex = _timers.indexWhere((t) => t.id == id);
    if (timerIndex == -1) return;

    final timer = _timers[timerIndex];
    if (!timer.isRunning || !timer.isPaused) return;

    _timers[timerIndex] = timer.copyWith(isPaused: false);

    final activeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTimer(id);
    });

    _activeTimers[id] = activeTimer;
    setState(() {});
  }

  void _stopTimer(String id) {
    final timerIndex = _timers.indexWhere((t) => t.id == id);
    if (timerIndex == -1) return;

    final timer = _timers[timerIndex];
    
    _timers[timerIndex] = timer.copyWith(
      isRunning: false,
      isPaused: false,
      remainingTime: timer.duration,
      endTime: DateTime.now(),
    );

    _activeTimers[id]?.cancel();
    _activeTimers.remove(id);

    setState(() {});
  }

  void _updateTimer(String id) {
    final timerIndex = _timers.indexWhere((t) => t.id == id);
    if (timerIndex == -1) return;

    final timer = _timers[timerIndex];
    if (!timer.isRunning || timer.isPaused) return;

    final newRemainingTime = timer.remainingTime - const Duration(seconds: 1);
    
    if (newRemainingTime.isNegative || newRemainingTime.inSeconds == 0) {
      _timerCompleted(id);
    } else {
      _timers[timerIndex] = timer.copyWith(remainingTime: newRemainingTime);
      setState(() {});
    }
  }

  void _timerCompleted(String id) {
    final timerIndex = _timers.indexWhere((t) => t.id == id);
    if (timerIndex == -1) return;

    final timer = _timers[timerIndex];
    
    _timers[timerIndex] = timer.copyWith(
      isRunning: false,
      isPaused: false,
      remainingTime: Duration.zero,
      endTime: DateTime.now(),
    );

    _activeTimers[id]?.cancel();
    _activeTimers.remove(id);

    _playTimerNotification(timer);
    setState(() {});
  }

  void _playTimerNotification(timer_model.TimerModel timer) {
    // Notification implementation
  }

  void _deleteTimer(String id) {
    _timers.removeWhere((t) => t.id == id);
    _activeTimers[id]?.cancel();
    _activeTimers.remove(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: Column(
            key: ValueKey<int>(_timers.length),
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              
              Expanded(
                child: _timers.isEmpty
                    ? _buildEmptyState()
                    : _buildTimersList(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildFloatingActionButton() {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(35),
          onTap: _addTimer,
          child: const Center(
            child: Icon(
              Icons.add,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final activeTimers = _timers.where((t) => t.isRunning).length;
    final totalTimers = _timers.length;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cs.primary.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          if (activeTimers > 0)
            BoxShadow(
              color: cs.primary.withOpacity(0.08),
              blurRadius: 24,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SMART TIMERS',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: cs.onSurface,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$activeTimers of $totalTimers active',
                      style: TextStyle(
                        fontSize: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.primary.withOpacity(0.1),
                  border: Border.all(
                    color: cs.primary,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.hourglass_top,
                  color: cs.primary,
                  size: 35,
                ),
              ),
            ],
          ),
          
          if (_timers.isNotEmpty) ...[
            const SizedBox(height: 30),
            _buildQuickActions(),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            icon: Icons.play_arrow,
            label: 'START ALL',
            color: const Color(0xFF10B981),
            onPressed: _startAllTimers,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildActionButton(
            icon: Icons.stop,
            label: 'STOP ALL',
            color: const Color(0xFFEF4444),
            onPressed: _stopAllTimers,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
        color: color.withOpacity(0.1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(25),
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimersList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _timers.length,
      itemBuilder: (context, index) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 200 + (index * 40)),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 12),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _buildTimerTile(_timers[index], index),
          ),
        );
      },
    );
  }

  Widget _buildTimerTile(timer_model.TimerModel timer, int index) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final progress = 1 - (timer.remainingTime.inSeconds / timer.duration.inSeconds);
    final isCompleted = timer.remainingTime.inSeconds == 0;
    final isActive = timer.isRunning && !timer.isPaused;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive 
              ? cs.primary.withOpacity(0.8)
              : theme.dividerColor.withOpacity(0.3),
          width: isActive ? 2 : 1,
        ),
        color: cs.surface,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          if (isActive)
            BoxShadow(
              color: cs.primary.withOpacity(0.2),
              blurRadius: 30,
              spreadRadius: 2,
              offset: const Offset(0, 5),
            ),
        ],
      ),
      child: Column(
        children: [
          _buildTimerHeader(timer, isCompleted, isActive),
          _buildProgressIndicator(timer, progress, isCompleted, isActive),
          _buildTimerControls(timer, isCompleted),
        ],
      ),
    );
  }

  Widget _buildTimerHeader(timer_model.TimerModel timer, bool isCompleted, bool isActive) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(25),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timer.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Duration: ${_formatDuration(timer.duration)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatDuration(timer.remainingTime),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: isCompleted 
                      ? const Color(0xFF10B981)
                      : isActive
                          ? cs.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
              Text(
                isCompleted ? 'COMPLETED' : 'REMAINING',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isCompleted 
                      ? const Color(0xFF10B981)
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(timer_model.TimerModel timer, double progress, bool isCompleted, bool isActive) {
    if (isCompleted) return const SizedBox.shrink();
    
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        color: cs.primary.withOpacity(0.2),
      ),
      child: Stack(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, _) {
              return FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: isActive 
                        ? cs.primary
                        : cs.primary.withOpacity(0.4),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimerControls(timer_model.TimerModel timer, bool isCompleted) {
    return Container(
      padding: const EdgeInsets.all(25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (!isCompleted) ...[
            _buildControlButton(
              icon: _getControlIcon(timer),
              color: _getControlColor(timer),
              onPressed: () => _handleTimerControl(timer),
            ),
          ],
          
          if (timer.isRunning || timer.isPaused)
            _buildControlButton(
              icon: Icons.stop,
              color: const Color(0xFFEF4444),
              onPressed: () => _stopTimer(timer.id),
            ),
          
          if (isCompleted || timer.isPaused)
            _buildControlButton(
              icon: Icons.refresh,
              color: const Color(0xFFF59E0B),
              onPressed: () => _resetTimer(timer.id),
            ),
          
          _buildControlButton(
            icon: Icons.delete_outline,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            onPressed: () => _deleteTimer(timer.id),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.1),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onPressed,
          child: Icon(
            icon,
            color: color,
            size: 26,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cs.primary.withOpacity(0.1),
              border: Border.all(
                color: cs.primary.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.hourglass_empty,
              size: 60,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'NO TIMERS YET',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: cs.onSurface,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tap the + button to create your first timer',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getControlIcon(timer_model.TimerModel timer) {
    if (!timer.isRunning) return Icons.play_arrow;
    if (timer.isPaused) return Icons.play_arrow;
    return Icons.pause;
  }

  Color _getControlColor(timer_model.TimerModel timer) {
    if (!timer.isRunning) return const Color(0xFF10B981);
    if (timer.isPaused) return const Color(0xFFF59E0B);
    return const Color(0xFF3B82F6);
  }

  void _handleTimerControl(timer_model.TimerModel timer) {
    if (!timer.isRunning) {
      _startTimer(timer.id);
    } else if (timer.isPaused) {
      _resumeTimer(timer.id);
    } else {
      _pauseTimer(timer.id);
    }
  }

  void _resetTimer(String id) {
    final timerIndex = _timers.indexWhere((t) => t.id == id);
    if (timerIndex == -1) return;

    final timer = _timers[timerIndex];
    _timers[timerIndex] = timer.copyWith(
      isRunning: false,
      isPaused: false,
      remainingTime: timer.duration,
      startTime: null,
      endTime: null,
    );

    setState(() {});
  }

  void _startAllTimers() {
    for (final timer in _timers) {
      if (!timer.isRunning && !timer.isPaused) {
        _startTimer(timer.id);
      }
    }
  }

  void _stopAllTimers() {
    for (final timer in _timers) {
      if (timer.isRunning || timer.isPaused) {
        _stopTimer(timer.id);
      }
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showAddTimerDialog() {
    final newTimer = timer_model.TimerModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      duration: const Duration(minutes: 10),
      remainingTime: const Duration(minutes: 10),
      isRunning: false,
      isPaused: false,
      label: 'New Timer',
      sound: 'default',
      vibration: true,
    );
    
    setState(() {
      _timers.add(newTimer);
    });
  }
}