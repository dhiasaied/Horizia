import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  late Timer _timer;
  late DateTime _currentTime;
  bool _isFullScreen = false;
  int _selectedTheme = 0;
  int _selectedHandStyle = 0;
  int _selectedFont = 0;

  final List<ModernClockTheme> _themes = [
    ModernClockTheme(
      name: 'Classic',
      backgroundColor: const Color(0xFFF8FAFC),
      dialColor: Colors.white,
      handColor: const Color(0xFF1E293B),
      numberColor: const Color(0xFF1E293B),
      accentColor: const Color(0xFF3B82F6),
      glowColor: const Color(0xFF3B82F6),
    ),
    ModernClockTheme(
      name: 'Warm',
      backgroundColor: const Color(0xFFFFF7ED),
      dialColor: Colors.white,
      handColor: const Color(0xFF9A3412),
      numberColor: const Color(0xFF9A3412),
      accentColor: const Color(0xFFF59E0B),
      glowColor: const Color(0xFFF59E0B),
    ),
    ModernClockTheme(
      name: 'Nature',
      backgroundColor: const Color(0xFFF0FDF4),
      dialColor: Colors.white,
      handColor: const Color(0xFF166534),
      numberColor: const Color(0xFF166534),
      accentColor: const Color(0xFF10B981),
      glowColor: const Color(0xFF10B981),
    ),
  ];

  final List<HandStyle> _handStyles = [
    HandStyle(name: 'Classic', type: HandStyleType.classic),
    HandStyle(name: 'Modern', type: HandStyleType.modern),
    HandStyle(name: 'Minimal', type: HandStyleType.minimal),
  ];
  
  final List<String> _fonts = ['Inter', 'Roboto', 'Montserrat', 'Poppins'];

  String _fontFamily() {
    switch (_selectedFont) {
      case 0:
        return GoogleFonts.inter().fontFamily!;
      case 1:
        return GoogleFonts.roboto().fontFamily!;
      case 2:
        return GoogleFonts.montserrat().fontFamily!;
      case 3:
      default:
        return GoogleFonts.poppins().fontFamily!;
    }
  }

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  // Helper: wrap child with a hover glow using a simple AnimatedContainer
  Widget _hoverGlow(Widget child) {
    return StatefulBuilder(
      builder: (context, setLocalState) {
        bool isHover = false;
        return MouseRegion(
          onEnter: (_) => setLocalState(() => isHover = true),
          onExit: (_) => setLocalState(() => isHover = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              boxShadow: isHover
                  ? [
                      BoxShadow(
                        color: const Color(0xFF78FF4D).withOpacity(0.35),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: child,
          ),
        );
      },
    );
  }

  // Helper: card with hover scale + soft shadow. Perfect for pills/cards.
  Widget _hoverCard({
    required Widget child,
    required BorderRadius borderRadius,
    required Color glowColor,
    EdgeInsets? padding,
    Color? color,
    BoxBorder? border,
  }) {
    return StatefulBuilder(
      builder: (context, setLocalState) {
        bool isHover = false;
        return MouseRegion(
          onEnter: (_) => setLocalState(() => isHover = true),
          onExit: (_) => setLocalState(() => isHover = false),
          cursor: SystemMouseCursors.click,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            scale: isHover ? 1.02 : 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: padding,
              decoration: BoxDecoration(
                color: color,
                borderRadius: borderRadius,
                border: border,
                boxShadow: isHover
                    ? [
                        BoxShadow(
                          color: glowColor.withOpacity(0.22),
                          blurRadius: 24,
                          spreadRadius: 1,
                          offset: const Offset(0, 10),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 18,
                          spreadRadius: 0,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isFullScreen) {
      return _buildFullScreenClock();
    }

    final isMinimalStyle = _selectedHandStyle == 2;
    final isClassicStyle = _selectedHandStyle == 0;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [
                        Color(0xFF0B0F1A),
                        Color(0xFF111827),
                      ]
                    : const [
                        Color(0xFFF7F9FF),
                        Color(0xFFF9F6FF),
                      ],
              ),
            ),
            child: SingleChildScrollView(
            key: ValueKey<int>(_selectedHandStyle * 10 + _selectedTheme),
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Classic analog clock or retro digital
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final widget = isMinimalStyle
                          ? _buildRetroDigitalClock()
                          : isClassicStyle
                              ? _buildSevenSegmentClock()
                              : _buildModernDotClock();
                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth,
                          ),
                          child: widget,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                
                // Digital clock removed
                
                // Additional information (only for classic and modern)
                if (!isMinimalStyle)
                  _buildTimeInfo(),
                if (!isMinimalStyle)
                  const SizedBox(height: 20),
                
                // Customization options (only for classic and modern)
                if (!isMinimalStyle)
                  _buildCustomizationOptions(),
                
                // Espace supplémentaire en bas pour éviter le débordement
                const SizedBox(height: 24),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClassicAnalogClock() {
    final theme = _themes[_selectedTheme];
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isModernStyle = _selectedHandStyle == 1;
    
    // Calculate optimal clock size
    final maxSize = screenHeight * 0.35;
    final size = screenWidth > screenHeight 
        ? (screenHeight * 0.35).clamp(160.0, maxSize)
        : (screenWidth * 0.55).clamp(160.0, maxSize);
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: size + 12,
      height: size + 12,
      child: Stack(
        children: [
          // Ombre externe
          Container(
            width: size + 8,
            height: size + 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          ),
          
          // Main clock container
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.dialColor,
              border: isModernStyle ? null : Border.all(
                color: theme.handColor.withOpacity(0.2),
                width: size * 0.02,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: theme.accentColor.withOpacity(0.06),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Stack(
              children: [
                // Hour markers (numbers 1-12)
                ...List.generate(12, (index) {
                  final angle = (index * 30 - 90) * (pi / 180);
                  final radius = size * 0.42;
                  final x = size / 2 + radius * cos(angle);
                  final y = size / 2 + radius * sin(angle);
                  
                  return Positioned(
                    left: x - 20,
                    top: y - 20,
                    child: Container(
                      width: 40,
                      height: 40,
                      child: Center(
                        child: Text(
                          '${index == 0 ? 12 : index}',
                          style: TextStyle(
                            fontSize: size * 0.12,
                            fontWeight: FontWeight.w900,
                            color: theme.numberColor,
                            fontFamily: _fontFamily(),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                
                // Hour markers (short lines)
                ...List.generate(12, (index) {
                  final angle = (index * 30 - 90) * (pi / 180);
                  final radius = size * 0.38;
                  final x = size / 2 + radius * cos(angle);
                  final y = size / 2 + radius * sin(angle);
                  
                  return Positioned(
                    left: x - 2,
                    top: y - 8,
                    child: Transform.rotate(
                      angle: angle + pi/2,
                      child: Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: theme.numberColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  );
                }),
                
                // Minute markers (small dots between hours)
                if (!isModernStyle)
                  ...List.generate(60, (index) {
                    if (index % 5 == 0) return const SizedBox.shrink();
                    
                    final angle = (index * 6 - 90) * (pi / 180);
                    final radius = size * 0.45;
                    final x = size / 2 + radius * cos(angle);
                    final y = size / 2 + radius * sin(angle);
                    
                    return Positioned(
                      left: x - 2,
                      top: y - 2,
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.accentColor.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  }),
                
                // Hands
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: _buildClassicClockHands(size, theme),
                ),
                
                // Clock center (hand pivot)
                Positioned(
                  left: size / 2 - 10,
                  top: size / 2 - 10,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.handColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassicClockHands(double size, ModernClockTheme theme) {
    final hour = _currentTime.hour % 12;
    final minute = _currentTime.minute;
    final second = _currentTime.second;
    final isModernStyle = _selectedHandStyle == 1;
    
    final hourAngle = (hour * 30 + minute * 0.5 - 90) * (pi / 180);
    final minuteAngle = (minute * 6 - 90) * (pi / 180);
    final secondAngle = (second * 6 - 90) * (pi / 180);
    
    return Stack(
      children: [
        // Hour hand (shortest and thickest)
        _buildClassicHand(
          angle: hourAngle,
          length: size * 0.25,
          width: size * 0.03,
          color: theme.handColor,
          size: size,
        ),
        
        // Minute hand (medium length and thickness)
        _buildClassicHand(
          angle: minuteAngle,
          length: size * 0.35,
          width: size * 0.02,
          color: theme.handColor,
          size: size,
        ),
        
        // Second hand (longest and thinnest, only for classic and minimal)
        if (!isModernStyle)
          _buildClassicHand(
            angle: secondAngle,
            length: size * 0.4,
            width: size * 0.015,
            color: theme.accentColor,
            size: size,
          ),
      ],
    );
  }

  Widget _buildClassicHand({
    required double angle,
    required double length,
    required double width,
    required Color color,
    required double size,
  }) {
    return Positioned(
      left: size / 2,
      top: size / 2,
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.bottomCenter,
        child: Container(
          width: width,
          height: length,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(width / 2),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDigitalClock() {
    final theme = _themes[_selectedTheme];
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.dialColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.accentColor.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              color: theme.handColor,
              fontFamily: _fontFamily(),
              letterSpacing: -2,
            ),
          ),
          
          Text(
            '${_currentTime.second.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: theme.accentColor,
              fontFamily: _fontFamily(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeInfo() {
    final theme = _themes[_selectedTheme];
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const double cardHeight = 140;
    
    return Row(
      children: [
        // Date
        Expanded(
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.9, end: 1.0),
            builder: (context, t, child) => Opacity(
              opacity: (t - 0.85) / (1 - 0.85),
              child: Transform.scale(scale: t, child: child),
            ),
            child: _hoverCard(
              glowColor: theme.accentColor,
              borderRadius: BorderRadius.circular(24),
              color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.6),
              border: Border.all(
                color: theme.accentColor.withOpacity(0.12),
                width: 1,
              ),
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: cardHeight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      weekdays[_currentTime.weekday - 1],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: theme.accentColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_currentTime.day}',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      months[_currentTime.month - 1],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white70 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        const SizedBox(width: 16),
        
        // Additional information
        Expanded(
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.9, end: 1.0),
            builder: (context, t, child) => Opacity(
              opacity: (t - 0.85) / (1 - 0.85),
              child: Transform.scale(scale: t, child: child),
            ),
            child: _hoverCard(
              glowColor: theme.accentColor,
              borderRadius: BorderRadius.circular(24),
              color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.6),
              border: Border.all(
                color: theme.accentColor.withOpacity(0.12),
                width: 1,
              ),
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: cardHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Years',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: theme.accentColor,
                      ),
                    ),
                    Text(
                      '${_currentTime.year}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Week ${(((_currentTime.dayOfYear - 1) / 7) + 1).floor()}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white70 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomizationOptions() {
    final theme = _themes[_selectedTheme];
    final cs = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.accentColor.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.palette,
                  color: theme.accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Customization',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Theme selection with preview
          _buildThemeSelector(),
          
          const SizedBox(height: 20),
          
          // Other options
          _buildOptionGrid(),
          
          const SizedBox(height: 20),
          
          // Action buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildThemeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Themes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 65,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _themes.length,
            itemBuilder: (context, index) {
              final theme = _themes[index];
              final isSelected = index == _selectedTheme;
              
              return GestureDetector(
                onTap: () => setState(() => _selectedTheme = index),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 60,
                  decoration: BoxDecoration(
                    color: theme.dialColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected 
                          ? theme.accentColor 
                          : theme.accentColor.withOpacity(0.2),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected ? [
                      BoxShadow(
                        color: theme.glowColor.withOpacity(0.3),
                        blurRadius: 15,
                        spreadRadius: 0,
                      ),
                    ] : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: theme.accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        theme.name,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: theme.handColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOptionGrid() {
    return Column(
      children: [
        _buildOptionRow('Style', _handStyles[_selectedHandStyle].name, () {
          _showHandStyleSelector();
        }),
        const SizedBox(height: 12),
        _buildOptionRow('Police', _fonts[_selectedFont], () {
          _showFontSelector();
        }),
      ],
    );
  }

  Widget _buildOptionRow(String label, String value, VoidCallback onTap) {
    final theme = _themes[_selectedTheme];
    final cs = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.accentColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.accentColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: theme.accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  color: theme.accentColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final theme = _themes[_selectedTheme];
    
    return Container(
      height: 48,
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.accentColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: theme.glowColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => setState(() => _isFullScreen = true),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.fullscreen, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Plein écran',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHandStyleSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSelector(
        'Hand style',
        _handStyles.map((style) => style.name).toList(),
        _selectedHandStyle,
        (index) => setState(() => _selectedHandStyle = index),
      ),
    );
  }

  void _showFontSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSelector(
        'Police de caractères',
        _fonts,
        _selectedFont,
        (index) => setState(() => _selectedFont = index),
      ),
    );
  }

  Widget _buildSelector(String title, List<String> options, int selectedIndex, Function(int) onSelect) {
    final theme = _themes[_selectedTheme];
    
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.accentColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.accentColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.tune,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          
          // Options
          Container(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selectedIndex == index;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? theme.accentColor.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(
                      option,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected 
                            ? theme.accentColor 
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    trailing: isSelected 
                        ? Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: theme.accentColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            ),
                          )
                        : null,
                    onTap: () {
                      onSelect(index);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildFullScreenClock() {
    final theme = _themes[_selectedTheme];
    final isMinimalStyle = _selectedHandStyle == 2;
    final isClassicStyle = _selectedHandStyle == 0;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: GestureDetector(
        onTap: () => setState(() => _isFullScreen = false),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              Builder(
                builder: (_) {
                  final Size screen = MediaQuery.of(context).size;
                  final clock = isMinimalStyle
                      ? _buildRetroDigitalClock()
                      : isClassicStyle
                          ? _buildSevenSegmentClock()
                          : _buildModernDotClock();
                  return Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: screen.width - 32,
                        ),
                        child: clock,
                      ),
                    ),
                  );
                },
              ),
              
              if (!isMinimalStyle) ...[
                const SizedBox(height: 16),
                
                // Large digital time
                Text(
                  '${_currentTime.hour.toString().padLeft(2, '0')}:${_currentTime.minute.toString().padLeft(2, '0')}:${_currentTime.second.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: theme.handColor,
                    fontFamily: _fontFamily(),
                    letterSpacing: -2,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Date en plein écran
                Text(
                  '${_getDayName(_currentTime.weekday)} ${_currentTime.day} ${_getMonthName(_currentTime.month)} ${_currentTime.year}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: theme.numberColor,
                    fontFamily: _fontFamily(),
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Indicateur de tap pour sortir
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.accentColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Toucher pour quitter le plein écran',
                  style: TextStyle(
                    color: theme.accentColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Clock style "classic" like 7-segment display
  Widget _buildSevenSegmentClock() {
    final theme = _themes[_selectedTheme];
    final segment = theme.accentColor; // couleur selon le thème
    final dayNames = const ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    final dayLabel = dayNames[(_currentTime.weekday % 7)];

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.95, end: 1.0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, scale, child) => AnimatedScale(
          duration: const Duration(milliseconds: 200),
          scale: scale,
          child: child,
        ),
        child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: segment.withOpacity(0.35), width: 2),
        boxShadow: [
          BoxShadow(
            color: segment.withOpacity(0.12),
            blurRadius: 24,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Abbreviated days
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOut,
            tween: Tween(begin: 0, end: 1),
            builder: (context, t, _) => Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * -8),
                child: const Text(
                  '',
                  // Keeping layout space minimal; day shown below with slight delay
                  style: TextStyle(height: 0),
                ),
              ),
            ),
            onEnd: () {},
          ),
          Text(
            dayLabel,
            style: TextStyle(
              fontFamily: 'Digital',
              fontSize: 18,
              height: 1.0,
              color: segment,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          // Main time
          // Use MediaQuery to detect screen width
          Builder(
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isSmallScreen = screenWidth < 380;
              
              final timeText = AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  fontFamily: 'Digital',
                  fontSize: isSmallScreen ? 50 : 70,
                  color: segment,
                  letterSpacing: isSmallScreen ? 1 : 2,
                ),
                child: _BlinkingColonTime(
                  hour: _two(_currentTime.hour),
                  minute: _two(_currentTime.minute),
                  color: segment,
                ),
              );



              // Horizontal mode for all screens
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: timeText,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _hoverGlow(
                          Text(
                            _currentTime.hour < 12 ? 'AM' : 'PM',
                            style: TextStyle(
                              fontFamily: 'Digital',
                              fontSize: isSmallScreen ? 16 : 18,
                              color: segment,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 4 : 6),
                        _hoverGlow(
                          Text(
                            _two(_currentTime.second),
                            style: TextStyle(
                              fontFamily: 'Digital',
                              fontSize: isSmallScreen ? 20 : 24,
                              color: segment,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          
        ],
      ),
    ),
  ),
);
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  // Widget affichant HH:MM avec deux-points clignotants
  // pour un effet digital rétro.
  Widget _BlinkingColonTime({
    required String hour,
    required String minute,
    required Color color,
    double fontSize = 50,
  }) {
    final bool isColonVisible = _currentTime.second % 2 == 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          hour,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 2,
            fontFamily: _fontFamily(),
            shadows: [
              Shadow(
                color: color.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        AnimatedOpacity(
          opacity: isColonVisible ? 1 : 0.25,
          duration: const Duration(milliseconds: 350),
          child: Text(
            ':',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: 2,
              fontFamily: _fontFamily(),
              shadows: [
                Shadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
        Text(
          minute,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 2,
            fontFamily: _fontFamily(),
            shadows: [
              Shadow(
                color: color.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Clock style "modern" with dots and progress ring
  Widget _buildModernDotClock() {
    final theme = _themes[_selectedTheme];
    final dot = theme.accentColor;
    final screen = MediaQuery.of(context).size;
    final size = min(screen.width, screen.height) * 0.8;
    final clamped = size.clamp(200.0, 320.0);
    final seconds = _currentTime.second;

    return Container(
      alignment: Alignment.center,
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: clamped,
              height: clamped,
              child: Stack(
              alignment: Alignment.center,
              children: [
                // Ring of 60 points, past ones are brighter
                ...List.generate(60, (i) {
                  final angle = (i / 60) * 2 * pi - pi / 2;
                  final radius = clamped / 2 - 16;
                  final x = clamped / 2 + radius * cos(angle);
                  final y = clamped / 2 + radius * sin(angle);
                  final active = i <= seconds;
                  return Positioned(
                    left: x - 6,
                    top: y - 6,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: active ? dot : dot.withOpacity(0.25),
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }),
                // Digital time in dots (uses Digital font for close rounded effect)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_two(_currentTime.hour)}:${_two(_currentTime.minute)}',
                      style: TextStyle(
                        fontFamily: 'Digital',
                        fontSize: 72,
                        color: dot,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _two(_currentTime.second),
                      style: TextStyle(
                        fontFamily: 'Digital',
                        fontSize: 28,
                        color: dot,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetroDigitalClock() {
    final weekdays = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];
    final months = ['JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE',
                   'JULY', 'AUGUST', 'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER'];
    final theme = _themes[_selectedTheme];
    final accent = theme.accentColor;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Day of the week with glassmorphism effect
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) => Transform.translate(
              offset: Offset(0, (1 - value) * 20),
              child: Opacity(
                opacity: value,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accent.withOpacity(0.1),
                        accent.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: accent.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Text(
                    weekdays[_currentTime.weekday - 1],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: accent,
                      letterSpacing: 3,
                      fontFamily: _fontFamily(),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Main time display with advanced glassmorphism
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) => Transform.scale(
              scale: 0.8 + (0.2 * value),
              child: Opacity(
                opacity: value,
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark 
                        ? [
                            Colors.white.withOpacity(0.08),
                            Colors.white.withOpacity(0.03),
                          ]
                        : [
                            Colors.white.withOpacity(0.9),
                            Colors.white.withOpacity(0.7),
                          ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(
                      color: accent.withOpacity(0.2),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.15),
                        blurRadius: 30,
                        spreadRadius: 0,
                        offset: const Offset(0, 15),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Time with advanced animations
                        Flexible(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 500),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: anim.drive(Tween(begin: const Offset(0, 0.3), end: Offset.zero)),
                                child: ScaleTransition(
                                  scale: anim.drive(Tween(begin: 0.8, end: 1.0)),
                                  child: child,
                                ),
                              ),
                            ),
                            child: _BlinkingColonTime(
                              hour: _currentTime.hour.toString().padLeft(2, '0'),
                              minute: _currentTime.minute.toString().padLeft(2, '0'),
                              color: accent,
                              fontSize: 64,
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // AM/PM and seconds with floating effect
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                          // AM/PM with glassmorphism
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 600),
                            tween: Tween(begin: 0.0, end: 1.0),
                            builder: (context, value, child) => Transform.translate(
                              offset: Offset(0, (1 - value) * 10),
                              child: Opacity(
                                opacity: value,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        accent.withOpacity(0.15),
                                        accent.withOpacity(0.08),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: accent.withOpacity(0.4),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withOpacity(0.2),
                                        blurRadius: 15,
                                        spreadRadius: 0,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    _currentTime.hour < 12 ? 'AM' : 'PM',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: accent,
                                      letterSpacing: 1,
                                      fontFamily: _fontFamily(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Seconds with pulsing animation
                          TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 300),
                              tween: Tween(begin: 0.9, end: 1.0),
                              builder: (context, value, child) => Transform.scale(
                                scale: value,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        accent.withOpacity(0.15),
                                        accent.withOpacity(0.08),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: accent.withOpacity(0.4),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withOpacity(0.2),
                                        blurRadius: 15,
                                        spreadRadius: 0,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    transitionBuilder: (child, anim) => FadeTransition(
                                      opacity: anim,
                                      child: ScaleTransition(scale: anim, child: child),
                                    ),
                                    child: Text(
                                      '${_currentTime.second.toString().padLeft(2, '0')}',
                                      key: ValueKey<int>(_currentTime.second),
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: accent,
                                        letterSpacing: 1,
                                        fontFamily: _fontFamily(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Date with elegant styling
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) => Transform.translate(
              offset: Offset(0, (1 - value) * 20),
              child: Opacity(
                opacity: value,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accent.withOpacity(0.1),
                        accent.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: accent.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Text(
                    '${_currentTime.day} ${months[_currentTime.month - 1]} ${_currentTime.year}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: accent,
                      letterSpacing: 2,
                      fontFamily: _fontFamily(),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
                   'July', 'August', 'September', 'October', 'November', 'December'];
    return months[month - 1];
  }
}

// Extension to calculate the day of the year
extension DateTimeExtension on DateTime {
  int get dayOfYear {
    final startOfYear = DateTime(year, 1, 1);
    return difference(startOfYear).inDays + 1;
  }
}

class ModernClockTheme {
  final String name;
  final Color backgroundColor;
  final Color dialColor;
  final Color handColor;
  final Color numberColor;
  final Color accentColor;
  final Color glowColor;

  ModernClockTheme({
    required this.name,
    required this.backgroundColor,
    required this.dialColor,
    required this.handColor,
    required this.numberColor,
    required this.accentColor,
    required this.glowColor,
  });
}

class HandStyle {
  final String name;
  final HandStyleType type;

  HandStyle({
    required this.name,
    required this.type,
  });
}

enum HandStyleType {
  classic,
  modern,
  minimal,
}