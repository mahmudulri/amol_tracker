// ═══════════════════════════════════════════════════════════════════════════
//  FILE: dialogs.dart
//  Contains: addAmolDialog, enterCountDialog, editAmolDialog,
//            deleteAmolDialog, _StyledDialog
// ═══════════════════════════════════════════════════════════════════════════

import 'package:amoltracker/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

// ── Add Amol ───────────────────────────────────────────────────────────────
void addAmolDialog(BuildContext context, AppTheme t) {
  final ctrl = TextEditingController();
  showDialog(
    context: context,
    builder: (_) => _StyledDialog(
      t: t,
      iconData: Icons.add_rounded,
      iconColor: t.accentLight,
      iconBg: t.accentGlow,
      accentColor: t.accent,
      buttonTextColor: Colors.white,
      title: 'New Item',
      hintText: 'Item name…',
      keyboardType: TextInputType.text,
      controller: ctrl,
      buttonLabel: 'Save',
      onSave: () {
        if (ctrl.text.trim().isEmpty) return;
        Hive.box("amols").add({
          "id": DateTime.now().millisecondsSinceEpoch,
          "name": ctrl.text.trim(),
        });
        Navigator.pop(context);
      },
    ),
  );
}

// ── Enter Count ────────────────────────────────────────────────────────────
void enterCountDialog(BuildContext context, int amolId, AppTheme t) {
  final ctrl = TextEditingController();
  showDialog(
    context: context,
    builder: (_) => _StyledDialog(
      t: t,
      iconData: Icons.numbers_rounded,
      iconColor: t.teal,
      iconBg: t.tealGlow,
      accentColor: t.teal,
      buttonTextColor: t.isDark ? const Color(0xFF0A0A0F) : Colors.white,
      title: 'Log Count',
      hintText: '0',
      keyboardType: TextInputType.number,
      controller: ctrl,
      buttonLabel: 'Save',
      centerInput: true,
      onSave: () {
        final count = int.tryParse(ctrl.text.trim());
        if (count == null) return;
        Hive.box("records").add({
          "amol_id": amolId,
          "count": count,
          "date": DateTime.now().toString(),
        });
        Navigator.pop(context);
      },
    ),
  );
}

// ── Edit Name ──────────────────────────────────────────────────────────────
void editAmolDialog(
  BuildContext context,
  AppTheme t,
  int boxIndex,
  String currentName,
) {
  final ctrl = TextEditingController(text: currentName);
  showDialog(
    context: context,
    builder: (_) => _StyledDialog(
      t: t,
      iconData: Icons.edit_rounded,
      iconColor: t.accentLight,
      iconBg: t.accentGlow,
      accentColor: t.accent,
      buttonTextColor: Colors.white,
      title: 'Edit Name',
      hintText: 'New name…',
      keyboardType: TextInputType.text,
      controller: ctrl,
      buttonLabel: 'Update',
      onSave: () {
        if (ctrl.text.trim().isEmpty) return;
        final box = Hive.box("amols");
        final amol = box.getAt(boxIndex);
        box.putAt(boxIndex, {"id": amol["id"], "name": ctrl.text.trim()});
        Navigator.pop(context);
      },
    ),
  );
}

// ── Delete ─────────────────────────────────────────────────────────────────
void deleteAmolDialog(
  BuildContext context,
  AppTheme t,
  int boxIndex,
  String name,
  int amolId,
) {
  showDialog(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(t.isDark ? 0.5 : 0.10),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Warning icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: t.dangerGlow,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_forever_rounded,
                  color: t.danger,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Delete "$name"?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This will also delete all logged records for this item. This cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: t.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  // Cancel
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 48,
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
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Confirm delete
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Delete all records tied to this amol
                        final recBox = Hive.box("records");
                        final keysToDelete = recBox.keys
                            .where((k) => recBox.get(k)?["amol_id"] == amolId)
                            .toList();
                        for (final k in keysToDelete) {
                          recBox.delete(k);
                        }
                        // Delete the amol itself
                        Hive.box("amols").deleteAt(boxIndex);
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: t.danger,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: t.danger.withOpacity(0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'Delete',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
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
  );
}

// ═══════════════════════════════════════════════════════════════════════════
//  SHARED DIALOG SHELL
// ═══════════════════════════════════════════════════════════════════════════

class _StyledDialog extends StatelessWidget {
  final AppTheme t;
  final IconData iconData;
  final Color iconColor, iconBg, accentColor, buttonTextColor;
  final String title, hintText, buttonLabel;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final VoidCallback onSave;
  final bool centerInput;

  const _StyledDialog({
    required this.t,
    required this.iconData,
    required this.iconColor,
    required this.iconBg,
    required this.accentColor,
    required this.buttonTextColor,
    required this.title,
    required this.hintText,
    required this.buttonLabel,
    required this.controller,
    required this.keyboardType,
    required this.onSave,
    this.centerInput = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(t.isDark ? 0.50 : 0.10),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title row
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(iconData, color: iconColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: TextStyle(
                      color: t.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Input
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                textAlign: centerInput ? TextAlign.center : TextAlign.start,
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: centerInput ? 26 : 15,
                  fontWeight: centerInput ? FontWeight.w700 : FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    color: t.textMuted,
                    fontSize: centerInput ? 26 : 14,
                  ),
                  filled: true,
                  fillColor: t.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: t.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: t.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: accentColor, width: 1.5),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: centerInput ? 20 : 14,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Save button
              GestureDetector(
                onTap: onSave,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      buttonLabel,
                      style: TextStyle(
                        color: buttonTextColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
