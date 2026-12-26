import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/safora_logo.dart';

/// Professional animated splash screen for Safora using a clean dark navy blue
/// and teal palette, custom safety shield logo, and subtle radar halo motion.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2600),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Color _navyDeep = Color(0xFF061325);
  static const Color _navyMid = Color(0xFF0A1E38);
  static const Color _navyTeal = Color(0xFF0B2F3C);
  static const Color _teal = Color(0xFF14B8A6);
  static const Color _tealBright = Color(0xFF5EEAD4);

  late final AnimationController _introController;
  late final AnimationController _pulseController;

  late final Animation<double> _glowFade;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _dividerScale;
  late final Animation<double> _taglineFade;
  late final Animation<double> _footerFade;

  Timer? _navigationTimer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _glowFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.50, curve: Curves.easeOut),
    );

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.06, 0.45, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.06, 0.58, curve: Curves.easeOutBack),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.36, 0.72, curve: Curves.easeOut),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.30),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.36, 0.76, curve: Curves.easeOutCubic),
      ),
    );

    _dividerScale = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.50, 0.80, curve: Curves.easeOutCubic),
    );

    _taglineFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.56, 0.88, curve: Curves.easeOut),
    );

    _footerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.66, 1.0, curve: Curves.easeOut),
    );

    _introController.forward();
    _pulseController.repeat(reverse: true);
    _navigationTimer = Timer(widget.duration, _finish);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    _navigationTimer?.cancel();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations && _introController.value < 1.0) {
      _introController.value = 1.0;
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _navyDeep,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _finish,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  _navyDeep,
                  _navyMid,
                  _navyTeal,
                ],
                stops: <double>[0.0, 0.58, 1.0],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // Subtle ambient radial teal glow behind logo
                FadeTransition(
                  opacity: _glowFade,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      final pulse = disableAnimations
                          ? 0.5
                          : _pulseController.value;
                      return CustomPaint(
                        painter: _AmbientRadarPainter(
                          pulse: pulse,
                          accentColor: _tealBright,
                          glowColor: _teal,
                        ),
                      );
                    },
                  ),
                ),

                // Main centered logo, brand name, and tagline
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: <Widget>[
                        const Spacer(flex: 3),

                        // Animated Logo
                        FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: const SaforaLogo(size: 122),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Brand Wordmark
                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: const Text(
                              'SAFORA',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 7.5,
                                color: Color(0xFFF8FAFC),
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Crisp expanding teal divider
                        SizeTransition(
                          sizeFactor: _dividerScale,
                          axis: Axis.horizontal,
                          child: Center(
                            child: Container(
                              width: 68,
                              height: 2.5,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    Color(0x0014B8A6),
                                    _tealBright,
                                    Color(0x0014B8A6),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Tagline
                        FadeTransition(
                          opacity: _taglineFade,
                          child: Text(
                            'Stay prepared, stay safe',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.8,
                              color: _tealBright.withValues(alpha: 0.88),
                            ),
                          ),
                        ),

                        const Spacer(flex: 3),

                        // Clean bottom loading bar & subtle descriptor
                        FadeTransition(
                          opacity: _footerFade,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SizedBox(
                                width: 136,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: const LinearProgressIndicator(
                                    minHeight: 3,
                                    backgroundColor: Color(0x265EEAD4),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      _tealBright,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'SAFETY PROGRESS & DISASTER MANAGEMENT',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.8,
                                  color: Colors.white.withValues(alpha: 0.50),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ],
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
}

class _AmbientRadarPainter extends CustomPainter {
  const _AmbientRadarPainter({
    required this.pulse,
    required this.accentColor,
    required this.glowColor,
  });

  final double pulse;
  final Color accentColor;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.41);
    final shortest = size.shortestSide;

    // Soft central ambient glow
    final glowRadius = shortest * (0.48 + (pulse * 0.06));
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          glowColor.withValues(alpha: 0.16 + (pulse * 0.06)),
          glowColor.withValues(alpha: 0.04),
          Colors.transparent,
        ],
        stops: const <double>[0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));

    canvas.drawCircle(center, glowRadius, glowPaint);

    // Subtle concentric safety/radar rings
    final radii = <double>[
      shortest * 0.25,
      shortest * (0.36 + (pulse * 0.025)),
      shortest * (0.49 + (pulse * 0.04)),
    ];

    for (var i = 0; i < radii.length; i++) {
      final ringPaint = Paint()
        ..color = accentColor.withValues(alpha: (0.14 - (i * 0.035)).clamp(0.02, 0.2))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, radii[i], ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientRadarPainter oldDelegate) {
    return oldDelegate.pulse != pulse;
  }
}
