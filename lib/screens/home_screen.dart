import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/theme_provider.dart';
import 'alarm_screen.dart';
import 'clock_screen.dart';
import 'stopwatch_screen.dart';
import 'timer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _floatingController;
  late AnimationController _pulseController;
  late AnimationController _rotationController;

  final List<Widget> _screens = [
    const ClockScreen(),
    const AlarmScreen(),
    const StopwatchScreen(),
    const TimerScreen(),
  ];

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.schedule,
      activeIcon: Icons.access_time_filled,
      label: 'Clock',
      color: const Color(0xFF6366F1),
      backgroundShape: NavigationShape.circle,
    ),
    NavigationItem(
      icon: Icons.alarm_outlined,
      activeIcon: Icons.alarm,
      label: 'Alarm',
      color: const Color(0xFFEF4444),
      backgroundShape: NavigationShape.hexagon,
    ),
    NavigationItem(
      icon: Icons.timer_outlined,
      activeIcon: Icons.timer,
      label: 'Stopwatch',
      color: const Color(0xFF10B981),
      backgroundShape: NavigationShape.diamond,
    ),
    NavigationItem(
      icon: Icons.hourglass_empty_outlined,
      activeIcon: Icons.hourglass_full,
      label: 'Timer',
      color: const Color(0xFFF59E0B),
      backgroundShape: NavigationShape.triangle,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    
    _rotationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _floatingController.dispose();
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.elasticOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      body: Stack(
        children: [
                     // Background with floating particles
          ...List.generate(6, (index) {
            return AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) {
                return Positioned(
                  left: (index * 60.0 + 20) + 
                         (_floatingController.value * 30 * (index.isEven ? 1 : -1)),
                  top: (index * 120.0 + 100) + 
                       (_floatingController.value * 40 * (index.isOdd ? 1 : -1)),
                  child: Transform.rotate(
                    angle: _rotationController.value * 2 * 3.14159,
                    child: Container(
                      width: 8 + (index * 2),
                      height: 8 + (index * 2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _navigationItems[index % 4].color.withOpacity(0.1),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
          
          Column(
            children: [
                             // AppBar with 3D effect
              Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 24,
                  right: 24,
                  bottom: 30,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withOpacity(0.8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                                         // Logo with animation
                    Row(
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (_pulseController.value * 0.1),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.colorScheme.primary.withOpacity(0.3),
                                      blurRadius: 20,
                                      spreadRadius: 0,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.access_time,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Horizia',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    
                                         // Theme button with morphing effect
                    Consumer<ThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return GestureDetector(
                          onTap: themeProvider.toggleTheme,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: themeProvider.isDarkMode 
                                  ? Colors.amber.withOpacity(0.2)
                                  : Colors.indigo.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: themeProvider.isDarkMode 
                                    ? Colors.amber.withOpacity(0.3)
                                    : Colors.indigo.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Transform.rotate(
                              angle: themeProvider.isDarkMode ? 0 : 3.14159,
                              child: Icon(
                                themeProvider.isDarkMode 
                                    ? Icons.wb_sunny_rounded
                                    : Icons.nights_stay_rounded,
                                color: themeProvider.isDarkMode 
                                    ? Colors.amber
                                    : Colors.indigo,
                                size: 24,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              
                             // Main content with smooth transition
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  children: _screens.map((screen) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: screen,
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
      
             // Bottom navigation with innovative 3D design
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 25),
        height: 75,
        child: Stack(
          children: [
                         // Navigation base with depth effect
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.1),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
                    blurRadius: 30,
                    spreadRadius: 0,
                    offset: const Offset(0, 15),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(isDark ? 0.1 : 0.8),
                    blurRadius: 1,
                    spreadRadius: 0,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _navigationItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final isSelected = _currentIndex == index;
                    
                    return GestureDetector(
                      onTap: () => _onItemTapped(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.elasticOut,
                        width: isSelected ? 65 : 48,
                        height: isSelected ? 65 : 48,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                                                         // Custom background shape
                            if (isSelected) 
                              CustomPaint(
                                size: const Size(65, 65),
                                painter: ShapePainter(
                                  shape: item.backgroundShape,
                                  color: item.color.withOpacity(0.15),
                                  strokeColor: item.color.withOpacity(0.3),
                                ),
                              ),
                            
                                                         // Icon with bounce animation
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
                                return ScaleTransition(
                                  scale: animation,
                                  child: child,
                                );
                              },
                              child: Column(
                                key: ValueKey(isSelected),
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isSelected ? item.activeIcon : item.icon,
                                    color: isSelected 
                                        ? item.color
                                        : theme.colorScheme.onSurface.withOpacity(0.6),
                                    size: isSelected ? 26 : 22,
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(height: 2),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: item.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate(target: isSelected ? 1 : 0)
                        .scaleXY(end: 1.1, duration: 200.ms, curve: Curves.easeOut)
                        .then()
                        .scaleXY(end: 1.0, duration: 100.ms),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NavigationItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color color;
  final NavigationShape backgroundShape;

  NavigationItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.color,
    required this.backgroundShape,
  });
}

enum NavigationShape {
  circle,
  hexagon,
  diamond,
  triangle,
}

class ShapePainter extends CustomPainter {
  final NavigationShape shape;
  final Color color;
  final Color strokeColor;

  ShapePainter({
    required this.shape,
    required this.color,
    required this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    switch (shape) {
      case NavigationShape.circle:
        canvas.drawCircle(center, radius, paint);
        canvas.drawCircle(center, radius, strokePaint);
        break;
        
      case NavigationShape.hexagon:
        final path = Path();
        for (int i = 0; i < 6; i++) {
          final angle = (i * 60) * (3.14159 / 180);
          final x = center.dx + radius * (i == 0 ? 1 : 0.8) * 
                   (i.isEven ? 1.2 : 0.8) * 
                   (angle < 3.14159 ? 1 : 1) * 
                   (angle == 0 ? 1 : (angle < 1.5708 || angle > 4.7124 ? 1 : 0.9)) *
                   0.9;
          final y = center.dy + radius * 0.9 * 
                   (angle < 1.5708 ? -1 : (angle < 4.7124 ? 0 : 1)) *
                   (angle == 1.5708 || angle == 4.7124 ? 1 : 0.8);
          
          final realX = center.dx + radius * 0.9 * (angle == 0 || angle > 5.236 ? 1 : 
                       (angle < 1.047 ? 0.5 : (angle < 2.094 ? -0.5 : 
                       (angle < 4.189 ? -1 : (angle < 5.236 ? -0.5 : 0.5)))));
          final realY = center.dy + radius * 0.9 * (angle < 0.524 || angle > 5.759 ? 0 :
                       (angle < 2.618 ? -0.866 : 0.866));
          
          if (i == 0) path.moveTo(realX, realY);
          else path.lineTo(realX, realY);
        }
        path.close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, strokePaint);
        break;
        
      case NavigationShape.diamond:
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..lineTo(center.dx + radius, center.dy)
          ..lineTo(center.dx, center.dy + radius)
          ..lineTo(center.dx - radius, center.dy)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, strokePaint);
        break;
        
      case NavigationShape.triangle:
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..lineTo(center.dx + radius * 0.866, center.dy + radius * 0.5)
          ..lineTo(center.dx - radius * 0.866, center.dy + radius * 0.5)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, strokePaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}