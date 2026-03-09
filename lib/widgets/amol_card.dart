// ═══════════════════════════════════════════════════════════════════════════
//  FILE: amol_card.dart
//  Contains: AmolCard, ActionSheet, _SheetAction
// ═══════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../app_theme.dart';
import '../homepage.dart';

class AmolCard extends StatefulWidget {
  final String name;
  final int amolId, boxIndex, index;
  final Box recordsBox;
  final AppTheme t;
  final VoidCallback onTap, onEdit, onDelete;

  const AmolCard({
    super.key,
    required this.name,
    required this.amolId,
    required this.boxIndex,
    required this.index,
    required this.recordsBox,
    required this.t,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<AmolCard> createState() => _AmolCardState();
}

class _AmolCardState extends State<AmolCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _longPressCtrl;
  late Animation<double> _longPressScale;

  @override
  void initState() {
    super.initState();
    _longPressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _longPressScale = Tween(
      begin: 1.0,
      end: 0.93,
    ).animate(CurvedAnimation(parent: _longPressCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _longPressCtrl.dispose();
    super.dispose();
  }

  int get _total {
    int total = 0;
    for (var item in widget.recordsBox.values) {
      if (item["amol_id"] == widget.amolId) total += (item["count"] as int);
    }
    return total;
  }

  Color get _cardAccent =>
      widget.t.barPalette[widget.index % widget.t.barPalette.length];

  /// Compact large numbers: 100000 → "100K"
  String _compact(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000)
      return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}K';
    return '$n';
  }

  void _handleLongPress() {
    HapticFeedback.mediumImpact();
    _longPressCtrl.forward().then((_) => _longPressCtrl.reverse());
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ActionSheet(
        t: widget.t,
        name: widget.name,
        cardAccent: _cardAccent,
        onEdit: () {
          Navigator.pop(context);
          widget.onEdit();
        },
        onDelete: () {
          Navigator.pop(context);
          widget.onDelete();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      onLongPress: _handleLongPress,
      child: ScaleTransition(
        scale: _longPressScale,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _pressed ? _cardAccent.withOpacity(0.45) : t.cardBorder,
              ),
              boxShadow: [
                if (!t.isDark)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Avatar
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _cardAccent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: _cardAccent.withOpacity(0.28)),
                    ),
                    child: Center(
                      child: Text(
                        widget.name.isNotEmpty
                            ? widget.name[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          color: _cardAccent,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Name & hint
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: TextStyle(
                            color: t.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              'Tap to log',
                              style: TextStyle(
                                color: t.textMuted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 1,
                              height: 10,
                              color: t.textMuted.withOpacity(0.4),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Hold to edit',
                              style: TextStyle(
                                color: t.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Count badge — live update + overflow safe
                  ValueListenableBuilder(
                    valueListenable: widget.recordsBox.listenable(),
                    builder: (_, __, ___) {
                      final total = _total;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          maxWidth: 72,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _cardAccent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _cardAccent.withOpacity(0.25),
                          ),
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _compact(total),
                              style: TextStyle(
                                color: _cardAccent,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: t.textMuted,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  ACTION SHEET
// ═══════════════════════════════════════════════════════════════════════════

class ActionSheet extends StatelessWidget {
  final AppTheme t;
  final String name;
  final Color cardAccent;
  final VoidCallback onEdit, onDelete;

  const ActionSheet({
    super.key,
    required this.t,
    required this.name,
    required this.cardAccent,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(t.isDark ? 0.5 : 0.12),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: t.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Item identity
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: cardAccent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cardAccent.withOpacity(0.28)),
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: TextStyle(
                          color: cardAccent,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            color: t.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Choose an action',
                          style: TextStyle(color: t.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(height: 1, color: t.cardBorder),
            ),
            const SizedBox(height: 8),

            _SheetAction(
              t: t,
              icon: Icons.edit_rounded,
              label: 'Edit Name',
              sublabel: 'Rename this item',
              color: t.accent,
              onTap: onEdit,
            ),
            _SheetAction(
              t: t,
              icon: Icons.delete_rounded,
              label: 'Delete Item',
              sublabel: 'Remove item and all its records',
              color: t.danger,
              onTap: onDelete,
              isDestructive: true,
            ),

            const SizedBox(height: 8),

            // Cancel button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.cardBorder),
                  ),
                  child: Center(
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: t.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Single action row inside the sheet ────────────────────────────────────
class _SheetAction extends StatefulWidget {
  final AppTheme t;
  final IconData icon;
  final String label, sublabel;
  final Color color;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SheetAction({
    required this.t,
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  State<_SheetAction> createState() => _SheetActionState();
}

class _SheetActionState extends State<_SheetAction> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _pressed
              ? widget.color.withOpacity(0.10)
              : widget.color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _pressed
                ? widget.color.withOpacity(0.35)
                : widget.color.withOpacity(0.15),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(widget.icon, color: widget.color, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.isDestructive
                          ? widget.color
                          : t.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    widget.sublabel,
                    style: TextStyle(color: t.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: widget.color.withOpacity(0.5),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
