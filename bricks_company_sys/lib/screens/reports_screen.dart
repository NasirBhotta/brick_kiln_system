import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/models/enums.dart';
import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

Widget buildReportsModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
}) {
  return _ReportsView(state: state);
}

class _ReportsView extends StatefulWidget {
  const _ReportsView({required this.state});

  final AppState state;

  @override
  State<_ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<_ReportsView> {
  ReportRange _selectedRange = ReportRange.daily;

  AppState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    final production = state.productionForRange(_selectedRange);
    final sales = state.salesForRange(_selectedRange);
    final collections = state.collectionsForRange(_selectedRange);
    final purchases = state.purchasesForRange(_selectedRange);
    final presentWorkers = state.presentWorkersForRange(_selectedRange);
    final payroll = state.grossPayrollForRange(_selectedRange);
    final filteredSales = state.filteredSalesInvoices(_selectedRange);
    final filteredProduction = state.filteredProductionEntries(_selectedRange);
    final filteredPurchases = state.filteredPurchaseEntries(_selectedRange);
    final estimatedProfit = sales - purchases - payroll;

    return ListView(
      children: [
        _ReportsHeader(
          selectedRange: _selectedRange,
          onChanged: (range) => setState(() => _selectedRange = range),
          state: state,
        ),
        const SizedBox(height: 16),
        _ReportsKpiStrip(
          production: production,
          sales: sales,
          collections: collections,
          purchases: purchases,
          payroll: payroll,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ReportPanel(
                title: 'Operations Summary',
                lines: [
                  'Present workers: $presentWorkers',
                  'Production entries: ${filteredProduction.length}',
                  'Sales invoices: ${filteredSales.length}',
                  'Purchase entries: ${filteredPurchases.length}',
                  'Estimated profit: ${formatRs(estimatedProfit)}',
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ReportPanel(
                title: 'Production By Worker',
                lines: state.workers.map((worker) {
                  final qty = filteredProduction
                      .where((entry) => entry.workerName == worker.name)
                      .fold<int>(0, (sum, entry) => sum + entry.quantity);
                  return '${worker.name}: $qty bricks';
                }).toList(),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ReportPanel(
                title: 'Sales By Customer',
                lines: filteredSales.isEmpty
                    ? ['No invoices in this range']
                    : filteredSales
                        .map((invoice) => '${invoice.customer}: ${formatRs(invoice.total)}')
                        .toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ReportPanel(
                title: 'Inventory Alerts',
                lines: _inventoryAlerts(state),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ReportPanel(
                title: 'Purchases By Supplier',
                lines: _purchaseBreakdown(filteredPurchases),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ReportPanel(
                title: 'Collection Snapshot',
                lines: [
                  'Billed sales: ${formatRs(sales)}',
                  'Collected cash: ${formatRs(collections)}',
                  'Open balance: ${formatRs((sales - collections) < 0 ? 0 : (sales - collections))}',
                  if (sales > 0)
                    'Collection rate: ${((collections / sales) * 100).toStringAsFixed(1)}%',
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  List<String> _inventoryAlerts(AppState state) {
    final alerts = state.inventory
        .where((item) => item.stock <= item.reorderLevel)
        .map((item) => '${item.name}: ${item.stock.toStringAsFixed(0)} ${item.unit}')
        .toList();
    return alerts.isEmpty ? ['No low-stock alerts'] : alerts;
  }

  List<String> _purchaseBreakdown(List<PurchaseEntry> purchases) {
    if (purchases.isEmpty) {
      return ['No purchases in this range'];
    }
    final totals = <String, double>{};
    for (final purchase in purchases) {
      totals.update(purchase.supplier, (value) => value + purchase.total, ifAbsent: () => purchase.total);
    }
    return totals.entries
        .map((entry) => '${entry.key}: ${formatRs(entry.value)}')
        .toList();
  }
}

class _ReportsHeader extends StatelessWidget {
  const _ReportsHeader({
    required this.selectedRange,
    required this.onChanged,
    required this.state,
  });

  final ReportRange selectedRange;
  final ValueChanged<ReportRange> onChanged;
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reports',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.rangeLabel(selectedRange)} view across production, sales, purchases, and payroll',
                  style: const TextStyle(color: Color(0xFF888780)),
                ),
              ],
            ),
          ),
          SegmentedButton<ReportRange>(
            segments: const [
              ButtonSegment(value: ReportRange.daily, label: Text('Daily')),
              ButtonSegment(value: ReportRange.weekly, label: Text('Weekly')),
              ButtonSegment(value: ReportRange.monthly, label: Text('Monthly')),
              ButtonSegment(value: ReportRange.yearly, label: Text('Yearly')),
            ],
            selected: {selectedRange},
            onSelectionChanged: (selection) => onChanged(selection.first),
          ),
        ],
      ),
    );
  }
}

class _ReportsKpiStrip extends StatelessWidget {
  const _ReportsKpiStrip({
    required this.production,
    required this.sales,
    required this.collections,
    required this.purchases,
    required this.payroll,
  });

  final int production;
  final double sales;
  final double collections;
  final double purchases;
  final double payroll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ReportKpiCard(
            label: 'Production',
            value: '$production bricks',
            accent: C.brown700,
            icon: Icons.factory_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ReportKpiCard(
            label: 'Sales',
            value: formatRs(sales),
            accent: C.safeMid,
            icon: Icons.receipt_long_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ReportKpiCard(
            label: 'Collections',
            value: formatRs(collections),
            accent: C.infoMid,
            icon: Icons.payments_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ReportKpiCard(
            label: 'Purchases',
            value: formatRs(purchases),
            accent: C.warnMid,
            icon: Icons.shopping_cart_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ReportKpiCard(
            label: 'Payroll',
            value: formatRs(payroll),
            accent: C.danger,
            icon: Icons.account_balance_wallet_outlined,
          ),
        ),
      ],
    );
  }
}

class _ReportKpiCard extends StatelessWidget {
  const _ReportKpiCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String value;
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportPanel extends StatelessWidget {
  const _ReportPanel({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(line),
            ),
          ),
        ],
      ),
    );
  }
}
