import 'package:bricks_company_sys/data/sample_data.dart';
import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/models/enums.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:bricks_company_sys/widgets/app_cards.dart';
import 'package:bricks_company_sys/widgets/simple_charts.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
//  Brand tokens
// ─────────────────────────────────────────────────────────────
class C {
  // Browns / kiln brand
  static const brown900 = Color(0xFF4B2E1F);
  static const brown700 = Color(0xFF8F4F26);
  static const brown100 = Color(0xFFF3E1C5);
  static const brown50 = Color(0xFFFCF8F2);

  // Semantic
  static const danger = Color(0xFFA32D2D);
  static const dangerBg = Color(0xFFFCEBEB);
  static const dangerBdr = Color(0xFFF7C1C1);

  static const warn = Color(0xFF854F0B);
  static const warnBg = Color(0xFFFAEEDA);
  static const warnBdr = Color(0xFFFAC775);
  static const warnMid = Color(0xFFEF9F27);

  static const safe = Color(0xFF0F6E56);
  static const safeBg = Color(0xFFE1F5EE);
  static const safeBdr = Color(0xFF9FE1CB);
  static const safeMid = Color(0xFF1D9E75);

  static const info = Color(0xFF185FA5);
  static const infoBg = Color(0xFFE6F1FB);
  static const infoBdr = Color(0xFFB5D4F4);
  static const infoMid = Color(0xFF378ADD);

  static const green = Color(0xFF3B6D11);
  static const greenMid = Color(0xFF639922);
  static const greenBg = Color(0xFFEAF3DE);

  static const border = Color(0xFFE7D8C7);
  static const surface = Color(0xFFF6F1E7);
  static const card = Colors.white;
}

// ─────────────────────────────────────────────────────────────
//  Entry point – replaces buildDashboard in modules.dart
// ─────────────────────────────────────────────────────────────
Widget buildDashboard({
  required BuildContext context,
  required AppState state,
  required AppText text,
}) {
  return _DashboardView(state: state, text: text);
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _TopStatusBar(state: state),
        const SizedBox(height: 16),
        _KpiStrip(state: state, text: text),
        const SizedBox(height: 16),
        _KilnChamberPanel(state: state, text: text),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _WorkerOutputCard(state: state, text: text)),
            const SizedBox(width: 14),
            Expanded(child: _ProductionChartCard(text: text)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: _RecentActivityCard(state: state, text: text),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 4,
              child: _DebtorWatchlistCard(state: state, text: text),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _FinanceSnapshotCard(state: state, text: text)),
            const SizedBox(width: 14),
            Expanded(child: _InventoryLevelsCard(state: state, text: text)),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Top status bar
// ─────────────────────────────────────────────────────────────
class _TopStatusBar extends StatelessWidget {
  const _TopStatusBar({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final highRisk =
        state.highRiskDebtors.where((d) => d.riskLevel == 'High').length;
    final today = DateTime.now();
    final month = today.month.toString().padLeft(2, '0');
    final day = today.day.toString().padLeft(2, '0');
    final dateLabel = '${today.year}-$month-$day';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.border),
      ),
      child: Row(
        children: [
          _StatusPill(
            label: dateLabel,
            color: C.warn,
            bg: C.warnBg,
            border: C.warnBdr,
          ),
          const SizedBox(width: 8),
          _StatusPill(
            label: 'Line 1 active',
            color: C.safe,
            bg: C.safeBg,
            border: C.safeBdr,
          ),
          const SizedBox(width: 8),
          _StatusPill(
            label: 'Line 2 active',
            color: C.safe,
            bg: C.safeBg,
            border: C.safeBdr,
          ),
          const SizedBox(width: 8),
          if (highRisk > 0)
            _StatusPill(
              label: '$highRisk high-risk debtor${highRisk > 1 ? 's' : ''}',
              color: C.danger,
              bg: C.dangerBg,
              border: C.dangerBdr,
            ),
          const Spacer(),
          Text(
            'Brick Kiln Management System',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[500],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.bg,
    required this.border,
  });

  final String label;
  final Color color;
  final Color bg;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  KPI strip
// ─────────────────────────────────────────────────────────────
class _KpiStrip extends StatelessWidget {
  const _KpiStrip({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final totalProduction = state.productionEntries.fold<int>(
      0,
      (s, e) => s + e.quantity,
    );
    final profit = state.estimatedOperatingProfit;
    final cash = state.estimatedCashPosition;

    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            label: text.t('Today\'s output', 'آج کی پیداوار'),
            value: '$totalProduction',
            sub: 'bricks across ${state.productionEntries.length} entries',
            accentColor: C.warnMid,
            fillFraction: .72,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiCard(
            label: text.t('Sales this week', 'ہفتہ کی فروخت'),
            value: formatRs(state.totalSalesValue),
            sub: '${state.salesInvoices.length} invoices',
            accentColor: C.safeMid,
            fillFraction: .55,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiCard(
            label: text.t('Receivables', 'وصولیاں'),
            value: formatRs(state.totalReceivables),
            sub: '${state.debtors.length} debtors open',
            accentColor: C.brown700,
            fillFraction: .80,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiCard(
            label: text.t('Operating profit', 'آپریٹنگ منافع'),
            value: formatRs(profit),
            sub: '${state.grossMarginPercent.toStringAsFixed(1)}% margin',
            accentColor: profit >= 0 ? C.greenMid : C.danger,
            fillFraction:
                (profit /
                        (state.totalSalesValue == 0
                            ? 1
                            : state.totalSalesValue))
                    .clamp(0, 1)
                    .toDouble(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiCard(
            label: text.t('Cash position', 'نقد پوزیشن'),
            value: formatRs(cash),
            sub: 'after payroll & purchases',
            accentColor: cash >= 0 ? C.infoMid : C.danger,
            fillFraction: .30,
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.accentColor,
    required this.fillFraction,
  });

  final String label;
  final String value;
  final String sub;
  final Color accentColor;
  final double fillFraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(.18)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: .6,
              color: Color(0xFF888780),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(sub, style: TextStyle(fontSize: 11, color: accentColor)),
          const SizedBox(height: 10),
          // Accent bar at bottom
          FractionallySizedBox(
            widthFactor: fillFraction.clamp(0.02, 1.0),
            child: Container(height: 3, color: accentColor),
          ),
          const SizedBox(height: 0),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Kiln chamber panel
// ─────────────────────────────────────────────────────────────
enum _ChamberState { firing, loaded, cooling, empty }

class _KilnChamberPanel extends StatelessWidget {
  const _KilnChamberPanel({required this.state, required this.text});

  final AppState state;
  final AppText text;

  // Hard-coded demo chamber states; replace with real model data when available
  static const _line1 = [
    _ChamberState.firing,
    _ChamberState.firing,
    _ChamberState.loaded,
    _ChamberState.loaded,
    _ChamberState.cooling,
    _ChamberState.empty,
  ];

  static const _line2 = [
    _ChamberState.cooling,
    _ChamberState.cooling,
    _ChamberState.cooling,
    _ChamberState.loaded,
    _ChamberState.empty,
    _ChamberState.empty,
  ];

  @override
  Widget build(BuildContext context) {
    return _DashCard(
      title: text.t(
        'Kiln lines — chamber status',
        'بھٹہ لائنیں — چیمبر کی حالت',
      ),
      trailing: _StatusPill(
        label: 'Live',
        color: C.safe,
        bg: C.safeBg,
        border: C.safeBdr,
      ),
      child: Row(
        children: [
          Expanded(
            child: _KilnLineCard(
              lineName: 'Line 1',
              status: 'Firing',
              statusColor: C.warn,
              statusBg: C.warnBg,
              statusBdr: C.warnBdr,
              headerBg: C.warnBg,
              chambers: _line1,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _KilnLineCard(
              lineName: 'Line 2',
              statusBg: C.safeBg,
              statusBdr: C.safeBdr,
              status: 'Cooling',
              statusColor: C.safe,
              headerBg: C.safeBg,
              chambers: _line2,
            ),
          ),
        ],
      ),
    );
  }
}

class _KilnLineCard extends StatelessWidget {
  const _KilnLineCard({
    required this.lineName,
    required this.status,
    required this.statusColor,
    required this.statusBg,
    required this.statusBdr,
    required this.headerBg,
    required this.chambers,
  });

  final String lineName;
  final String status;
  final Color statusColor;
  final Color statusBg;
  final Color statusBdr;
  final Color headerBg;
  final List<_ChamberState> chambers;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: headerBg,
            child: Row(
              children: [
                Text(
                  lineName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
                const Spacer(),
                _StatusPill(
                  label: status,
                  color: statusColor,
                  bg: statusBg,
                  border: statusBdr,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children:
                  chambers
                      .map(
                        (c) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _Chamber(state: c),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
          // Legend
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: const [
                _LegendDot(color: C.warnMid, label: 'Firing'),
                SizedBox(width: 10),
                _LegendDot(color: C.safeMid, label: 'Loaded'),
                SizedBox(width: 10),
                _LegendDot(color: C.infoMid, label: 'Cooling'),
                SizedBox(width: 10),
                _LegendDot(color: Color(0xFFB4B2A9), label: 'Empty'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chamber extends StatelessWidget {
  const _Chamber({required this.state});

  final _ChamberState state;

  @override
  Widget build(BuildContext context) {
    Color bg, dotColor;
    String label;
    switch (state) {
      case _ChamberState.firing:
        bg = C.warnBg;
        dotColor = C.warnMid;
        label = 'F';
        break;
      case _ChamberState.loaded:
        bg = C.safeBg;
        dotColor = C.safeMid;
        label = 'L';
        break;
      case _ChamberState.cooling:
        bg = C.infoBg;
        dotColor = C.infoMid;
        label = 'C';
        break;
      case _ChamberState.empty:
        bg = const Color(0xFFF1EFE8);
        dotColor = const Color(0xFFB4B2A9);
        label = '—';
        break;
    }
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: dotColor.withOpacity(.35)),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: dotColor,
              ),
            ),
          ),
          Positioned(
            top: 5,
            right: 5,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF888780)),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Worker output card
// ─────────────────────────────────────────────────────────────
class _WorkerOutputCard extends StatelessWidget {
  const _WorkerOutputCard({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final maxBricks = state.workers
        .map((w) => state.productionForWorker(w.name))
        .fold<int>(0, (a, b) => b > a ? b : a);

    return _DashCard(
      title: text.t('Worker output', 'مزدوروں کی پیداوار'),
      trailing: _StatusPill(
        label: '${state.workers.where((w) => w.active).length} active',
        color: C.safe,
        bg: C.safeBg,
        border: C.safeBdr,
      ),
      child: Column(
        children:
            state.workers.map((worker) {
              final bricks = state.productionForWorker(worker.name);
              final earned = bricks * worker.pieceRate;
              final fraction = maxBricks == 0 ? 0.0 : bricks / maxBricks;

              // Is this worker present today?
              final today = DateTime.now();
              final attendanceToday =
                  state.attendanceEntries
                      .where(
                        (a) =>
                            a.workerName == worker.name &&
                            a.date.year == today.year &&
                            a.date.month == today.month &&
                            a.date.day == today.day,
                      )
                      .toList();
              final isPresent =
                  attendanceToday.isEmpty || attendanceToday.first.present;

              // Pick avatar color by index
              final colors = [
                (C.warnBg, C.warn),
                (C.safeBg, C.safe),
                (C.dangerBg, C.danger),
                (C.infoBg, C.info),
              ];
              final ci = state.workers.indexOf(worker) % colors.length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: colors[ci].$1,
                      child: Text(
                        worker.name.characters.first,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors[ci].$2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  worker.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (!isPresent)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: C.dangerBg,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: const Text(
                                    'absent',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: C.danger,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            worker.job,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF888780),
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: fraction,
                              minHeight: 5,
                              backgroundColor: C.brown100.withOpacity(.5),
                              valueColor: AlwaysStoppedAnimation(colors[ci].$2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${bricks.toString()} bricks',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          formatRs(earned),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF888780),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Production trend chart (reuses existing BarTrendChart)
// ─────────────────────────────────────────────────────────────
class _ProductionChartCard extends StatelessWidget {
  const _ProductionChartCard({required this.text});

  final AppText text;

  @override
  Widget build(BuildContext context) {
    return _DashCard(
      title: text.t('7-day production', '7 دن کی پیداوار'),
      child: const BarTrendChart(
        points: SampleData.productionTrend,
        color: C.brown700,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Recent activity timeline card
// ─────────────────────────────────────────────────────────────
class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard({required this.state, required this.text});

  final AppState state;
  final AppText text;

  Color _dotColor(ProcessType type) {
    switch (type) {
      case ProcessType.firing:
        return C.warnMid;
      case ProcessType.nikasi:
        return C.infoMid;
      case ProcessType.pathai:
        return C.brown700;
      case ProcessType.kachiBharai:
        return C.safeMid;
      case ProcessType.drying:
        return const Color(0xFF888780);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = state.productionEntries.take(5).toList();

    return _DashCard(
      title: text.t('Recent activity', 'حالیہ سرگرمی'),
      child: Column(
        children: List.generate(entries.length, (i) {
          final e = entries[i];
          final dot = _dotColor(e.processType);
          final isLast = i == entries.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // timeline line + dot
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!isLast)
                    Container(width: 1.5, height: 44, color: C.border),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${e.workerName} — ${text.processLabel(e.processType)}, ${e.kilnLine}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatDate(e.date)}${e.fuelKg > 0 ? ' · ${e.fuelKg.toStringAsFixed(0)} kg coal' : ''}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF888780),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                '${e.quantity}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF5F5E5A),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Debtor watchlist
// ─────────────────────────────────────────────────────────────
class _DebtorWatchlistCard extends StatelessWidget {
  const _DebtorWatchlistCard({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final highRisk =
        state.highRiskDebtors.where((d) => d.riskLevel == 'High').length;

    return _DashCard(
      title: text.t('Debtor watchlist', 'قرض دار'),
      trailing:
          highRisk > 0
              ? _StatusPill(
                label: '$highRisk high risk',
                color: C.danger,
                bg: C.dangerBg,
                border: C.dangerBdr,
              )
              : null,
      child: Column(
        children:
            state.debtors.map((debtor) {
              final usage =
                  debtor.creditLimit == 0
                      ? 0.0
                      : (debtor.outstandingBalance / debtor.creditLimit).clamp(
                        0.0,
                        1.0,
                      );

              Color barColor, nameColor, daysColor;
              Color avatarBg;
              switch (debtor.riskLevel) {
                case 'High':
                  barColor = C.danger;
                  nameColor = C.danger;
                  daysColor = C.danger;
                  avatarBg = C.dangerBg;
                  break;
                case 'Medium':
                  barColor = C.warnMid;
                  nameColor = C.warn;
                  daysColor = C.warn;
                  avatarBg = C.warnBg;
                  break;
                default:
                  barColor = C.safeMid;
                  nameColor = C.safe;
                  daysColor = C.safe;
                  avatarBg = C.safeBg;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: avatarBg,
                      child: Text(
                        debtor.name.characters.first,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: barColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            debtor.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: nameColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${debtor.overdueDays} days overdue · ${debtor.riskLevel}',
                            style: TextStyle(fontSize: 11, color: daysColor),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: usage,
                              minHeight: 4,
                              backgroundColor: C.brown100,
                              valueColor: AlwaysStoppedAnimation(barColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      formatRs(debtor.outstandingBalance),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: barColor,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Finance snapshot
// ─────────────────────────────────────────────────────────────
class _FinanceSnapshotCard extends StatelessWidget {
  const _FinanceSnapshotCard({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final margin = state.grossMarginPercent.clamp(0.0, 100.0) / 100.0;
    final profit = state.estimatedOperatingProfit;

    return _DashCard(
      title: text.t('Finance snapshot', 'مالیاتی جائزہ'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Margin gauge
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Operating margin',
                      style: TextStyle(fontSize: 12, color: Color(0xFF888780)),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: margin,
                        minHeight: 10,
                        backgroundColor: C.brown100,
                        valueColor: const AlwaysStoppedAnimation(C.greenMid),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          '0%',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF888780),
                          ),
                        ),
                        Text(
                          '100%',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF888780),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '${state.grossMarginPercent.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: profit >= 0 ? C.green : C.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: C.border),
          const SizedBox(height: 12),
          _FinRow(label: 'Revenue', value: formatRs(state.totalSalesValue)),
          _FinRow(
            label: 'Purchases',
            value: '− ${formatRs(state.totalPurchasesValue)}',
            valueColor: C.danger,
          ),
          _FinRow(
            label: 'Gross payroll',
            value: '− ${formatRs(state.totalPayrollGross)}',
            valueColor: C.danger,
          ),
          _FinRow(
            label: 'Fuel cost est.',
            value: '− ${formatRs(state.fuelCostEstimate)}',
            valueColor: C.danger,
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: C.border),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Est. profit',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                formatRs(profit),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: profit >= 0 ? C.green : C.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinRow extends StatelessWidget {
  const _FinRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF2C2C2A),
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF888780)),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Inventory levels card
// ─────────────────────────────────────────────────────────────
class _InventoryLevelsCard extends StatelessWidget {
  const _InventoryLevelsCard({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final lowStock =
        state.inventory.where((i) => i.stock <= i.reorderLevel).length;

    return _DashCard(
      title: text.t('Inventory levels', 'انوینٹری کی سطح'),
      trailing:
          lowStock > 0
              ? _StatusPill(
                label: '$lowStock low stock',
                color: C.danger,
                bg: C.dangerBg,
                border: C.dangerBdr,
              )
              : null,
      child: Column(
        children:
            state.inventory.map((item) {
              final maxStock = item.reorderLevel * 4;
              final fraction =
                  maxStock == 0 ? 0.0 : (item.stock / maxStock).clamp(0.0, 1.0);
              final isLow = item.stock <= item.reorderLevel;

              Color barColor, iconBg;
              switch (item.category) {
                case 'Raw Material':
                  barColor = C.warnMid;
                  iconBg = C.warnBg;
                  break;
                case 'Fuel':
                  barColor = const Color(0xFF888780);
                  iconBg = const Color(0xFFF1EFE8);
                  break;
                case 'Finished Goods':
                  barColor = isLow ? C.danger : C.safeMid;
                  iconBg = isLow ? C.dangerBg : C.safeBg;
                  break;
                default:
                  barColor = C.infoMid;
                  iconBg = C.infoBg;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _iconForCategory(item.category),
                        size: 18,
                        color: barColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isLow)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: C.dangerBg,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: const Text(
                                    'low',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: C.danger,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            item.category,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF888780),
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: fraction,
                              minHeight: 4,
                              backgroundColor: C.brown100,
                              valueColor: AlwaysStoppedAnimation(barColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          item.stock >= 1000
                              ? '${(item.stock / 1000).toStringAsFixed(0)}K'
                              : item.stock.toStringAsFixed(0),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          item.unit,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF888780),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Raw Material':
        return Icons.terrain_outlined;
      case 'Fuel':
        return Icons.local_fire_department_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }
}

// ─────────────────────────────────────────────────────────────
//  Shared card shell
// ─────────────────────────────────────────────────────────────
class _DashCard extends StatelessWidget {
  const _DashCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// Widget buildDashboard({
//   required BuildContext context,
//   required AppState state,
//   required AppText text,
// }) {
//   final totalProduction = state.productionEntries.fold<int>(
//     0,
//     (sum, item) => sum + item.quantity,
//   );
//   final operatingProfit = state.estimatedOperatingProfit;

//   return ListView(
//     children: [
//       Wrap(
//         spacing: 16,
//         runSpacing: 16,
//         children: [
//           MetricCard(
//             title: text.t('Today Production', 'Today Production Urdu'),
//             value: '$totalProduction bricks',
//             tone: const Color(0xFF8F4F26),
//           ),
//           MetricCard(
//             title: text.t('Sales This Week', 'Sales This Week Urdu'),
//             value: formatRs(state.totalSalesValue),
//             tone: const Color(0xFF296A52),
//           ),
//           MetricCard(
//             title: text.t('Pending Receivables', 'Pending Receivables Urdu'),
//             value: formatRs(state.totalReceivables),
//             tone: const Color(0xFF7F5C11),
//           ),
//           MetricCard(
//             title: text.t('Worker Loan Balance', 'Worker Loan Balance Urdu'),
//             value: formatRs(state.totalWorkerLoanExposure),
//             tone: const Color(0xFF8B2D2D),
//           ),
//           MetricCard(
//             title: text.t('Operating Profit', 'Operating Profit Urdu'),
//             value: formatRs(operatingProfit),
//             tone:
//                 operatingProfit >= 0
//                     ? const Color(0xFF1E6A43)
//                     : const Color(0xFF8B2D2D),
//           ),
//         ],
//       ),
//       const SizedBox(height: 16),
//       Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//             child: SectionCard(
//               title: text.t('Production Trend', 'Production Trend Urdu'),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(text.t('Last 6 workdays', 'Last 6 workdays Urdu')),
//                   const SizedBox(height: 12),
//                   const BarTrendChart(
//                     points: SampleData.productionTrend,
//                     color: Color(0xFF8F4F26),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: SectionCard(
//               title: text.t('Revenue Trend', 'Revenue Trend Urdu'),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     text.t('Monthly revenue in lacs', 'Monthly revenue Urdu'),
//                   ),
//                   const SizedBox(height: 12),
//                   const LineTrendChart(
//                     points: SampleData.financeTrend,
//                     color: Color(0xFF296A52),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 16),
//       Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//             flex: 4,
//             child: SectionCard(
//               title: text.t('Command Center', 'Command Center Urdu'),
//               child: Column(
//                 children: [
//                   _ActionRow(
//                     label: 'Collection pressure',
//                     detail:
//                         '${formatRs(state.totalReceivables)} still open from customers',
//                     tone: const Color(0xFF7F5C11),
//                   ),
//                   _ActionRow(
//                     label: 'Labor cost',
//                     detail:
//                         '${formatRs(state.totalPayrollGross)} total earned this cycle',
//                     tone: const Color(0xFF8B2D2D),
//                   ),
//                   _ActionRow(
//                     label: 'Cash position',
//                     detail:
//                         '${formatRs(state.estimatedCashPosition)} after purchases and payroll payout',
//                     tone:
//                         state.estimatedCashPosition >= 0
//                             ? const Color(0xFF296A52)
//                             : const Color(0xFF8B2D2D),
//                   ),
//                   _ActionRow(
//                     label: 'Fuel cost estimate',
//                     detail:
//                         '${formatRs(state.fuelCostEstimate)} coal burned so far',
//                     tone: const Color(0xFF8F4F26),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             flex: 3,
//             child: SectionCard(
//               title: text.t('Debtor Watchlist', 'Debtor Watchlist Urdu'),
//               child: Column(
//                 children:
//                     state.highRiskDebtors.map((debtor) {
//                       return ListTile(
//                         contentPadding: EdgeInsets.zero,
//                         leading: CircleAvatar(
//                           backgroundColor: const Color(0xFFF3E1C5),
//                           child: Text(debtor.name.characters.first),
//                         ),
//                         title: Text(debtor.name),
//                         subtitle: Text(
//                           '${debtor.overdueDays} days overdue - ${debtor.riskLevel}',
//                         ),
//                         trailing: Text(formatRs(debtor.outstandingBalance)),
//                       );
//                     }).toList(),
//               ),
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 16),
//       Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//             flex: 3,
//             child: SectionCard(
//               title: text.t(
//                 'Operational Snapshot',
//                 'Operational Snapshot Urdu',
//               ),
//               child: Column(
//                 children: [
//                   InfoRow(
//                     label: text.t('Active workers', 'Active workers Urdu'),
//                     value:
//                         '${state.workers.where((worker) => worker.active).length}',
//                   ),
//                   InfoRow(
//                     label: text.t('Coal in stock', 'Coal in stock Urdu'),
//                     value: '${state.itemStock('Coal').toStringAsFixed(0)} kg',
//                   ),
//                   InfoRow(
//                     label: text.t(
//                       'First quality bricks',
//                       'First quality bricks Urdu',
//                     ),
//                     value: state
//                         .itemStock('First Quality Brick')
//                         .toStringAsFixed(0),
//                   ),
//                   InfoRow(
//                     label: text.t(
//                       'Average fuel / firing',
//                       'Average fuel / firing Urdu',
//                     ),
//                     value:
//                         '${state.averageFuelPerFiring().toStringAsFixed(1)} kg',
//                   ),
//                   InfoRow(
//                     label: text.t('Margin', 'Margin Urdu'),
//                     value: '${state.grossMarginPercent.toStringAsFixed(1)}%',
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             flex: 4,
//             child: SectionCard(
//               title: text.t('Recent Activity', 'Recent Activity Urdu'),
//               child: Column(
//                 children:
//                     state.productionEntries.take(4).map((entry) {
//                       return ListTile(
//                         dense: true,
//                         contentPadding: EdgeInsets.zero,
//                         leading: CircleAvatar(
//                           backgroundColor: const Color(0xFFF0DDC5),
//                           child: Icon(
//                             text.processIcon(entry.processType),
//                             color: const Color(0xFF8F4F26),
//                           ),
//                         ),
//                         title: Text(
//                           '${entry.workerName} - ${text.processLabel(entry.processType)}',
//                         ),
//                         subtitle: Text(
//                           '${formatDate(entry.date)} - ${entry.kilnLine}',
//                         ),
//                         trailing: Text('${entry.quantity}'),
//                       );
//                     }).toList(),
//               ),
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 16),
//       SectionCard(
//         title: text.t('Alerts And Suggestions', 'Alerts And Suggestions Urdu'),
//         child: Wrap(
//           spacing: 12,
//           runSpacing: 12,
//           children: [
//             _AlertPill(
//               label:
//                   'Follow up high-risk debtor: ${state.highRiskDebtors.isEmpty ? 'None' : state.highRiskDebtors.first.name}',
//             ),
//             _AlertPill(
//               label:
//                   'Gross payroll cost is ${formatRs(state.totalPayrollGross)} this cycle',
//             ),
//             _AlertPill(
//               label:
//                   'Cash still to collect from debtors: ${formatRs(state.totalReceivables)}',
//             ),
//             const _AlertPill(
//               label: 'Next good step: add backup and restore center',
//             ),
//           ],
//         ),
//       ),
//     ],
//   );
// }

// Widget buildWorkersModule({
//   required BuildContext context,
//   required AppState state,
//   required AppText text,
//   required VoidCallback refresh,
// }) {
//   return ListView(
//     children: [
//       SectionCard(
//         title: text.t('Worker Registry', 'Worker Registry Urdu'),
//         action: FilledButton.icon(
//           onPressed: () async {
//             final worker = await _showWorkerDialog(context, text: text);
//             if (worker != null) {
//               state.workers.add(worker);
//               refresh();
//             }
//           },
//           icon: const Icon(Icons.add),
//           label: const Text('Add Worker'),
//         ),
//         child: Column(
//           children: [
//             for (final worker in state.workers)
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: ListTile(
//                   tileColor: const Color(0xFFFCF8F2),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   leading: CircleAvatar(
//                     backgroundColor: const Color(0xFFF0DDC5),
//                     child: Text(worker.name.characters.first),
//                   ),
//                   title: Text('${worker.name} - ${worker.job}'),
//                   subtitle: Text(
//                     '${worker.cnic} - ${formatRs(worker.advanceBalance)}',
//                   ),
//                   trailing: Wrap(
//                     spacing: 8,
//                     children: [
//                       Text('${worker.pieceRate.toStringAsFixed(2)} Rs/brick'),
//                       _CrudActionButton(
//                         icon: Icons.edit_outlined,
//                         onTap: () async {
//                           final updated = await showWorkerDialog(
//                             context,
//                             text: text,
//                             initial: worker,
//                           );
//                           if (updated != null) {
//                             worker.name = updated.name;
//                             worker.job = updated.job;
//                             worker.cnic = updated.cnic;
//                             worker.pieceRate = updated.pieceRate;
//                             worker.active = updated.active;
//                             worker.advanceBalance = updated.advanceBalance;
//                             refresh();
//                           }
//                         },
//                       ),
//                       _CrudActionButton(
//                         icon: Icons.delete_outline,
//                         color: const Color(0xFF8B2D2D),
//                         onTap: () async {
//                           if (await _confirmDelete(
//                             context,
//                             'Delete this worker?',
//                           )) {
//                             state.workers.remove(worker);
//                             refresh();
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     ],
//   );
// }

Widget buildInventoryModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return ListView(
    children: [
      SectionCard(
        title: text.t('Inventory Ledger', 'Inventory Ledger Urdu'),
        action: FilledButton.icon(
          onPressed: () async {
            final item = await showInventoryDialog(context);
            if (item != null) {
              state.inventory.add(item);
              refresh();
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Item'),
        ),
        child: Column(
          children: [
            for (final item in state.inventory)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCF8F2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${item.category} - ${item.stock.toStringAsFixed(0)} ${item.unit}',
                          ),
                          Text(
                            'Reorder level: ${item.reorderLevel.toStringAsFixed(0)}',
                          ),
                        ],
                      ),
                    ),
                    _CrudActionButton(
                      icon: Icons.add_chart_outlined,
                      onTap: () async {
                        final qty = await showQuantityDialog(
                          context,
                          title: 'Adjust stock for ${item.name}',
                        );
                        if (qty != null) {
                          item.stock += qty;
                          refresh();
                        }
                      },
                    ),
                    _CrudActionButton(
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        final updated = await showInventoryDialog(
                          context,
                          initial: item,
                        );
                        if (updated != null) {
                          item.name = updated.name;
                          item.unit = updated.unit;
                          item.category = updated.category;
                          item.stock = updated.stock;
                          item.reorderLevel = updated.reorderLevel;
                          refresh();
                        }
                      },
                    ),
                    _CrudActionButton(
                      icon: Icons.delete_outline,
                      color: const Color(0xFF8B2D2D),
                      onTap: () async {
                        if (await confirmDelete(
                          context,
                          'Delete this inventory item?',
                        )) {
                          state.inventory.remove(item);
                          refresh();
                        }
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

Widget buildProductionModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return ListView(
    children: [
      SectionCard(
        title: text.t('Production Log', 'Production Log Urdu'),
        action: FilledButton.icon(
          onPressed: () async {
            final entry = await showProductionDialog(
              context,
              workers: state.workers,
              text: text,
            );
            if (entry != null) {
              state.productionEntries.insert(0, entry);
              _applyProductionImpact(state, entry, reverse: false);
              refresh();
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Entry'),
        ),
        child: Column(
          children: [
            for (final entry in state.productionEntries)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCF8F2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.workerName} - ${text.processLabel(entry.processType)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${formatDate(entry.date)} - ${entry.kilnLine} - Qty ${entry.quantity}',
                          ),
                          if (entry.fuelKg > 0)
                            Text(
                              'Fuel used: ${entry.fuelKg.toStringAsFixed(0)} kg',
                            ),
                        ],
                      ),
                    ),
                    _CrudActionButton(
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        final updated = await showProductionDialog(
                          context,
                          workers: state.workers,
                          text: text,
                          initial: entry,
                        );
                        if (updated != null) {
                          _applyProductionImpact(state, entry, reverse: true);
                          entry.workerName = updated.workerName;
                          entry.processType = updated.processType;
                          entry.quantity = updated.quantity;
                          entry.kilnLine = updated.kilnLine;
                          entry.fuelKg = updated.fuelKg;
                          _applyProductionImpact(state, entry, reverse: false);
                          refresh();
                        }
                      },
                    ),
                    _CrudActionButton(
                      icon: Icons.delete_outline,
                      color: const Color(0xFF8B2D2D),
                      onTap: () async {
                        if (await confirmDelete(
                          context,
                          'Delete this production entry?',
                        )) {
                          _applyProductionImpact(state, entry, reverse: true);
                          state.productionEntries.remove(entry);
                          refresh();
                        }
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

Widget buildAttendanceModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return ListView(
    children: [
      SectionCard(
        title: text.t('Today Attendance', 'Today Attendance Urdu'),
        child: Column(
          children:
              state.workers.map((worker) {
                final today = DateTime.now();
                final existing =
                    state.attendanceEntries.where((entry) {
                      return entry.workerName == worker.name &&
                          entry.date.year == today.year &&
                          entry.date.month == today.month &&
                          entry.date.day == today.day;
                    }).toList();
                final present =
                    existing.isEmpty ? true : existing.first.present;
                return SwitchListTile(
                  value: present,
                  activeColor: const Color(0xFF8F4F26),
                  title: Text(worker.name),
                  subtitle: Text(worker.job),
                  onChanged: (value) {
                    state.attendanceEntries.removeWhere((entry) {
                      return entry.workerName == worker.name &&
                          entry.date.year == today.year &&
                          entry.date.month == today.month &&
                          entry.date.day == today.day;
                    });
                    state.attendanceEntries.add(
                      AttendanceEntry(
                        date: today,
                        workerName: worker.name,
                        present: value,
                      ),
                    );
                    refresh();
                  },
                );
              }).toList(),
        ),
      ),
    ],
  );
}

Widget buildPayrollModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  final wageRows = _buildPayrollRows(state);

  return ListView(
    children: [
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          MetricCard(
            title: 'Gross Payroll',
            value: formatRs(state.totalPayrollGross),
            tone: const Color(0xFF8B2D2D),
          ),
          MetricCard(
            title: 'Loan Deductions',
            value: formatRs(state.totalPayrollDeductions),
            tone: const Color(0xFF7F5C11),
          ),
          MetricCard(
            title: 'Net Payout',
            value: formatRs(state.totalPayrollNet),
            tone: const Color(0xFF296A52),
          ),
        ],
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: text.t('Payroll Preview', 'Payroll Preview Urdu'),
        action: FilledButton.icon(
          onPressed: () async {
            final run = await showPayrollDialog(
              context,
              gross: state.totalPayrollGross,
              deductions: state.totalPayrollDeductions,
              net: state.totalPayrollNet,
            );
            if (run != null) {
              state.addPayrollRun(run);
              refresh();
            }
          },
          icon: const Icon(Icons.payments_outlined),
          label: const Text('Finalize Payroll'),
        ),
        child: Column(
          children: [
            for (final row in wageRows)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCF8F2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.worker.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text('Output: ${row.bricks} bricks'),
                          Text('Gross: ${formatRs(row.gross)}'),
                          Text('Deduction: ${formatRs(row.deduction)}'),
                        ],
                      ),
                    ),
                    Text(
                      formatRs(row.net),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF296A52),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: 'Payroll History',
        child: Column(
          children: [
            for (final run in state.payrollRuns)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text('${run.periodLabel} - ${run.status}'),
                subtitle: Text(
                  '${formatDate(run.startDate)} to ${formatDate(run.endDate)} - ${run.paymentMethod}',
                ),
                trailing: Text(formatRs(run.totalNet)),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: text.t('Worker Loan Ledger', 'Worker Loan Ledger Urdu'),
        child: Column(
          children: [
            for (final loan in state.loanEntries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text('${loan.workerName} - ${formatRs(loan.amount)}'),
                subtitle: Text('${formatDate(loan.date)} - ${loan.purpose}'),
              ),
          ],
        ),
      ),
    ],
  );
}

Widget buildSalesModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return ListView(
    children: [
      SectionCard(
        title: text.t('Sales Invoices', 'Sales Invoices Urdu'),
        action: FilledButton.icon(
          onPressed: () async {
            final invoice = await showInvoiceDialog(
              context,
              inventory:
                  state.inventory
                      .where((item) => item.category == 'Finished Goods')
                      .toList(),
            );
            if (invoice != null) {
              state.salesInvoices.insert(0, invoice);
              _applyInvoiceImpact(state, invoice, reverse: false);
              refresh();
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Invoice'),
        ),
        child: Column(
          children: [
            for (final invoice in state.salesInvoices)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCF8F2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invoice.customer,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${invoice.itemName} - ${invoice.quantity.toStringAsFixed(0)} @ ${invoice.unitPrice.toStringAsFixed(1)}',
                          ),
                          Text(
                            'Paid: ${formatRs(invoice.paidAmount)} - Pending: ${formatRs(invoice.pending)}',
                          ),
                          Text('Vehicle: ${invoice.vehicle}'),
                        ],
                      ),
                    ),
                    _CrudActionButton(
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        final updated = await showInvoiceDialog(
                          context,
                          inventory:
                              state.inventory
                                  .where(
                                    (item) => item.category == 'Finished Goods',
                                  )
                                  .toList(),
                          initial: invoice,
                        );
                        if (updated != null) {
                          _applyInvoiceImpact(state, invoice, reverse: true);
                          invoice.customer = updated.customer;
                          invoice.itemName = updated.itemName;
                          invoice.quantity = updated.quantity;
                          invoice.unitPrice = updated.unitPrice;
                          invoice.paidAmount = updated.paidAmount;
                          invoice.vehicle = updated.vehicle;
                          _applyInvoiceImpact(state, invoice, reverse: false);
                          refresh();
                        }
                      },
                    ),
                    _CrudActionButton(
                      icon: Icons.delete_outline,
                      color: const Color(0xFF8B2D2D),
                      onTap: () async {
                        if (await confirmDelete(
                          context,
                          'Delete this sales invoice?',
                        )) {
                          _applyInvoiceImpact(state, invoice, reverse: true);
                          state.salesInvoices.remove(invoice);
                          refresh();
                        }
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: text.t('Debtor Profiles', 'Debtor Profiles Urdu'),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children:
              state.debtors.map((debtor) {
                final usage =
                    debtor.creditLimit == 0
                        ? 0.0
                        : debtor.outstandingBalance / debtor.creditLimit;
                return Container(
                  width: 280,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF8F2),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE7D8C7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        debtor.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text('${debtor.city} - ${debtor.contact}'),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: usage.clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: const Color(0xFFEBDCCB),
                        color:
                            debtor.riskLevel == 'High'
                                ? const Color(0xFF8B2D2D)
                                : debtor.riskLevel == 'Medium'
                                ? const Color(0xFF7F5C11)
                                : const Color(0xFF296A52),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Outstanding: ${formatRs(debtor.outstandingBalance)}',
                      ),
                      Text('Credit limit: ${formatRs(debtor.creditLimit)}'),
                      Text('Overdue: ${debtor.overdueDays} days'),
                      Text('Risk: ${debtor.riskLevel}'),
                    ],
                  ),
                );
              }).toList(),
        ),
      ),
    ],
  );
}

Widget buildFinanceModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
}) {
  final purchases = state.totalPurchasesValue;
  final sales = state.totalSalesValue;
  final loanExposure = state.totalWorkerLoanExposure;
  final grossPayroll = state.totalPayrollGross;
  final netPayroll = state.totalPayrollNet;
  final operatingProfit = state.estimatedOperatingProfit;
  final cashPosition = state.estimatedCashPosition;

  return ListView(
    children: [
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          MetricCard(
            title: text.t('Total Sales', 'Total Sales Urdu'),
            value: formatRs(sales),
            tone: const Color(0xFF296A52),
          ),
          MetricCard(
            title: text.t('Total Purchases', 'Total Purchases Urdu'),
            value: formatRs(purchases),
            tone: const Color(0xFF8F4F26),
          ),
          MetricCard(
            title: text.t('Projected Profit', 'Projected Profit Urdu'),
            value: formatRs(operatingProfit),
            tone: const Color(0xFF7F5C11),
          ),
          MetricCard(
            title: text.t('Advance Exposure', 'Advance Exposure Urdu'),
            value: formatRs(loanExposure),
            tone: const Color(0xFF8B2D2D),
          ),
          MetricCard(
            title: text.t('Cash Position', 'Cash Position Urdu'),
            value: formatRs(cashPosition),
            tone:
                cashPosition >= 0
                    ? const Color(0xFF296A52)
                    : const Color(0xFF8B2D2D),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SectionCard(
              title: text.t('Profit Breakdown', 'Profit Breakdown Urdu'),
              child: Column(
                children: [
                  InfoRow(label: 'Revenue', value: formatRs(sales)),
                  InfoRow(label: 'Purchases', value: formatRs(purchases)),
                  InfoRow(
                    label: 'Gross payroll expense',
                    value: formatRs(grossPayroll),
                  ),
                  InfoRow(
                    label: 'Payroll cash payout',
                    value: formatRs(netPayroll),
                  ),
                  InfoRow(
                    label: 'Receivables outstanding',
                    value: formatRs(state.totalReceivables),
                  ),
                  InfoRow(
                    label: 'Estimated fuel cost',
                    value: formatRs(state.fuelCostEstimate),
                  ),
                  InfoRow(
                    label: 'Operating margin',
                    value: '${state.grossMarginPercent.toStringAsFixed(1)}%',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SectionCard(
              title: text.t(
                'Finance Attention Points',
                'Finance Attention Points Urdu',
              ),
              child: Column(
                children: [
                  _ActionRow(
                    label: 'Collections',
                    detail:
                        '${state.highRiskDebtors.length} debtors need follow-up this week',
                    tone: const Color(0xFF7F5C11),
                  ),
                  _ActionRow(
                    label: 'Profit quality',
                    detail:
                        'Profit is based on sales, purchases, and gross payroll',
                    tone: const Color(0xFF296A52),
                  ),
                  _ActionRow(
                    label: 'What is missing',
                    detail:
                        'Transport, maintenance, utilities, and tax are not modeled yet',
                    tone: const Color(0xFF8F4F26),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      SectionCard(
        title: text.t('Purchase Ledger', 'Purchase Ledger Urdu'),
        child: Column(
          children: [
            for (final purchase in state.purchaseEntries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text('${purchase.supplier} - ${purchase.itemName}'),
                subtitle: Text(
                  '${formatDate(purchase.date)} - ${purchase.quantity.toStringAsFixed(0)} @ ${purchase.unitCost.toStringAsFixed(0)}',
                ),
                trailing: Text(formatRs(purchase.total)),
              ),
          ],
        ),
      ),
    ],
  );
}

Widget buildReportsModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
}) {
  ReportRange selectedRange = ReportRange.daily;

  return StatefulBuilder(
    builder: (context, setLocalState) {
      final production = state.productionForRange(selectedRange);
      final sales = state.salesForRange(selectedRange);
      final collections = state.collectionsForRange(selectedRange);
      final purchases = state.purchasesForRange(selectedRange);
      final presentWorkers = state.presentWorkersForRange(selectedRange);
      final payroll = state.grossPayrollForRange(selectedRange);
      final filteredSales = state.filteredSalesInvoices(selectedRange);
      final filteredProduction = state.filteredProductionEntries(selectedRange);

      return ListView(
        children: [
          SectionCard(
            title: 'Reports',
            action: SegmentedButton<ReportRange>(
              segments: const [
                ButtonSegment(value: ReportRange.daily, label: Text('Daily')),
                ButtonSegment(value: ReportRange.weekly, label: Text('Weekly')),
                ButtonSegment(
                  value: ReportRange.monthly,
                  label: Text('Monthly'),
                ),
                ButtonSegment(value: ReportRange.yearly, label: Text('Yearly')),
              ],
              selected: {selectedRange},
              onSelectionChanged: (selection) {
                setLocalState(() {
                  selectedRange = selection.first;
                });
              },
            ),
            child: Column(
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    MetricCard(
                      title: '${state.rangeLabel(selectedRange)} Production',
                      value: '$production bricks',
                      tone: const Color(0xFF8F4F26),
                    ),
                    MetricCard(
                      title: '${state.rangeLabel(selectedRange)} Sales',
                      value: formatRs(sales),
                      tone: const Color(0xFF296A52),
                    ),
                    MetricCard(
                      title: '${state.rangeLabel(selectedRange)} Collections',
                      value: formatRs(collections),
                      tone: const Color(0xFF1E6A43),
                    ),
                    MetricCard(
                      title: '${state.rangeLabel(selectedRange)} Purchases',
                      value: formatRs(purchases),
                      tone: const Color(0xFF7F5C11),
                    ),
                    MetricCard(
                      title: '${state.rangeLabel(selectedRange)} Payroll',
                      value: formatRs(payroll),
                      tone: const Color(0xFF8B2D2D),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ReportCard(
                        title: 'Operations Summary',
                        lines: [
                          'Present workers: $presentWorkers',
                          'Production entries: ${filteredProduction.length}',
                          'Sales invoices: ${filteredSales.length}',
                          'Estimated profit: ${formatRs(sales - purchases - payroll)}',
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ReportCard(
                        title: 'Production By Worker',
                        lines:
                            state.workers.map((worker) {
                              final qty = filteredProduction
                                  .where(
                                    (entry) => entry.workerName == worker.name,
                                  )
                                  .fold<int>(
                                    0,
                                    (sum, entry) => sum + entry.quantity,
                                  );
                              return '${worker.name}: $qty bricks';
                            }).toList(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ReportCard(
                        title: 'Sales By Customer',
                        lines:
                            filteredSales.isEmpty
                                ? ['No invoices in this range']
                                : filteredSales.map((invoice) {
                                  return '${invoice.customer}: ${formatRs(invoice.total)}';
                                }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ReportCard(
                  title: 'Inventory Alerts',
                  lines:
                      state.inventory
                          .where((item) => item.stock <= item.reorderLevel)
                          .map((item) {
                            return '${item.name}: ${item.stock.toStringAsFixed(0)} ${item.unit}';
                          })
                          .toList()
                        ..addAll(
                          state.inventory
                                  .where(
                                    (item) => item.stock <= item.reorderLevel,
                                  )
                                  .isEmpty
                              ? ['No low-stock alerts']
                              : [],
                        ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _PayrollRow {
  const _PayrollRow({
    required this.worker,
    required this.bricks,
    required this.gross,
    required this.deduction,
    required this.net,
  });

  final WorkerProfile worker;
  final int bricks;
  final double gross;
  final double deduction;
  final double net;
}

List<_PayrollRow> _buildPayrollRows(AppState state) {
  return state.workers.map((worker) {
    final totalBricks = state.productionForWorker(worker.name);
    final gross = totalBricks * worker.pieceRate;
    final deduction =
        worker.advanceBalance > gross * 0.3
            ? gross * 0.3
            : worker.advanceBalance;
    final net = gross - deduction;
    return _PayrollRow(
      worker: worker,
      bricks: totalBricks,
      gross: gross,
      deduction: deduction,
      net: net,
    );
  }).toList();
}

void _applyProductionImpact(
  AppState state,
  ProductionEntry entry, {
  required bool reverse,
}) {
  final sign = reverse ? 1.0 : -1.0;
  if (entry.processType == ProcessType.firing) {
    state.adjustStock('Coal', sign * entry.fuelKg);
  }
  if (entry.processType == ProcessType.nikasi) {
    state.adjustStock('First Quality Brick', sign * entry.quantity * 0.8);
    state.adjustStock('Second Quality Brick', sign * entry.quantity * 0.2);
  }
}

void _applyInvoiceImpact(
  AppState state,
  SalesInvoice invoice, {
  required bool reverse,
}) {
  final stockDelta = reverse ? invoice.quantity : -invoice.quantity;
  state.adjustStock(invoice.itemName, stockDelta);
  final pendingDelta = reverse ? -invoice.pending : invoice.pending;
  final existing =
      state.debtors.where((item) => item.name == invoice.customer).toList();
  if (existing.isEmpty && pendingDelta > 0) {
    state.debtors.add(
      DebtorProfile(
        name: invoice.customer,
        contact: 'Not added',
        city: 'Unknown',
        creditLimit: invoice.total * 2,
        outstandingBalance: pendingDelta,
        overdueDays: 0,
        riskLevel: 'New',
      ),
    );
    return;
  }
  if (existing.isNotEmpty) {
    existing.first.outstandingBalance += pendingDelta;
    if (existing.first.outstandingBalance < 0) {
      existing.first.outstandingBalance = 0;
    }
  }
}

Future<bool> confirmDelete(BuildContext context, String message) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Confirm'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

Future<double?> showQuantityDialog(
  BuildContext context, {
  required String title,
}) async {
  final controller = TextEditingController(text: '100');
  return showDialog<double>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Quantity adjustment',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(
                context,
              ).pop(double.tryParse(controller.text.trim()));
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}

Future<InventoryItem?> showInventoryDialog(
  BuildContext context, {
  InventoryItem? initial,
}) async {
  final name = TextEditingController(text: initial?.name ?? '');
  final unit = TextEditingController(text: initial?.unit ?? 'pieces');
  final category = TextEditingController(
    text: initial?.category ?? 'Raw Material',
  );
  final stock = TextEditingController(
    text: (initial?.stock ?? 0).toStringAsFixed(0),
  );
  final reorder = TextEditingController(
    text: (initial?.reorderLevel ?? 0).toStringAsFixed(0),
  );

  return showDialog<InventoryItem>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(
          initial == null ? 'Add Inventory Item' : 'Edit Inventory Item',
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: unit,
                decoration: const InputDecoration(
                  labelText: 'Unit',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reorder,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Reorder level',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop(
                InventoryItem(
                  name: name.text.trim(),
                  unit: unit.text.trim(),
                  category: category.text.trim(),
                  stock: double.tryParse(stock.text.trim()) ?? 0,
                  reorderLevel: double.tryParse(reorder.text.trim()) ?? 0,
                ),
              );
            },
            child: Text(initial == null ? 'Add' : 'Update'),
          ),
        ],
      );
    },
  );
}

Future<ProductionEntry?> showProductionDialog(
  BuildContext context, {
  required List<WorkerProfile> workers,
  required AppText text,
  ProductionEntry? initial,
}) async {
  var selectedWorker = initial?.workerName ?? workers.first.name;
  var selectedProcess = initial?.processType ?? ProcessType.pathai;
  final quantity = TextEditingController(text: '${initial?.quantity ?? 1000}');
  final kiln = TextEditingController(text: initial?.kilnLine ?? 'Line 1');
  final fuel = TextEditingController(
    text: (initial?.fuelKg ?? 0).toStringAsFixed(0),
  );

  return showDialog<ProductionEntry>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setLocalState) {
          return AlertDialog(
            title: Text(
              initial == null
                  ? 'Add Production Entry'
                  : 'Edit Production Entry',
            ),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedWorker,
                    decoration: const InputDecoration(
                      labelText: 'Worker',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        workers
                            .map(
                              (worker) => DropdownMenuItem(
                                value: worker.name,
                                child: Text(worker.name),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setLocalState(() {
                          selectedWorker = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ProcessType>(
                    value: selectedProcess,
                    decoration: const InputDecoration(
                      labelText: 'Process',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        ProcessType.values
                            .map(
                              (process) => DropdownMenuItem(
                                value: process,
                                child: Text(text.processLabel(process)),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setLocalState(() {
                          selectedProcess = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: kiln,
                    decoration: const InputDecoration(
                      labelText: 'Kiln line',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: fuel,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Fuel kg',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    ProductionEntry(
                      date: initial?.date ?? DateTime.now(),
                      workerName: selectedWorker,
                      processType: selectedProcess,
                      quantity: int.tryParse(quantity.text.trim()) ?? 0,
                      kilnLine: kiln.text.trim(),
                      fuelKg: double.tryParse(fuel.text.trim()) ?? 0,
                    ),
                  );
                },
                child: Text(initial == null ? 'Add' : 'Update'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<SalesInvoice?> showInvoiceDialog(
  BuildContext context, {
  required List<InventoryItem> inventory,
  SalesInvoice? initial,
}) async {
  final customer = TextEditingController(text: initial?.customer ?? '');
  var itemName = initial?.itemName ?? inventory.first.name;
  final quantity = TextEditingController(
    text: (initial?.quantity ?? 1000).toStringAsFixed(0),
  );
  final rate = TextEditingController(
    text: (initial?.unitPrice ?? 15).toStringAsFixed(1),
  );
  final paid = TextEditingController(
    text: (initial?.paidAmount ?? 0).toStringAsFixed(0),
  );
  final vehicle = TextEditingController(text: initial?.vehicle ?? 'LEA-0001');

  return showDialog<SalesInvoice>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setLocalState) {
          return AlertDialog(
            title: Text(
              initial == null ? 'Add Sales Invoice' : 'Edit Sales Invoice',
            ),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: customer,
                    decoration: const InputDecoration(
                      labelText: 'Customer',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: itemName,
                    decoration: const InputDecoration(
                      labelText: 'Brick grade',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        inventory
                            .map(
                              (item) => DropdownMenuItem(
                                value: item.name,
                                child: Text(item.name),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setLocalState(() {
                          itemName = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: rate,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Rate',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: paid,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Paid amount',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: vehicle,
                    decoration: const InputDecoration(
                      labelText: 'Vehicle',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    SalesInvoice(
                      date: initial?.date ?? DateTime.now(),
                      customer: customer.text.trim(),
                      itemName: itemName,
                      quantity: double.tryParse(quantity.text.trim()) ?? 0,
                      unitPrice: double.tryParse(rate.text.trim()) ?? 0,
                      paidAmount: double.tryParse(paid.text.trim()) ?? 0,
                      vehicle: vehicle.text.trim(),
                    ),
                  );
                },
                child: Text(initial == null ? 'Add' : 'Update'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<PayrollRun?> showPayrollDialog(
  BuildContext context, {
  required double gross,
  required double deductions,
  required double net,
}) async {
  final label = TextEditingController(text: 'Current Payroll Run');
  final method = TextEditingController(text: 'Cash');

  return showDialog<PayrollRun>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Finalize Payroll'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: label,
                decoration: const InputDecoration(
                  labelText: 'Period label',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: method,
                decoration: const InputDecoration(
                  labelText: 'Payment method',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Gross: ${formatRs(gross)}'),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Deductions: ${formatRs(deductions)}'),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Net payout: ${formatRs(net)}'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final now = DateTime.now();
              Navigator.of(context).pop(
                PayrollRun(
                  periodLabel: label.text.trim(),
                  startDate: now.subtract(const Duration(days: 6)),
                  endDate: now,
                  paymentDate: now,
                  paymentMethod: method.text.trim(),
                  totalGross: gross,
                  totalDeductions: deductions,
                  totalNet: net,
                  status: 'Paid',
                ),
              );
            },
            child: const Text('Finalize'),
          ),
        ],
      );
    },
  );
}

class _AlertPill extends StatelessWidget {
  const _AlertPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE7D8C7)),
      ),
      child: Text(label),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    required this.detail,
    required this.tone,
  });

  final String label;
  final String detail;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: tone,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(detail),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CrudActionButton extends StatelessWidget {
  const _CrudActionButton({
    required this.icon,
    required this.onTap,
    this.color = const Color(0xFF4B2E1F),
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, color: color),
      tooltip: 'Action',
    );
  }
}
