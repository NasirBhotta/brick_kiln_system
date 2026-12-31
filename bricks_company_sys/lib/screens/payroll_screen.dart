import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

Widget buildPayrollModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return _PayrollView(state: state, refresh: refresh);
}

class _PayrollView extends StatefulWidget {
  const _PayrollView({
    required this.state,
    required this.refresh,
  });

  final AppState state;
  final VoidCallback refresh;

  @override
  State<_PayrollView> createState() => _PayrollViewState();
}

class _PayrollViewState extends State<_PayrollView> {
  String _search = '';
  _PayrollFilter _filter = _PayrollFilter.all;

  AppState get state => widget.state;

  List<_PayrollRow> get _rows {
    return _buildPayrollRows(state).where((row) {
        final query = _search.toLowerCase();
        final matchesSearch =
            query.isEmpty ||
            row.worker.name.toLowerCase().contains(query) ||
            row.worker.job.toLowerCase().contains(query);
        final matchesFilter = switch (_filter) {
          _PayrollFilter.all => true,
          _PayrollFilter.withDeduction => row.deduction > 0,
          _PayrollFilter.highNet => row.net >= 10000,
          _PayrollFilter.active => row.worker.active,
        };
        return matchesSearch && matchesFilter;
      }).toList()
      ..sort((a, b) => b.net.compareTo(a.net));
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;

    return ListView(
      children: [
        _PayrollKpiStrip(state: state),
        const SizedBox(height: 16),
        _PayrollToolbar(
          search: _search,
          filter: _filter,
          onSearchChanged: (value) => setState(() => _search = value),
          onFilterChanged: (value) => setState(() => _filter = value),
          onFinalize: () async {
            final run = await showPayrollDialog(
              context,
              gross: state.totalPayrollGross,
              deductions: state.totalPayrollDeductions,
              net: state.totalPayrollNet,
            );
            if (run != null) {
              state.addPayrollRun(run);
              widget.refresh();
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 16),
        _PayrollInsights(state: state),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          _EmptyPayroll(filter: _filter, search: _search)
        else
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PayrollCard(row: row),
            ),
          ),
        const SizedBox(height: 16),
        _PayrollHistoryCard(state: state),
        const SizedBox(height: 16),
        _LoanLedgerCard(state: state),
        const SizedBox(height: 24),
      ],
    );
  }
}

enum _PayrollFilter { all, withDeduction, highNet, active }

class _PayrollKpiStrip extends StatelessWidget {
  const _PayrollKpiStrip({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final rows = _buildPayrollRows(state);
    final withDeductions = rows.where((row) => row.deduction > 0).length;
    final avgNet =
        rows.isEmpty ? 0.0 : rows.fold<double>(0, (sum, row) => sum + row.net) / rows.length;

    return Row(
      children: [
        Expanded(
          child: _PayKpiCard(
            label: 'Gross Payroll',
            value: formatRs(state.totalPayrollGross),
            sub: '${rows.length} workers in preview',
            accent: C.brown700,
            icon: Icons.payments_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PayKpiCard(
            label: 'Deductions',
            value: formatRs(state.totalPayrollDeductions),
            sub: '$withDeductions workers affected',
            accent: state.totalPayrollDeductions > 0 ? C.warnMid : C.safeMid,
            icon: Icons.remove_circle_outline,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PayKpiCard(
            label: 'Net Payout',
            value: formatRs(state.totalPayrollNet),
            sub: 'cash to disburse',
            accent: C.safeMid,
            icon: Icons.account_balance_wallet_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PayKpiCard(
            label: 'Avg Net',
            value: formatRs(avgNet),
            sub: 'per worker',
            accent: C.infoMid,
            icon: Icons.stacked_line_chart_outlined,
          ),
        ),
      ],
    );
  }
}

class _PayKpiCard extends StatelessWidget {
  const _PayKpiCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String value;
  final String sub;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withOpacity(.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF888780)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PayrollToolbar extends StatelessWidget {
  const _PayrollToolbar({
    required this.search,
    required this.filter,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onFinalize,
  });

  final String search;
  final _PayrollFilter filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<_PayrollFilter> onFilterChanged;
  final VoidCallback onFinalize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 44,
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by worker or job...',
                prefixIcon: const Icon(Icons.search, size: 18),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE7D8C7)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE7D8C7)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _PayrollFilter.values.map((entry) {
                final selected = filter == entry;
                final label = switch (entry) {
                  _PayrollFilter.all => 'All',
                  _PayrollFilter.withDeduction => 'With Deduction',
                  _PayrollFilter.highNet => 'High Net',
                  _PayrollFilter.active => 'Active',
                };
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => onFilterChanged(entry),
                    selectedColor: C.brown700.withOpacity(.15),
                    checkmarkColor: C.brown700,
                    labelStyle: TextStyle(
                      color: selected ? C.brown700 : const Color(0xFF888780),
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: selected
                          ? C.brown700.withOpacity(.4)
                          : const Color(0xFFE7D8C7),
                    ),
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: onFinalize,
          style: FilledButton.styleFrom(
            backgroundColor: C.brown700,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.receipt_long_outlined, size: 18),
          label: const Text('Finalize Payroll'),
        ),
      ],
    );
  }
}

class _PayrollInsights extends StatelessWidget {
  const _PayrollInsights({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final rows = _buildPayrollRows(state);
    final highestNet =
        rows.isEmpty ? null : rows.reduce((a, b) => a.net >= b.net ? a : b);
    final highestDeduction =
        rows.isEmpty ? null : rows.reduce((a, b) => a.deduction >= b.deduction ? a : b);

    return Row(
      children: [
        Expanded(
          child: _PayrollInsightCard(
            title: 'Highest Net',
            detail: highestNet == null
                ? 'No payroll rows available'
                : '${highestNet.worker.name} at ${formatRs(highestNet.net)}',
            tone: C.safeMid,
            icon: Icons.emoji_events_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PayrollInsightCard(
            title: 'Largest Deduction',
            detail: highestDeduction == null || highestDeduction.deduction == 0
                ? 'No deductions applied'
                : '${highestDeduction.worker.name} with ${formatRs(highestDeduction.deduction)}',
            tone: C.warnMid,
            icon: Icons.content_cut_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PayrollInsightCard(
            title: 'Advance Exposure',
            detail: '${formatRs(state.totalWorkerLoanExposure)} still outstanding',
            tone: C.infoMid,
            icon: Icons.account_balance_wallet_outlined,
          ),
        ),
      ],
    );
  }
}

class _PayrollInsightCard extends StatelessWidget {
  const _PayrollInsightCard({
    required this.title,
    required this.detail,
    required this.tone,
    required this.icon,
  });

  final String title;
  final String detail;
  final Color tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7D8C7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tone.withOpacity(.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: tone, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2C2C2A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF888780)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PayrollCard extends StatelessWidget {
  const _PayrollCard({required this.row});

  final _PayrollRow row;

  @override
  Widget build(BuildContext context) {
    final deductionFraction =
        row.gross == 0 ? 0.0 : (row.deduction / row.gross).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7D8C7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: row.worker.active ? C.safeBg : const Color(0xFFF1EFE8),
            child: Text(
              row.worker.name.characters.first,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: row.worker.active ? C.safe : const Color(0xFF888780),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.worker.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2C2C2A),
                        ),
                      ),
                    ),
                    _PayrollPill(
                      label: row.worker.active ? 'Active' : 'Inactive',
                      color: row.worker.active ? C.safe : const Color(0xFF888780),
                      bg: row.worker.active ? C.safeBg : const Color(0xFFF1EFE8),
                      border: row.worker.active ? C.safeBdr : const Color(0xFFDDDDDD),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  row.worker.job,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF888780)),
                ),
                Text(
                  '${row.bricks} bricks at Rs. ${row.worker.pieceRate.toStringAsFixed(2)}/brick',
                  style: const TextStyle(fontSize: 11, color: Color(0xFFB4B2A9)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DEDUCTION IMPACT',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: deductionFraction,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFF3E1C5),
                    valueColor: AlwaysStoppedAnimation(
                      row.deduction == 0 ? C.safeMid : C.warnMid,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  row.deduction == 0
                      ? 'No deduction applied'
                      : '${formatRs(row.deduction)} deducted from gross',
                  style: TextStyle(
                    fontSize: 11,
                    color: row.deduction == 0 ? C.safeMid : C.warnMid,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PAYOUT',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatRs(row.net),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: C.safeMid,
                  ),
                ),
                Text(
                  'Gross ${formatRs(row.gross)}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF888780)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PayrollPill extends StatelessWidget {
  const _PayrollPill({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color),
      ),
    );
  }
}

class _PayrollHistoryCard extends StatelessWidget {
  const _PayrollHistoryCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7D8C7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payroll History',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          if (state.payrollRuns.isEmpty)
            const Text(
              'No payroll runs finalized yet',
              style: TextStyle(color: Color(0xFF888780)),
            )
          else
            ...state.payrollRuns.map(
              (run) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: C.infoBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.receipt_long_outlined, color: C.info),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${run.periodLabel} • ${run.status}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${formatDate(run.startDate)} to ${formatDate(run.endDate)} • ${run.paymentMethod}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF888780),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatRs(run.totalNet),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: C.safeMid,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LoanLedgerCard extends StatelessWidget {
  const _LoanLedgerCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7D8C7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Worker Loan Ledger',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...state.loanEntries.map(
            (loan) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: C.warnBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: C.warnMid,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${loan.workerName} • ${formatRs(loan.amount)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${formatDate(loan.date)} • ${loan.purpose}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF888780),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPayroll extends StatelessWidget {
  const _EmptyPayroll({required this.filter, required this.search});

  final _PayrollFilter filter;
  final String search;

  @override
  Widget build(BuildContext context) {
    final message = search.isNotEmpty
        ? 'No payroll rows match "$search"'
        : switch (filter) {
            _PayrollFilter.all => 'No payroll rows available',
            _PayrollFilter.withDeduction => 'No workers have deductions right now',
            _PayrollFilter.highNet => 'No workers in the high-net band',
            _PayrollFilter.active => 'No active workers found',
          };

    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7D8C7)),
      ),
      child: Column(
        children: [
          Icon(Icons.payments_outlined, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(color: Color(0xFF888780), fontSize: 14),
          ),
        ],
      ),
    );
  }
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
        worker.advanceBalance > gross * 0.3 ? gross * 0.3 : worker.advanceBalance;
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
