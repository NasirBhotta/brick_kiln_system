import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

Widget buildSalesModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return _SalesView(state: state, refresh: refresh);
}

class _SalesView extends StatefulWidget {
  const _SalesView({
    required this.state,
    required this.refresh,
  });

  final AppState state;
  final VoidCallback refresh;

  @override
  State<_SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends State<_SalesView> {
  String _search = '';
  _SalesFilter _filter = _SalesFilter.all;

  AppState get state => widget.state;

  List<SalesInvoice> get _filteredInvoices {
    return state.salesInvoices.where((invoice) {
        final query = _search.toLowerCase();
        final matchesSearch =
            query.isEmpty ||
            invoice.customer.toLowerCase().contains(query) ||
            invoice.itemName.toLowerCase().contains(query) ||
            invoice.vehicle.toLowerCase().contains(query);
        final matchesFilter = switch (_filter) {
          _SalesFilter.all => true,
          _SalesFilter.pending => invoice.pending > 0,
          _SalesFilter.paid => invoice.pending <= 0,
          _SalesFilter.highValue => invoice.total >= 100000,
        };
        return matchesSearch && matchesFilter;
      }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Widget build(BuildContext context) {
    final invoices = _filteredInvoices;
    final finishedGoods =
        state.inventory.where((item) => item.category == 'Finished Goods').toList();

    return ListView(
      children: [
        _SalesKpiStrip(state: state),
        const SizedBox(height: 16),
        _SalesToolbar(
          search: _search,
          filter: _filter,
          onSearchChanged: (value) => setState(() => _search = value),
          onFilterChanged: (value) => setState(() => _filter = value),
          onAdd: () async {
            if (finishedGoods.isEmpty) {
              return;
            }
            final invoice = await showInvoiceDialog(context, inventory: finishedGoods);
            if (invoice != null) {
              state.salesInvoices.insert(0, invoice);
              _applyInvoiceImpact(state, invoice, reverse: false);
              widget.refresh();
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 16),
        _SalesInsights(state: state),
        const SizedBox(height: 16),
        if (invoices.isEmpty)
          _EmptySales(filter: _filter, search: _search)
        else
          ...invoices.map(
            (invoice) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SalesInvoiceCard(
                invoice: invoice,
                onCollect: invoice.pending > 0
                    ? () {
                        _applyInvoiceImpact(state, invoice, reverse: true);
                        invoice.paidAmount = invoice.total;
                        _applyInvoiceImpact(state, invoice, reverse: false);
                        widget.refresh();
                        setState(() {});
                      }
                    : null,
                onEdit: () async {
                  if (finishedGoods.isEmpty) {
                    return;
                  }
                  final updated = await showInvoiceDialog(
                    context,
                    inventory: finishedGoods,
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
                    widget.refresh();
                    setState(() {});
                  }
                },
                onDelete: () async {
                  if (await confirmDelete(context, 'Delete sales invoice for ${invoice.customer}?')) {
                    _applyInvoiceImpact(state, invoice, reverse: true);
                    state.salesInvoices.remove(invoice);
                    widget.refresh();
                    setState(() {});
                  }
                },
              ),
            ),
          ),
        const SizedBox(height: 16),
        _DebtorsCard(state: state),
        const SizedBox(height: 24),
      ],
    );
  }
}

enum _SalesFilter { all, pending, paid, highValue }

class _SalesKpiStrip extends StatelessWidget {
  const _SalesKpiStrip({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final pendingCount = state.salesInvoices.where((invoice) => invoice.pending > 0).length;
    final avgTicket = state.salesInvoices.isEmpty
        ? 0.0
        : state.salesInvoices.fold<double>(0, (sum, invoice) => sum + invoice.total) /
            state.salesInvoices.length;

    return Row(
      children: [
        Expanded(
          child: _SalesKpiCard(
            label: 'Sales Value',
            value: formatRs(state.totalSalesValue),
            sub: '${state.salesInvoices.length} invoices logged',
            accent: C.safeMid,
            icon: Icons.receipt_long_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SalesKpiCard(
            label: 'Cash Collected',
            value: formatRs(state.totalCashCollected),
            sub: 'received from customers',
            accent: C.brown700,
            icon: Icons.payments_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SalesKpiCard(
            label: 'Receivables',
            value: formatRs(state.totalReceivables),
            sub: '$pendingCount invoices still pending',
            accent: state.totalReceivables > 0 ? C.warnMid : C.safeMid,
            icon: Icons.account_balance_wallet_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SalesKpiCard(
            label: 'Avg Ticket',
            value: formatRs(avgTicket),
            sub: 'average invoice size',
            accent: C.infoMid,
            icon: Icons.stacked_bar_chart_outlined,
          ),
        ),
      ],
    );
  }
}

class _SalesKpiCard extends StatelessWidget {
  const _SalesKpiCard({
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

class _SalesToolbar extends StatelessWidget {
  const _SalesToolbar({
    required this.search,
    required this.filter,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onAdd,
  });

  final String search;
  final _SalesFilter filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<_SalesFilter> onFilterChanged;
  final VoidCallback onAdd;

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
                hintText: 'Search by customer, item or vehicle...',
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
              children: _SalesFilter.values.map((entry) {
                final selected = filter == entry;
                final label = switch (entry) {
                  _SalesFilter.all => 'All',
                  _SalesFilter.pending => 'Pending',
                  _SalesFilter.paid => 'Paid',
                  _SalesFilter.highValue => 'High Value',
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
          onPressed: onAdd,
          style: FilledButton.styleFrom(
            backgroundColor: C.brown700,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.add_circle_outline, size: 18),
          label: const Text('Add Invoice'),
        ),
      ],
    );
  }
}

class _SalesInsights extends StatelessWidget {
  const _SalesInsights({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final biggest =
        state.salesInvoices.isEmpty ? null : state.salesInvoices.reduce((a, b) => a.total >= b.total ? a : b);
    final highestPending = state.highRiskDebtors.isEmpty ? null : state.highRiskDebtors.first;

    return Row(
      children: [
        Expanded(
          child: _SalesInsightCard(
            title: 'Largest Invoice',
            detail: biggest == null
                ? 'No sales invoices yet'
                : '${biggest.customer} at ${formatRs(biggest.total)}',
            tone: C.safeMid,
            icon: Icons.workspace_premium_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SalesInsightCard(
            title: 'Top Receivable',
            detail: highestPending == null
                ? 'No debtor exposure tracked'
                : '${highestPending.name} owes ${formatRs(highestPending.outstandingBalance)}',
            tone: C.warnMid,
            icon: Icons.warning_amber_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SalesInsightCard(
            title: 'Collection Position',
            detail: state.totalSalesValue == 0
                ? 'No collections yet'
                : '${((state.totalCashCollected / state.totalSalesValue) * 100).toStringAsFixed(0)}% of billed sales collected',
            tone: C.infoMid,
            icon: Icons.pie_chart_outline,
          ),
        ),
      ],
    );
  }
}

class _SalesInsightCard extends StatelessWidget {
  const _SalesInsightCard({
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

class _SalesInvoiceCard extends StatelessWidget {
  const _SalesInvoiceCard({
    required this.invoice,
    required this.onEdit,
    required this.onDelete,
    this.onCollect,
  });

  final SalesInvoice invoice;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onCollect;

  @override
  Widget build(BuildContext context) {
    final paidFraction =
        invoice.total == 0 ? 0.0 : (invoice.paidAmount / invoice.total).clamp(0.0, 1.0).toDouble();
    final pending = invoice.pending > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: pending ? C.warnBdr : const Color(0xFFE7D8C7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: pending ? C.warnBg : C.safeBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.local_shipping_outlined,
              color: pending ? C.warnMid : C.safeMid,
              size: 24,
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
                        invoice.customer,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2C2C2A),
                        ),
                      ),
                    ),
                    _SalesPill(
                      label: pending ? 'Pending' : 'Paid',
                      color: pending ? C.warnMid : C.safe,
                      bg: pending ? C.warnBg : C.safeBg,
                      border: pending ? C.warnBdr : C.safeBdr,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${invoice.itemName} • ${invoice.quantity.toStringAsFixed(0)} bricks',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF888780)),
                ),
                Text(
                  '${formatDate(invoice.date)} • ${invoice.vehicle}',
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
                  'COLLECTION STATUS',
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
                    value: paidFraction,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFF3E1C5),
                    valueColor: AlwaysStoppedAnimation(
                      pending ? C.warnMid : C.safeMid,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Paid ${formatRs(invoice.paidAmount)} • Pending ${formatRs(invoice.pending < 0 ? 0 : invoice.pending)}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF888780)),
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
                  'INVOICE VALUE',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatRs(invoice.total),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: C.brown700,
                  ),
                ),
                Text(
                  '@ Rs. ${invoice.unitPrice.toStringAsFixed(1)} each',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF888780)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (onCollect != null)
                FilledButton.icon(
                  onPressed: onCollect,
                  style: FilledButton.styleFrom(
                    backgroundColor: C.safeMid,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.payments_outlined, size: 16),
                  label: const Text('Collect Balance'),
                ),
              if (onCollect != null) const SizedBox(height: 10),
              Row(
                children: [
                  _SalesIconBtn(
                    icon: Icons.edit_outlined,
                    color: C.brown700,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 4),
                  _SalesIconBtn(
                    icon: Icons.delete_outline,
                    color: C.danger,
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SalesPill extends StatelessWidget {
  const _SalesPill({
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

class _SalesIconBtn extends StatelessWidget {
  const _SalesIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

class _DebtorsCard extends StatelessWidget {
  const _DebtorsCard({required this.state});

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
            'Debtor Profiles',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: state.debtors.map((debtor) {
              final usage =
                  debtor.creditLimit == 0 ? 0.0 : (debtor.outstandingBalance / debtor.creditLimit).clamp(0.0, 1.0);
              final tone = switch (debtor.riskLevel) {
                'High' => C.danger,
                'Medium' => C.warnMid,
                _ => C.safeMid,
              };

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
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text('${debtor.city} • ${debtor.contact}'),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: usage,
                      minHeight: 10,
                      backgroundColor: const Color(0xFFEBDCCB),
                      color: tone,
                    ),
                    const SizedBox(height: 10),
                    Text('Outstanding: ${formatRs(debtor.outstandingBalance)}'),
                    Text('Credit limit: ${formatRs(debtor.creditLimit)}'),
                    Text('Overdue: ${debtor.overdueDays} days'),
                    Text('Risk: ${debtor.riskLevel}'),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _EmptySales extends StatelessWidget {
  const _EmptySales({required this.filter, required this.search});

  final _SalesFilter filter;
  final String search;

  @override
  Widget build(BuildContext context) {
    final message = search.isNotEmpty
        ? 'No sales invoices match "$search"'
        : switch (filter) {
            _SalesFilter.all => 'No sales invoices recorded yet',
            _SalesFilter.pending => 'No pending invoices right now',
            _SalesFilter.paid => 'No fully paid invoices yet',
            _SalesFilter.highValue => 'No high-value invoices found',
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
          Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey[300]),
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

void _applyInvoiceImpact(
  AppState state,
  SalesInvoice invoice, {
  required bool reverse,
}) {
  final stockDelta = reverse ? invoice.quantity : -invoice.quantity;
  state.adjustStock(invoice.itemName, stockDelta);
  final pendingDelta = reverse ? -invoice.pending : invoice.pending;
  final existing = state.debtors.where((item) => item.name == invoice.customer).toList();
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
