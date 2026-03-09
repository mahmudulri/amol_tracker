import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'homepage.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  SPLASH SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Animation controllers ──────────────────────────────────────────────
  late AnimationController _logoCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _exitCtrl;

  // ── Logo animations ────────────────────────────────────────────────────
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<Offset> _logoSlide;
  late Animation<double> _subtitleOpacity;
  late Animation<Offset> _subtitleSlide;
  late Animation<double> _dotOpacity;

  // ── Pulse (glow orb) animation ─────────────────────────────────────────
  late Animation<double> _pulseAnim;

  // ── Exit animation ─────────────────────────────────────────────────────
  late Animation<double> _exitOpacity;
  late Animation<double> _exitScale;

  @override
  void initState() {
    super.initState();

    // Logo entrance — 900 ms
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _logoScale = Tween(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    _logoSlide = Tween(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOutCubic));

    _subtitleOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );
    _subtitleSlide = Tween(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _logoCtrl,
            curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _dotOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0.75, 1.0, curve: Curves.easeOut),
      ),
    );

    // Infinite pulse
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween(
      begin: 0.80,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Exit — 500 ms
    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _exitOpacity = Tween(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn));
    _exitScale = Tween(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn));

    // Sequence: entrance → wait → exit → navigate
    _logoCtrl.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 1400), () async {
        if (!mounted) return;
        await _exitCtrl.forward();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          _SmoothPageRoute(builder: (_) => const Homepage()),
        );
      });
    });
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _pulseCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  // ── BUILD ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0A0F) : const Color(0xFFF2F0FF);
    final accent = isDark ? const Color(0xFF7B5CFA) : const Color(0xFF6B46F5);
    final accentLight = isDark
        ? const Color(0xFF9F84FF)
        : const Color(0xFF8B6BFF);
    final teal = isDark ? const Color(0xFF3EFFD8) : const Color(0xFF00B896);
    final textSecondary = isDark
        ? const Color(0xFF8A8AA0)
        : const Color(0xFF6B6688);
    final textMuted = isDark
        ? const Color(0xFF4A4A60)
        : const Color(0xFFB0ABD0);
    final cardBorder = isDark
        ? const Color(0xFF2A2A38)
        : const Color(0xFFE2DEFF);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: bg,
        body: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([_logoCtrl, _pulseCtrl, _exitCtrl]),
            builder: (context, _) {
              return FadeTransition(
                opacity: _exitOpacity,
                child: ScaleTransition(
                  scale: _exitScale,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // ── GLOW ORB BG ────────────────────────────────────
                      Positioned(
                        top: -60,
                        left: -80,
                        child: Transform.scale(
                          scale: _pulseAnim.value,
                          child: Container(
                            width: 420,
                            height: 420,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  accent.withOpacity(isDark ? 0.22 : 0.13),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 100,
                        right: -60,
                        child: Transform.scale(
                          scale: 1.1 - (_pulseAnim.value - 0.80),
                          child: Container(
                            width: 300,
                            height: 300,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  teal.withOpacity(isDark ? 0.16 : 0.10),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // ── GRID LINES (decorative) ────────────────────────
                      Positioned.fill(
                        child: Opacity(
                          opacity: isDark ? 0.03 : 0.05,
                          child: CustomPaint(
                            painter: _GridPainter(color: accent),
                          ),
                        ),
                      ),

                      // ── CENTER CONTENT ─────────────────────────────────
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Glowing icon badge
                          SlideTransition(
                            position: _logoSlide,
                            child: FadeTransition(
                              opacity: _logoOpacity,
                              child: ScaleTransition(
                                scale: _logoScale,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Outer glow ring
                                    Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            accent.withOpacity(0.25),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Icon container
                                    Container(
                                      width: 86,
                                      height: 86,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [accentLight, accent],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: accent.withOpacity(
                                              isDark ? 0.55 : 0.35,
                                            ),
                                            blurRadius: 32,
                                            spreadRadius: 0,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.track_changes_rounded,
                                        color: Colors.white,
                                        size: 38,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // "AMOL" wordmark
                          SlideTransition(
                            position: _logoSlide,
                            child: FadeTransition(
                              opacity: _logoOpacity,
                              child: ShaderMask(
                                shaderCallback: (r) => LinearGradient(
                                  colors: [accentLight, teal],
                                ).createShader(r),
                                child: const Text(
                                  'AMOL',
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 10,
                                    color: Colors.white,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          // Subtitle
                          SlideTransition(
                            position: _subtitleSlide,
                            child: FadeTransition(
                              opacity: _subtitleOpacity,
                              child: Text(
                                'T R A C K E R',
                                style: TextStyle(
                                  fontSize: 13,
                                  letterSpacing: 6,
                                  color: textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Tagline pill
                          FadeTransition(
                            opacity: _subtitleOpacity,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: accent.withOpacity(0.22),
                                ),
                              ),
                              child: Text(
                                'Track anything. Anytime.',
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // ── LOADING DOTS at bottom ─────────────────────────
                      Positioned(
                        bottom: 60,
                        child: FadeTransition(
                          opacity: _dotOpacity,
                          child: _LoadingDots(
                            color: accent,
                            mutedColor: textMuted,
                          ),
                        ),
                      ),

                      // ── VERSION LABEL ──────────────────────────────────
                      Positioned(
                        bottom: 28,
                        child: FadeTransition(
                          opacity: _dotOpacity,
                          child: Text(
                            'v1.0.0',
                            style: TextStyle(
                              color: textMuted,
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  LOADING DOTS
// ═══════════════════════════════════════════════════════════════════════════

class _LoadingDots extends StatefulWidget {
  final Color color, mutedColor;
  const _LoadingDots({required this.color, required this.mutedColor});

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            // Each dot is offset in phase
            final phase = ((_ctrl.value * 3) - i).clamp(0.0, 1.0);
            final bounce = (phase < 0.5 ? phase : 1.0 - phase) * 2.0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.translate(
                offset: Offset(0, -6 * bounce),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bounce > 0.3 ? widget.color : widget.mutedColor,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  GRID PAINTER (decorative background lines)
// ═══════════════════════════════════════════════════════════════════════════

class _GridPainter extends CustomPainter {
  final Color color;
  const _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

// ═══════════════════════════════════════════════════════════════════════════
//  SMOOTH PAGE ROUTE  (fade + scale transition)
// ═══════════════════════════════════════════════════════════════════════════

class _SmoothPageRoute extends PageRouteBuilder {
  final WidgetBuilder builder;

  _SmoothPageRoute({required this.builder})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondary, child) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );
          final scale = Tween(begin: 0.94, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
      );
}
