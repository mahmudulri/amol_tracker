// ═══════════════════════════════════════════════════════════════════════════
//  FILE: graph_widget.dart
//  Contains: buildGraph()
// ═══════════════════════════════════════════════════════════════════════════

import 'package:amoltracker/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive/hive.dart';

Widget buildGraph(Box recordsBox, AppTheme t) {
  final Map<int, int> totals = {};
  for (var item in recordsBox.values) {
    final id = item["amol_id"] as int;
    final cnt = item["count"] as int;
    totals[id] = (totals[id] ?? 0) + cnt;
  }

  if (totals.isEmpty) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.insert_chart_outlined_rounded,
            color: t.textMuted,
            size: 38,
          ),
          const SizedBox(height: 8),
          Text(
            'No data yet',
            style: TextStyle(color: t.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  final entries = totals.entries.toList();

  return BarChart(
    BarChartData(
      backgroundColor: Colors.transparent,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: t.cardBorder, strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (v, _) => Text(
              '${v.toInt()}',
              style: TextStyle(color: t.textMuted, fontSize: 10),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 26,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              return Text(
                i < entries.length ? '#${i + 1}' : '',
                style: TextStyle(color: t.textMuted, fontSize: 10),
              );
            },
          ),
        ),
      ),
      barGroups: entries.asMap().entries.map((e) {
        final i = e.key;
        final value = e.value.value;
        final barColor = t.barPalette[i % t.barPalette.length];
        return BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: value.toDouble(),
              width: 18,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
              gradient: LinearGradient(
                colors: [barColor, barColor.withOpacity(0.45)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ],
        );
      }).toList(),
    ),
  );
}
