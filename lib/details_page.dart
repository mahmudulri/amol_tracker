import 'package:amoltracker/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  DATA MODELS
// ═══════════════════════════════════════════════════════════════════════════

class _Record {
  final dynamic hiveKey; // key inside the records box — used for deletion
  final int amolId;
  final int count;
  final DateTime date;
  final String amolName;

  const _Record({
    required this.hiveKey,
    required this.amolId,
    required this.count,
    required this.date,
    required this.amolName,
  });
}

abstract class _ListItem {}

class _MonthDivider extends _ListItem {
  final String label;
  _MonthDivider(this.label);
}

class _DayHeader extends _ListItem {
  final String label;
  final int total;
  _DayHeader(this.label, this.total);
}

class _RecordItem extends _ListItem {
  final _Record record;
  _RecordItem(this.record);
}

// ═══════════════════════════════════════════════════════════════════════════
//  DETAILS PAGE
// ═══════════════════════════════════════════════════════════════════════════

class DetailsPage extends StatefulWidget {
  const DetailsPage({super.key});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage>
    with SingleTickerProviderStateMixin {
  final recordsBox = Hive.box("records");
  final amolsBox = Hive.box("amols");

  DateTime? _fromDate;
  DateTime? _toDate;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────────────────
  String _amolName(int id) {
    for (var a in amolsBox.values) {
      if (a["id"] == id) return a["name"] as String;
    }
    return 'Item #$id';
  }

  List<_Record> _parseRecords() {
    final list = <_Record>[];
    for (final key in recordsBox.keys) {
      final item = recordsBox.get(key);
      if (item == null) continue;
      final date = DateTime.tryParse(item["date"] ?? '');
      if (date == null) continue;
      if (_fromDate != null && date.isBefore(_fromDate!)) continue;
      if (_toDate != null &&
          date.isAfter(_toDate!.add(const Duration(days: 1))))
        continue;

      list.add(
        _Record(
          hiveKey: key,
          amolId: item["amol_id"] as int,
          count: item["count"] as int,
          date: date,
          amolName: _amolName(item["amol_id"] as int),
        ),
      );
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<_ListItem> _buildItems(List<_Record> records) {
    final items = <_ListItem>[];
    String lastMonth = '';
    String lastDay = '';

    for (final r in records) {
      final monthKey = _monthKey(r.date);
      final dayKey = _dayKey(r.date);

      if (monthKey != lastMonth) {
        items.add(_MonthDivider(_formatMonth(r.date)));
        lastMonth = monthKey;
        lastDay = '';
      }
      if (dayKey != lastDay) {
        final dayTotal = records
            .where((x) => _dayKey(x.date) == dayKey)
            .fold<int>(0, (s, x) => s + x.count);
        items.add(_DayHeader(_formatDay(r.date), dayTotal));
        lastDay = dayKey;
      }
      items.add(_RecordItem(r));
    }
    return items;
  }

  // ── Date helpers ────────────────────────────────────────────────────────
  static String _monthKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';
  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static const _months = [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _shortMonths = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _formatMonth(DateTime d) => '${_months[d.month]} ${d.year}';
  static String _formatDay(DateTime d) =>
      '${d.day} ${_shortMonths[d.month]} ${d.year}';

  // ── Date range picker ───────────────────────────────────────────────────
  Future<void> _pickDateRange(BuildContext context, AppTheme t) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: (_fromDate != null && _toDate != null)
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : null,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: t.isDark
              ? ColorScheme.dark(
                  primary: t.accent,
                  onPrimary: Colors.white,
                  surface: t.card,
                  onSurface: t.textPrimary,
                )
              : ColorScheme.light(
                  primary: t.accent,
                  onPrimary: Colors.white,
                  surface: t.card,
                  onSurface: t.textPrimary,
                ),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _fromDate = range.start;
        _toDate = range.end;
      });
    }
  }

  void _clearFilter() => setState(() {
    _fromDate = null;
    _toDate = null;
  });

  // ── DELETE a single record ──────────────────────────────────────────────
  void _deleteRecord(BuildContext context, AppTheme t, _Record record) {
    // Haptic + delete immediately, then show undo snackbar
    HapticFeedback.mediumImpact();

    // Save a copy for undo
    final saved = recordsBox.get(record.hiveKey);
    recordsBox.delete(record.hiveKey);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: t.card,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: t.cardBorder),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 4),
        content: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: t.dangerGlow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: t.danger,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Record deleted',
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                // Undo: re-insert with same key
                if (saved != null) {
                  recordsBox.put(record.hiveKey, saved);
                }
                ScaffoldMessenger.of(context).clearSnackBars();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: t.accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: t.accent.withOpacity(0.3)),
                ),
                child: Text(
                  'Undo',
                  style: TextStyle(
                    color: t.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Confirm delete dialog ───────────────────────────────────────────────
  void _confirmDelete(BuildContext context, AppTheme t, _Record record) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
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
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: t.dangerGlow,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_forever_rounded,
                    color: t.danger,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Delete this record?',
                  style: TextStyle(
                    color: t.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      color: t.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                    children: [
                      const TextSpan(text: 'This will remove '),
                      TextSpan(
                        text: '+${record.count}',
                        style: TextStyle(
                          color: t.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: ' from '),
                      TextSpan(
                        text: record.amolName,
                        style: TextStyle(
                          color: t.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text: '. The total will update everywhere.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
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
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          _deleteRecord(context, t, record);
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

  // ── BUILD ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = AppTheme(isDark);

    return Scaffold(
      backgroundColor: t.bg,
      body: ValueListenableBuilder(
        valueListenable: recordsBox.listenable(),
        builder: (context, box, _) {
          final records = _parseRecords();
          final items = _buildItems(records);

          return FadeTransition(
            opacity: _fadeAnim,
            child: CustomScrollView(
              slivers: [
                // ── APP BAR ────────────────────────────────────────
                SliverAppBar(
                  surfaceTintColor: Colors.transparent,
                  pinned: true,
                  backgroundColor: t.bg,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  toolbarHeight: 64,
                  title: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: t.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: t.cardBorder),
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: t.textPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ShaderMask(
                          shaderCallback: (r) => LinearGradient(
                            colors: [t.accentLight, t.teal],
                          ).createShader(r),
                          child: const Text(
                            'Analytics',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: t.accent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: t.accent.withOpacity(0.25)),
                        ),
                        child: Text(
                          '${records.fold<int>(0, (s, r) => s + r.count)} total',
                          style: TextStyle(
                            color: t.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── FILTER BAR ─────────────────────────────────────
                SliverToBoxAdapter(child: _buildFilterBar(context, t)),

                // ── HINT ───────────────────────────────────────────
                if (items.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.swipe_left_rounded,
                            color: t.textMuted,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Swipe left to delete  ·  Hold to confirm',
                            style: TextStyle(color: t.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ── EMPTY STATE ────────────────────────────────────
                if (items.isEmpty)
                  SliverFillRemaining(child: _buildEmpty(t))
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            _buildListItem(items[index], t, context),
                        childCount: items.length,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── FILTER BAR ──────────────────────────────────────────────────────────
  Widget _buildFilterBar(BuildContext context, AppTheme t) {
    final hasFilter = _fromDate != null || _toDate != null;
    final label = hasFilter
        ? '${_formatDay(_fromDate!)}  →  ${_formatDay(_toDate!)}'
        : 'Filter by date range';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _pickDateRange(context, t),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 46,
                decoration: BoxDecoration(
                  color: hasFilter ? t.accent.withOpacity(0.10) : t.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasFilter
                        ? t.accent.withOpacity(0.40)
                        : t.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Icon(
                      Icons.date_range_rounded,
                      color: hasFilter ? t.accent : t.textMuted,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasFilter ? t.accent : t.textMuted,
                          fontSize: 13,
                          fontWeight: hasFilter
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (hasFilter) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _clearFilter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.cardBorder),
                ),
                child: Icon(
                  Icons.close_rounded,
                  color: t.textSecondary,
                  size: 18,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── LIST ITEM DISPATCHER ────────────────────────────────────────────────
  Widget _buildListItem(_ListItem item, AppTheme t, BuildContext context) {
    if (item is _MonthDivider) return _buildMonthDivider(item, t);
    if (item is _DayHeader) return _buildDayHeader(item, t);
    if (item is _RecordItem) return _buildRecordCard(item.record, t, context);
    return const SizedBox.shrink();
  }

  // ── MONTH DIVIDER ───────────────────────────────────────────────────────
  Widget _buildMonthDivider(_MonthDivider item, AppTheme t) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, t.cardBorder],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [t.accent.withOpacity(0.18), t.teal.withOpacity(0.14)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.accent.withOpacity(0.30)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  color: t.accentLight,
                  size: 13,
                ),
                const SizedBox(width: 6),
                Text(
                  item.label,
                  style: TextStyle(
                    color: t.accentLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [t.cardBorder, Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── DAY HEADER ──────────────────────────────────────────────────────────
  Widget _buildDayHeader(_DayHeader item, AppTheme t) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: t.teal.withOpacity(0.10),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.teal.withOpacity(0.22)),
            ),
            child: Text(
              item.label,
              style: TextStyle(
                color: t.teal,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, color: t.cardBorder)),
          const SizedBox(width: 10),
          Text(
            'Total: ${item.total}',
            style: TextStyle(
              color: t.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── RECORD CARD  (swipe-to-delete + long-press confirm) ─────────────────
  Widget _buildRecordCard(_Record r, AppTheme t, BuildContext context) {
    final colors = t.barPalette;
    final color = colors[r.amolId % colors.length];
    final timeStr =
        '${r.date.hour.toString().padLeft(2, '0')}:'
        '${r.date.minute.toString().padLeft(2, '0')}';

    return Dismissible(
      key: ValueKey(r.hiveKey),
      direction: DismissDirection.endToStart,

      // ── Red delete background ──────────────────────────────────────
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: t.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_rounded, color: Colors.white, size: 22),
            const SizedBox(height: 2),
            Text(
              'Delete',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),

      // ── Confirm before actually dismissing ─────────────────────────
      confirmDismiss: (_) async {
        HapticFeedback.mediumImpact();
        bool confirmed = false;
        await showDialog(
          context: context,
          builder: (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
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
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: t.dangerGlow,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.delete_forever_rounded,
                        color: t.danger,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Delete this record?',
                      style: TextStyle(
                        color: t.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          color: t.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(text: 'This will remove '),
                          TextSpan(
                            text: '+${r.count}',
                            style: TextStyle(
                              color: t.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(text: ' from '),
                          TextSpan(
                            text: r.amolName,
                            style: TextStyle(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(
                            text: '. The total will update everywhere.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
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
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              confirmed = true;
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
        return confirmed;
      },

      onDismissed: (_) {
        recordsBox.delete(r.hiveKey);

        // Undo snackbar
        final saved = {
          "amol_id": r.amolId,
          "count": r.count,
          "date": r.date.toString(),
        };
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: t.card,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: t.cardBorder),
            ),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            duration: const Duration(seconds: 4),
            content: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: t.dangerGlow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: t.danger,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Record deleted',
                    style: TextStyle(
                      color: t.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    recordsBox.put(r.hiveKey, saved);
                    ScaffoldMessenger.of(context).clearSnackBars();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: t.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: t.accent.withOpacity(0.3)),
                    ),
                    child: Text(
                      'Undo',
                      style: TextStyle(
                        color: t.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },

      // ── The actual card ────────────────────────────────────────────
      child: GestureDetector(
        onLongPress: () => _confirmDelete(context, t, r),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.cardBorder),
            boxShadow: t.isDark
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Color strip
                Container(
                  width: 4,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),

                // Name + time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.amolName,
                        style: TextStyle(
                          color: t.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        timeStr,
                        style: TextStyle(color: t.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),

                // Count badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withOpacity(0.28)),
                  ),
                  child: Text(
                    '+${r.count}',
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_left_rounded,
                  color: t.textMuted.withOpacity(0.4),
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── EMPTY STATE ─────────────────────────────────────────────────────────
  Widget _buildEmpty(AppTheme t) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: t.card,
              shape: BoxShape.circle,
              border: Border.all(color: t.cardBorder),
            ),
            child: Icon(Icons.inbox_rounded, color: t.textMuted, size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            'No records found',
            style: TextStyle(
              color: t.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _fromDate != null
                ? 'Try a different date range'
                : 'Log some counts from the home screen',
            style: TextStyle(color: t.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
