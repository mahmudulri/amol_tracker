// ═══════════════════════════════════════════════════════════════════════════
//  FILE: widgets.dart
//  Contains: _GlowOrb, StatChip, AnimatedFab
// ═══════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../homepage.dart';

// ── Glow Orb ───────────────────────────────────────────────────────────────
class GlowOrb extends StatelessWidget {
  final Animation<double> anim;
  final double size;
  final Color color;
  final double? top, left, bottom, right;
  final bool invertScale;

  const GlowOrb({
    super.key,
    required this.anim,
    required this.size,
    required this.color,
    this.top,
    this.left,
    this.bottom,
    this.right,
    this.invertScale = false,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      bottom: bottom,
      right: right,
      child: AnimatedBuilder(
        animation: anim,
        builder: (_, __) => Transform.scale(
          scale: invertScale ? (1.1 - (anim.value - 0.82)) : anim.value,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [color, Colors.transparent]),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Stat Chip ──────────────────────────────────────────────────────────────
class StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final AppTheme t;

  const StatChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.t,
  });

  /// Compact the number: 100000 → "100K", 1200000 → "1.2M"
  String _compact(String raw) {
    final n = int.tryParse(raw);
    if (n == null) return raw;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000)
      return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}K';
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final displayValue = _compact(value);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      constraints: const BoxConstraints(minWidth: 48, maxWidth: 72),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              displayValue,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Animated FAB ───────────────────────────────────────────────────────────
class AnimatedFab extends StatefulWidget {
  final AppTheme t;
  final VoidCallback onPressed;

  const AnimatedFab({super.key, required this.t, required this.onPressed});

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _scaleAnim = Tween(
      begin: 1.0,
      end: 0.88,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [t.accentLight, t.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: t.fabShadow,
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
