// ═══════════════════════════════════════════════════════════════════════════
//  FILE: homepage.dart
//  Contains: Homepage (main screen orchestrator)
//
//  Imports from:
//    app_theme.dart    → AppTheme, themeNotifier
//    widgets.dart      → GlowOrb, StatChip, AnimatedFab
//    amol_card.dart    → AmolCard
//    dialogs.dart      → addAmolDialog, enterCountDialog,
//                        editAmolDialog, deleteAmolDialog
//    graph_widget.dart → buildGraph
//    details_page.dart → DetailsPage
// ═══════════════════════════════════════════════════════════════════════════

import 'package:amoltracker/widgets/dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app_theme.dart';

import 'details_page.dart';
import 'widgets/amol_card.dart';
import 'widgets/graph_widget.dart';
import 'widgets/widgets.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> with TickerProviderStateMixin {
  final amolBox = Hive.box("amols");
  final recordsBox = Hive.box("records");

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _pulseAnim = Tween(
      begin: 0.82,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── BUILD ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = AppTheme(isDark);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: SafeArea(
        top: false,
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: t.bg,
          body: Stack(
            children: [
              // ── AMBIENT GLOW ORBS ──────────────────────────────────
              GlowOrb(
                anim: _pulseAnim,
                size: 340,
                color: t.accent.withOpacity(isDark ? 0.18 : 0.10),
                top: -100,
                left: -80,
              ),
              GlowOrb(
                anim: _pulseAnim,
                size: 260,
                color: t.teal.withOpacity(isDark ? 0.12 : 0.08),
                bottom: 160,
                right: -90,
                invertScale: true,
              ),

              // ── MAIN CONTENT ───────────────────────────────────────
              SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context, t, isDark),
                    const SizedBox(height: 12),
                    _buildGraphCard(t, isDark),
                    const SizedBox(height: 12),
                    _buildAnalyticsButton(context, t),
                    const SizedBox(height: 16),
                    _buildSectionLabel(t),
                    Expanded(child: _buildAmolList(context, t)),
                  ],
                ),
              ),

              // ── FAB ────────────────────────────────────────────────
              Positioned(
                bottom: 28,
                right: 24,
                child: AnimatedFab(
                  t: t,
                  onPressed: () => addAmolDialog(context, t),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── HEADER ──────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, AppTheme t, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          // Brand wordmark
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (r) => LinearGradient(
                  colors: [t.accentLight, t.teal],
                ).createShader(r),
                child: const Text(
                  'AMOL',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ),
              Text(
                'T R A C K E R',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 4.5,
                  color: t.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const Spacer(),

          // Live stat chips
          ValueListenableBuilder(
            valueListenable: amolBox.listenable(),
            builder: (_, box, __) => StatChip(
              label: 'ITEMS',
              value: '${box.length}',
              color: t.accent,
              t: t,
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder(
            valueListenable: recordsBox.listenable(),
            builder: (_, box, __) {
              int total = 0;
              for (var item in box.values) total += (item["count"] as int);
              return StatChip(
                label: 'TOTAL',
                value: '$total',
                color: t.teal,
                t: t,
              );
            },
          ),
          const SizedBox(width: 10),

          // Theme toggle button
          GestureDetector(
            onTap: () {
              themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: t.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: t.accent.withOpacity(isDark ? 0.20 : 0.12),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: Tween(begin: 0.75, end: 1.0).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                  key: ValueKey(isDark),
                  color: isDark ? const Color(0xFFFFD60A) : t.accent,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── GRAPH CARD ───────────────────────────────────────────────────────────
  Widget _buildGraphCard(AppTheme t, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        height: 210,
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.cardBorder),
          boxShadow: [
            BoxShadow(
              color: t.accentGlow,
              blurRadius: isDark ? 28 : 16,
              spreadRadius: -4,
            ),
            if (!isDark)
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: ValueListenableBuilder(
              valueListenable: recordsBox.listenable(),
              builder: (_, box, __) => buildGraph(box, t),
            ),
          ),
        ),
      ),
    );
  }

  // ── ANALYTICS BUTTON ─────────────────────────────────────────────────────
  Widget _buildAnalyticsButton(BuildContext context, AppTheme t) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DetailsPage()),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [t.accent.withOpacity(0.88), t.accent],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: t.accentGlow,
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.bar_chart_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'View Full Analytics',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  letterSpacing: 0.4,
                ),
              ),
              SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── SECTION LABEL ────────────────────────────────────────────────────────
  Widget _buildSectionLabel(AppTheme t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [t.accent, t.teal],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'TRACKED ITEMS',
            style: TextStyle(
              color: t.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }

  // ── AMOL LIST ────────────────────────────────────────────────────────────
  Widget _buildAmolList(BuildContext context, AppTheme t) {
    return ValueListenableBuilder(
      valueListenable: amolBox.listenable(),
      builder: (context, box, _) {
        if (box.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: t.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.cardBorder),
                  ),
                  child: Icon(
                    Icons.add_circle_outline_rounded,
                    color: t.textMuted,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nothing here yet',
                  style: TextStyle(
                    color: t.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap + to add your first item',
                  style: TextStyle(color: t.textMuted, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          itemCount: box.length,
          itemBuilder: (context, index) {
            final amol = box.getAt(index);
            return AmolCard(
              name: amol["name"],
              amolId: amol["id"],
              boxIndex: index,
              index: index,
              recordsBox: recordsBox,
              t: t,
              onTap: () => enterCountDialog(context, amol["id"], t),
              onEdit: () => editAmolDialog(context, t, index, amol["name"]),
              onDelete: () =>
                  deleteAmolDialog(context, t, index, amol["name"], amol["id"]),
            );
          },
        );
      },
    );
  }
}
