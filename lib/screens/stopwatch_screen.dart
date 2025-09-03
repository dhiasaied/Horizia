import 'package:flutter/material.dart';
import 'dart:async';
import '../models/stopwatch.dart';

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  late Stopwatch _stopwatch;
  late Timer _timer;
  
  Duration _elapsedTime = Duration.zero;
  bool _isRunning = false;
  bool _isPaused = false;
  List<Lap> _laps = [];
  DateTime? _startTime;
  DateTime? _lastLapTime;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_isRunning && !_isPaused) {
        setState(() {
          _elapsedTime = _stopwatch.elapsed;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startStopwatch() {
    if (!_isRunning) {
      _startTime = DateTime.now();
      _stopwatch.start();
      setState(() {
        _isRunning = true;
        _isPaused = false;
      });
    } else if (_isPaused) {
      _stopwatch.start();
      setState(() {
        _isPaused = false;
      });
    }
  }

  void _pauseStopwatch() {
    if (_isRunning && !_isPaused) {
      _stopwatch.stop();
      setState(() {
        _isPaused = true;
      });
    }
  }

  void _resetStopwatch() {
    _stopwatch.reset();
    setState(() {
      _elapsedTime = Duration.zero;
      _isRunning = false;
      _isPaused = false;
      _laps.clear();
      _startTime = null;
      _lastLapTime = null;
    });
  }

  void _addLap() {
    if (_isRunning && !_isPaused) {
      final now = DateTime.now();
      final lapTime = _elapsedTime;
      final splitTime = _lastLapTime != null 
          ? now.difference(_lastLapTime!)
          : now.difference(_startTime!);
      
      final lap = Lap(
        number: _laps.length + 1,
        time: lapTime,
        splitTime: splitTime,
      );
      
      setState(() {
        _laps.add(lap);
        _lastLapTime = now;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Main time display
              _buildMainDisplay(),
              const SizedBox(height: 40),
              
              // Contrôles
              _buildControls(),
              const SizedBox(height: 40),
              
              // Liste des tours
              if (_laps.isNotEmpty) ...[
                _buildLapsHeader(),
                const SizedBox(height: 20),
                _buildLapsList(),
              ],
              
              // État vide
              if (_laps.isEmpty && _isRunning) ...[
                _buildEmptyState(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainDisplay() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hours = _elapsedTime.inHours;
    final minutes = _elapsedTime.inMinutes % 60;
    final seconds = _elapsedTime.inSeconds % 60;
    final milliseconds = (_elapsedTime.inMilliseconds % 1000) ~/ 10;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          if (_isRunning && !_isPaused)
            BoxShadow(
              color: const Color(0xFF10B981).withOpacity(0.12),
              blurRadius: 24,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Column(
        children: [
          // Header avec icône
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.primary.withOpacity(0.1),
                ),
                child: Icon(
                  Icons.timer,
                  color: cs.primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Text(
                  'Stopwatch',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: cs.onSurface,
                    letterSpacing: 1.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 35),
          
          // Time display
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.98, end: _isRunning && !_isPaused ? 1.0 : 0.98),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: child,
              );
            },
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hours > 0) ...[
                    _buildAnimatedTimeUnit(hours.toString().padLeft(2, '0'), 'H'),
                    _buildTimeSeparator(),
                  ],
                  _buildAnimatedTimeUnit(minutes.toString().padLeft(2, '0'), 'M'),
                  _buildTimeSeparator(),
                  _buildAnimatedTimeUnit(seconds.toString().padLeft(2, '0'), 'S'),
                  _buildTimeSeparator(),
                  _buildAnimatedTimeUnit(milliseconds.toString().padLeft(2, '0'), 'MS'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          
          // Statut
          _buildStatus(),
        ],
      ),
    );
  }

  Widget _buildTimeUnit(String value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: null,
              fontFamily: 'monospace',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: null,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedTimeUnit(String value, String label) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>('${label}_$value'),
        child: _buildTimeUnit(value, label),
      ),
    );
  }

  Widget _buildTimeSeparator() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        ':',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: Theme.of(context).colorScheme.primary,
          fontSize: 36,
        ),
      ),
    );
  }

  Widget _buildStatus() {
    // Use theme-aware colors inline below
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: _getStatusColor().withOpacity(0.1),
        border: Border.all(
          color: _getStatusColor().withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _getStatusColor(),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _getStatusText(),
            style: TextStyle(
              color: _getStatusColor(),
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (_isRunning || _laps.isNotEmpty)
          _buildControlButton(
            icon: Icons.refresh,
            label: 'Reset',
            color: const Color(0xFFEF4444),
            onPressed: _resetStopwatch,
          ),
        
        if (_isRunning && !_isPaused)
          _buildControlButton(
            icon: Icons.flag,
                                    label: 'Lap',
            color: const Color(0xFF3B82F6),
            onPressed: _addLap,
          ),
        
        _buildControlButton(
          icon: _isRunning && !_isPaused ? Icons.pause : Icons.play_arrow,
          label: _isRunning && !_isPaused ? 'Pause' : 'Start',
          color: _isRunning && !_isPaused 
              ? const Color(0xFFF59E0B) 
              : const Color(0xFF10B981),
          onPressed: _isRunning && !_isPaused ? _pauseStopwatch : _startStopwatch,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 85,
            height: 85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLapsHeader() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.flag,
                  color: cs.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Laps (${_laps.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: null,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: cs.primary.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              'Meilleur: ${_getBestLap()}',
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLapsList() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(8),
        itemCount: _laps.length,
        itemBuilder: (context, index) {
          final lap = _laps[index];
          final isBestLap = _isBestLap(lap);
          
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isBestLap 
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isBestLap 
                    ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                    : Theme.of(context).dividerColor.withOpacity(0.3),
                width: isBestLap ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Numéro du tour
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isBestLap 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline.withOpacity(0.1),
                  ),
                  child: Center(
                    child: Text(
                      '${lap.number}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: isBestLap 
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 20),
                
                // Informations du tour
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lap ${lap.number}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: null,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Total: ${_formatDuration(lap.time)}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Lap time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _formatDuration(lap.splitTime),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: null,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    if (isBestLap) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.white,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'BEST',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cs.primary.withOpacity(0.1),
            ),
            child: Icon(
              Icons.flag_outlined,
              size: 40,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No laps recorded',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: null,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: cs.primary.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: const Text(
              'Press "Lap" to start',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: null,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    if (!_isRunning) return const Color(0xFF64748B);
    if (_isPaused) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  String _getStatusText() {
    if (!_isRunning) return 'STOPPED';
    if (_isPaused) return 'PAUSED';
    return 'RUNNING';
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    final milliseconds = (duration.inMilliseconds % 1000) ~/ 10;
    
    if (minutes > 0) {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(2, '0')}';
    }
    return '${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(2, '0')}';
  }

  String _getBestLap() {
    if (_laps.isEmpty) return '--:--';
    
    final bestLap = _laps.reduce((a, b) => a.splitTime < b.splitTime ? a : b);
    return _formatDuration(bestLap.splitTime);
  }

  bool _isBestLap(Lap lap) {
    if (_laps.isEmpty) return false;
    
    final bestLap = _laps.reduce((a, b) => a.splitTime < b.splitTime ? a : b);
    return lap.splitTime == bestLap.splitTime;
  }
}

