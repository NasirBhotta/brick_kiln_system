import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/models/enums.dart';
import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

Widget buildProductionModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return _ProductionView(state: state, text: text, refresh: refresh);
}

class _ProductionView extends StatefulWidget {
  const _ProductionView({
    required this.state,
    required this.text,
    required this.refresh,
  });

  final AppState state;
  final AppText text;
  final VoidCallback refresh;

  @override
  State<_ProductionView> createState() => _ProductionViewState();
}

class _ProductionViewState extends State<_ProductionView> {
  String _search = '';
  _ProductionFilter _filter = _ProductionFilter.all;

  AppState get state => widget.state;
  AppText get text => widget.text;

  List<ProductionEntry> get _filtered {
    return state.productionEntries.where((entry) {
        final query = _search.toLowerCase();
        final matchesSearch =
            query.isEmpty ||
            entry.workerName.toLowerCase().contains(query) ||
            entry.kilnLine.toLowerCase().contains(query) ||
            text.processLabel(entry.processType).toLowerCase().contains(query);

        final matchesFilter = switch (_filter) {
          _ProductionFilter.all => true,
          _ProductionFilter.today => _sameDay(entry.date, DateTime.now()),
          _ProductionFilter.firing => entry.processType == ProcessType.firing,
          _ProductionFilter.output => entry.processType == ProcessType.nikasi,
          _ProductionFilter.highVolume => entry.quantity >= 10000,
        };

        return matchesSearch && matchesFilter;
      }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Widget build(BuildContext context) {
    final entries = _filtered;

    return ListView(
      children: [
        _ProductionKpiStrip(state: state, text: text),
        const SizedBox(height: 16),
        _ProductionToolbar(
          search: _search,
          filter: _filter,
          onSearchChanged: (value) => setState(() => _search = value),
          onFilterChanged: (value) => setState(() => _filter = value),
          onAdd: () async {
            final entry = await showProductionDialog(
              context,
              workers: state.workers,
              text: text,
            );
            if (entry != null) {
              state.productionEntries.insert(0, entry);
              _applyProductionImpact(state, entry, reverse: false);
              widget.refresh();
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 16),
        _ProductionInsights(state: state, text: text),
        const SizedBox(height: 16),
        if (entries.isEmpty)
          _EmptyProduction(filter: _filter, search: _search)
        else
          ...entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ProductionCard(
                entry: entry,
                text: text,
                onRepeatToday: () {
                  final clone = ProductionEntry(
                    date: DateTime.now(),
                    workerName: entry.workerName,
                    processType: entry.processType,
                    quantity: entry.quantity,
                    kilnLine: entry.kilnLine,
                    fuelKg: entry.fuelKg,
                  );
                  state.productionEntries.insert(0, clone);
                  _applyProductionImpact(state, clone, reverse: false);
                  widget.refresh();
                  setState(() {});
                },
                onEdit: () async {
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
                    widget.refresh();
                    setState(() {});
                  }
                },
                onDelete: () async {
                  if (await confirmDelete(
                    context,
                    'Delete production entry for ${entry.workerName}?',
                  )) {
                    _applyProductionImpact(state, entry, reverse: true);
                    state.productionEntries.remove(entry);
                    widget.refresh();
                    setState(() {});
                  }
                },
              ),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

enum _ProductionFilter { all, today, firing, output, highVolume }

class _ProductionKpiStrip extends StatelessWidget {
  const _ProductionKpiStrip({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayEntries = state.productionEntries.where(
      (entry) =>
          entry.date.year == today.year &&
          entry.date.month == today.month &&
          entry.date.day == today.day,
    );
    final todayOutput = todayEntries.fold<int>(0, (sum, entry) => sum + entry.quantity);
    final firingEntries = state.productionEntries.where(
      (entry) => entry.processType == ProcessType.firing,
    );
    final totalCoal = firingEntries.fold<double>(0, (sum, entry) => sum + entry.fuelKg);
    final finishedGoods = state.productionEntries
        .where((entry) => entry.processType == ProcessType.nikasi)
        .fold<int>(0, (sum, entry) => sum + entry.quantity);
    final avgBatch = state.productionEntries.isEmpty
        ? 0
        : state.productionEntries.fold<int>(0, (sum, entry) => sum + entry.quantity) ~/
            state.productionEntries.length;

    return Row(
      children: [
        Expanded(
          child: _PKpiCard(
            label: 'Today Output',
            value: '$todayOutput',
            sub: '${todayEntries.length} entries logged today',
            accent: C.brown700,
            icon: Icons.today_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PKpiCard(
            label: 'Coal Used',
            value: '${totalCoal.toStringAsFixed(0)} kg',
            sub: 'firing consumption total',
            accent: totalCoal > 0 ? C.warnMid : C.safeMid,
            icon: Icons.local_fire_department_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PKpiCard(
            label: 'Finished Output',
            value: '$finishedGoods',
            sub: text.t('nikasi volume recorded', 'nikasi volume recorded'),
            accent: C.safeMid,
            icon: Icons.inventory_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PKpiCard(
            label: 'Avg Batch',
            value: '$avgBatch',
            sub: 'bricks per entry',
            accent: C.infoMid,
            icon: Icons.stacked_bar_chart_outlined,
          ),
        ),
      ],
    );
  }
}

class _PKpiCard extends StatelessWidget {
  const _PKpiCard({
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
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF888780),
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

class _ProductionToolbar extends StatelessWidget {
  const _ProductionToolbar({
    required this.search,
    required this.filter,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onAdd,
  });

  final String search;
  final _ProductionFilter filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<_ProductionFilter> onFilterChanged;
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
                hintText: 'Search by worker, process or line...',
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
              children: _ProductionFilter.values.map((entry) {
                final selected = filter == entry;
                final label = switch (entry) {
                  _ProductionFilter.all => 'All',
                  _ProductionFilter.today => 'Today',
                  _ProductionFilter.firing => 'Firing',
                  _ProductionFilter.output => 'Nikasi',
                  _ProductionFilter.highVolume => 'High Volume',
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.add_circle_outline, size: 18),
          label: const Text('Add Entry'),
        ),
      ],
    );
  }
}

class _ProductionInsights extends StatelessWidget {
  const _ProductionInsights({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final topWorker = _topWorker(state);
    final topProcess = _topProcess(state);
    final fuelPerFiring = state.averageFuelPerFiring();

    return Row(
      children: [
        Expanded(
          child: _InsightCard(
            title: 'Top Worker',
            detail: topWorker == null
                ? 'No production logged yet'
                : '${topWorker.$1} with ${topWorker.$2} bricks',
            tone: C.infoMid,
            icon: Icons.emoji_events_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InsightCard(
            title: 'Busiest Stage',
            detail: topProcess == null
                ? 'No process data available'
                : '${text.processLabel(topProcess.$1)} at ${topProcess.$2} bricks',
            tone: C.safeMid,
            icon: Icons.hub_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InsightCard(
            title: 'Fuel Efficiency',
            detail: fuelPerFiring == 0
                ? 'No firing records yet'
                : '${fuelPerFiring.toStringAsFixed(0)} kg average per firing batch',
            tone: C.warnMid,
            icon: Icons.local_fire_department_outlined,
          ),
        ),
      ],
    );
  }

  static (String, int)? _topWorker(AppState state) {
    if (state.productionEntries.isEmpty) {
      return null;
    }

    final totals = <String, int>{};
    for (final entry in state.productionEntries) {
      totals.update(entry.workerName, (value) => value + entry.quantity, ifAbsent: () => entry.quantity);
    }

    final best = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return (best.key, best.value);
  }

  static (ProcessType, int)? _topProcess(AppState state) {
    if (state.productionEntries.isEmpty) {
      return null;
    }

    final totals = <ProcessType, int>{};
    for (final entry in state.productionEntries) {
      totals.update(entry.processType, (value) => value + entry.quantity, ifAbsent: () => entry.quantity);
    }

    final best = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return (best.key, best.value);
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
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
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888780),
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

class _ProductionCard extends StatelessWidget {
  const _ProductionCard({
    required this.entry,
    required this.text,
    required this.onRepeatToday,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductionEntry entry;
  final AppText text;
  final VoidCallback onRepeatToday;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final accent = _accentFor(entry.processType);
    final bg = accent.withOpacity(.10);
    final isToday = _sameDay(entry.date, DateTime.now());
    final impactText = switch (entry.processType) {
      ProcessType.firing => '${entry.fuelKg.toStringAsFixed(0)} kg coal consumed',
      ProcessType.nikasi => 'adds finished bricks into inventory',
      _ => 'tracked as in-process production',
    };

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
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(text.processIcon(entry.processType), color: accent, size: 24),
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
                        entry.workerName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2C2C2A),
                        ),
                      ),
                    ),
                    _ProdPill(
                      label: text.processLabel(entry.processType),
                      color: accent,
                      bg: bg,
                      border: accent.withOpacity(.25),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatDate(entry.date)} • ${entry.kilnLine}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888780),
                  ),
                ),
                Text(
                  impactText,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFB4B2A9),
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
                  'QUANTITY',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${entry.quantity}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const Text(
                  'bricks recorded',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF888780),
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
                  'STATUS',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                _ProdPill(
                  label: isToday ? 'Today' : 'Logged',
                  color: isToday ? C.safe : C.info,
                  bg: isToday ? C.safeBg : C.infoBg,
                  border: isToday ? C.safeBdr : C.infoBdr,
                ),
                if (entry.processType == ProcessType.firing) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${entry.fuelKg.toStringAsFixed(0)} kg fuel',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF888780),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: onRepeatToday,
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.brown700,
                  side: BorderSide(color: C.brown700.withOpacity(.30)),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.refresh_outlined, size: 16),
                label: const Text('Repeat Today'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _ProdIconBtn(
                    icon: Icons.edit_outlined,
                    color: C.brown700,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 4),
                  _ProdIconBtn(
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

  static bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static Color _accentFor(ProcessType type) {
    switch (type) {
      case ProcessType.pathai:
        return C.brown700;
      case ProcessType.drying:
        return const Color(0xFF6C6258);
      case ProcessType.kachiBharai:
        return C.safeMid;
      case ProcessType.firing:
        return C.warnMid;
      case ProcessType.nikasi:
        return C.infoMid;
    }
  }
}

class _ProdPill extends StatelessWidget {
  const _ProdPill({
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
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

class _ProdIconBtn extends StatelessWidget {
  const _ProdIconBtn({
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

class _EmptyProduction extends StatelessWidget {
  const _EmptyProduction({required this.filter, required this.search});

  final _ProductionFilter filter;
  final String search;

  @override
  Widget build(BuildContext context) {
    final message = search.isNotEmpty
        ? 'No production entries match "$search"'
        : switch (filter) {
            _ProductionFilter.all => 'No production entries logged yet',
            _ProductionFilter.today => 'No production logged for today',
            _ProductionFilter.firing => 'No firing entries found',
            _ProductionFilter.output => 'No nikasi entries found',
            _ProductionFilter.highVolume => 'No high-volume entries found',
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
          Icon(Icons.factory_outlined, size: 48, color: Colors.grey[300]),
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
