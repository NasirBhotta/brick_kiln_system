import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

Widget buildFinanceModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
}) {
  return _FinanceView(state: state);
}

class _FinanceView extends StatelessWidget {
  const _FinanceView({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _FinanceKpiStrip(state: state),
        const SizedBox(height: 16),
        _FinanceAttentionRow(state: state),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _ProfitBreakdownCard(state: state)),
            const SizedBox(width: 14),
            Expanded(child: _OperationalFinanceCard(state: state)),
          ],
        ),
        const SizedBox(height: 16),
        _PurchaseLedgerCard(state: state),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _FinanceKpiStrip extends StatelessWidget {
  const _FinanceKpiStrip({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FinKpiCard(
            label: 'Total Sales',
            value: formatRs(state.totalSalesValue),
            sub: 'all billed invoices',
            accent: C.safeMid,
            icon: Icons.trending_up_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _FinKpiCard(
            label: 'Total Purchases',
            value: formatRs(state.totalPurchasesValue),
            sub: 'supplier spend recorded',
            accent: C.brown700,
            icon: Icons.shopping_cart_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _FinKpiCard(
            label: 'Projected Profit',
            value: formatRs(state.estimatedOperatingProfit),
            sub: 'sales - purchases - payroll',
            accent: state.estimatedOperatingProfit >= 0 ? C.warnMid : C.danger,
            icon: Icons.account_balance_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _FinKpiCard(
            label: 'Cash Position',
            value: formatRs(state.estimatedCashPosition),
            sub: 'after purchases and payroll',
            accent: state.estimatedCashPosition >= 0 ? C.safeMid : C.danger,
            icon: Icons.payments_outlined,
          ),
        ),
      ],
    );
  }
}

class _FinKpiCard extends StatelessWidget {
  const _FinKpiCard({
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

class _FinanceAttentionRow extends StatelessWidget {
  const _FinanceAttentionRow({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AttentionCard(
            title: 'Collection Pressure',
            detail: '${formatRs(state.totalReceivables)} still open from customers',
            tone: C.warnMid,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _AttentionCard(
            title: 'Labor Cost',
            detail: '${formatRs(state.totalPayrollGross)} earned in current cycle',
            tone: C.danger,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _AttentionCard(
            title: 'Fuel Estimate',
            detail: '${formatRs(state.fuelCostEstimate)} burned so far',
            tone: C.brown700,
          ),
        ),
      ],
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.title,
    required this.detail,
    required this.tone,
  });

  final String title;
  final String detail;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tone.withOpacity(.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tone.withOpacity(.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: tone)),
          const SizedBox(height: 6),
          Text(detail, style: const TextStyle(color: Color(0xFF5F5E5A))),
        ],
      ),
    );
  }
}

class _ProfitBreakdownCard extends StatelessWidget {
  const _ProfitBreakdownCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final margin = state.grossMarginPercent.clamp(0.0, 100.0) / 100.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profit Breakdown',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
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
                        valueColor: AlwaysStoppedAnimation(
                          state.estimatedOperatingProfit >= 0 ? C.safeMid : C.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '${state.grossMarginPercent.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: state.estimatedOperatingProfit >= 0 ? C.safeMid : C.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _FinanceLine(label: 'Revenue', value: formatRs(state.totalSalesValue)),
          _FinanceLine(label: 'Purchases', value: formatRs(state.totalPurchasesValue)),
          _FinanceLine(label: 'Gross payroll', value: formatRs(state.totalPayrollGross)),
          _FinanceLine(label: 'Net payout', value: formatRs(state.totalPayrollNet)),
          _FinanceLine(label: 'Receivables', value: formatRs(state.totalReceivables)),
          _FinanceLine(label: 'Fuel cost est.', value: formatRs(state.fuelCostEstimate)),
        ],
      ),
    );
  }
}

class _FinanceLine extends StatelessWidget {
  const _FinanceLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _OperationalFinanceCard extends StatelessWidget {
  const _OperationalFinanceCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Finance Attention Points',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _AttentionCard(
            title: 'Collections',
            detail: '${state.highRiskDebtors.length} debtors need follow-up this week',
            tone: C.warnMid,
          ),
          const SizedBox(height: 12),
          _AttentionCard(
            title: 'Profit Quality',
            detail: 'Profit is based on sales, purchases, and gross payroll',
            tone: C.safeMid,
          ),
          const SizedBox(height: 12),
          _AttentionCard(
            title: 'What Is Missing',
            detail: 'Transport, maintenance, utilities, and tax are not modeled yet',
            tone: C.brown700,
          ),
          const SizedBox(height: 12),
          _AttentionCard(
            title: 'Operational Snapshot',
            detail:
                'Coal ${state.itemStock('Coal').toStringAsFixed(0)} kg • First quality ${state.itemStock('First Quality Brick').toStringAsFixed(0)} • Avg fuel ${state.averageFuelPerFiring().toStringAsFixed(1)} kg',
            tone: C.infoMid,
          ),
        ],
      ),
    );
  }
}

class _PurchaseLedgerCard extends StatelessWidget {
  const _PurchaseLedgerCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Purchase Ledger',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...state.purchaseEntries.map(
            (purchase) => Padding(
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
                    child: const Icon(Icons.local_shipping_outlined, color: C.info),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${purchase.supplier} • ${purchase.itemName}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${formatDate(purchase.date)} • ${purchase.quantity.toStringAsFixed(0)} @ ${purchase.unitCost.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF888780),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatRs(purchase.total),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: C.brown700,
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
