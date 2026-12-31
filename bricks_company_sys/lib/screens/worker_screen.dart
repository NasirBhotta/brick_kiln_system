import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:bricks_company_sys/widgets/app_cards.dart';
import 'package:flutter/material.dart';

Widget buildWorkersModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return _WorkersView(state: state, text: text, refresh: refresh);
}

// ─────────────────────────────────────────────────────────────
//  Root stateful view
// ─────────────────────────────────────────────────────────────
class _WorkersView extends StatefulWidget {
  const _WorkersView({
    required this.state,
    required this.text,
    required this.refresh,
  });

  final AppState state;
  final AppText text;
  final VoidCallback refresh;

  @override
  State<_WorkersView> createState() => _WorkersViewState();
}

class _WorkersViewState extends State<_WorkersView> {
  String _search = '';
  _WorkerFilter _filter = _WorkerFilter.all;

  AppState get state => widget.state;
  AppText get text => widget.text;

  List<WorkerProfile> get _filtered {
    return state.workers.where((w) {
      final matchSearch =
          _search.isEmpty ||
          w.name.toLowerCase().contains(_search.toLowerCase()) ||
          w.job.toLowerCase().contains(_search.toLowerCase());
      final matchFilter = switch (_filter) {
        _WorkerFilter.all => true,
        _WorkerFilter.active => w.active,
        _WorkerFilter.inactive => !w.active,
        _WorkerFilter.hasAdvance => w.advanceBalance > 0,
      };
      return matchSearch && matchFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final workers = _filtered;

    return ListView(
      children: [
        // ── KPI strip ──────────────────────────────────────────
        _WorkerKpiStrip(state: state, text: text),
        const SizedBox(height: 16),

        // ── Search + filter + add ──────────────────────────────
        _WorkerToolbar(
          search: _search,
          filter: _filter,
          onSearchChanged: (v) => setState(() => _search = v),
          onFilterChanged: (v) => setState(() => _filter = v),
          onAdd: () async {
            final worker = await _showWorkerDialog(context, text: text);
            if (worker != null) {
              if (_hasDuplicateWorkerName(worker.name)) {
                _showSyncMessage(
                  'A worker named ${worker.name} already exists.',
                );
                return;
              }
              state.workers.add(worker);
              widget.refresh();
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 16),

        // ── Worker cards ───────────────────────────────────────
        if (workers.isEmpty)
          _EmptyWorkers(filter: _filter, search: _search)
        else
          ...workers.map(
            (worker) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _WorkerCard(
                worker: worker,
                state: state,
                text: text,
                onEdit: () async {
                  final updated = await _showWorkerDialog(
                    context,
                    text: text,
                    initial: worker,
                  );
                  if (updated != null) {
                    if (_hasDuplicateWorkerName(updated.name, exclude: worker)) {
                      _showSyncMessage(
                        'A worker named ${updated.name} already exists.',
                      );
                      return;
                    }
                    final oldName = worker.name;
                    worker.name = updated.name;
                    worker.job = updated.job;
                    worker.cnic = updated.cnic;
                    worker.pieceRate = updated.pieceRate;
                    worker.active = updated.active;
                    worker.advanceBalance = updated.advanceBalance;
                    if (oldName != updated.name) {
                      for (final entry in state.productionEntries) {
                        if (entry.workerName == oldName) {
                          entry.workerName = updated.name;
                        }
                      }
                      for (var i = 0; i < state.attendanceEntries.length; i++) {
                        final entry = state.attendanceEntries[i];
                        if (entry.workerName == oldName) {
                          state.attendanceEntries[i] = AttendanceEntry(
                            date: entry.date,
                            workerName: updated.name,
                            present: entry.present,
                          );
                        }
                      }
                      for (var i = 0; i < state.loanEntries.length; i++) {
                        final entry = state.loanEntries[i];
                        if (entry.workerName == oldName) {
                          state.loanEntries[i] = LoanEntry(
                            date: entry.date,
                            workerName: updated.name,
                            amount: entry.amount,
                            purpose: entry.purpose,
                          );
                        }
                      }
                    }
                    widget.refresh();
                    setState(() {});
                  }
                },
                onDelete: () async {
                  if (await confirmDelete(context, 'Delete ${worker.name}?')) {
                    state.productionEntries.removeWhere(
                      (entry) => entry.workerName == worker.name,
                    );
                    state.attendanceEntries.removeWhere(
                      (entry) => entry.workerName == worker.name,
                    );
                    state.loanEntries.removeWhere(
                      (entry) => entry.workerName == worker.name,
                    );
                    state.workers.remove(worker);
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

  bool _hasDuplicateWorkerName(String name, {WorkerProfile? exclude}) {
    final normalized = name.trim().toLowerCase();
    return state.workers.any(
      (worker) =>
          !identical(worker, exclude) &&
          worker.name.trim().toLowerCase() == normalized,
    );
  }

  void _showSyncMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

// ─────────────────────────────────────────────────────────────
//  Filter enum
// ─────────────────────────────────────────────────────────────
enum _WorkerFilter { all, active, inactive, hasAdvance }

// ─────────────────────────────────────────────────────────────
//  KPI strip
// ─────────────────────────────────────────────────────────────
class _WorkerKpiStrip extends StatelessWidget {
  const _WorkerKpiStrip({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final total = state.workers.length;
    final active = state.workers.where((w) => w.active).length;
    final inactive = total - active;
    final advanceExposure = state.totalWorkerLoanExposure;
    final avgRate =
        total == 0
            ? 0.0
            : state.workers.fold<double>(0, (s, w) => s + w.pieceRate) / total;

    return Row(
      children: [
        Expanded(
          child: _WKpiCard(
            label: 'Total Workers',
            value: '$total',
            sub: '$active active · $inactive inactive',
            accent: C.brown700,
            icon: Icons.people_alt_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _WKpiCard(
            label: 'Active Today',
            value: '$active',
            sub: 'on roster',
            accent: C.safeMid,
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _WKpiCard(
            label: 'Advance Exposure',
            value: formatRs(advanceExposure),
            sub: 'total outstanding loans',
            accent: advanceExposure > 5000 ? C.danger : C.warnMid,
            icon: Icons.account_balance_wallet_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _WKpiCard(
            label: 'Avg Piece Rate',
            value: 'Rs. ${avgRate.toStringAsFixed(2)}',
            sub: 'per brick',
            accent: C.infoMid,
            icon: Icons.tag_outlined,
          ),
        ),
      ],
    );
  }
}

class _WKpiCard extends StatelessWidget {
  const _WKpiCard({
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

// ─────────────────────────────────────────────────────────────
//  Toolbar: search + filter chips + add button
// ─────────────────────────────────────────────────────────────
class _WorkerToolbar extends StatelessWidget {
  const _WorkerToolbar({
    required this.search,
    required this.filter,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onAdd,
  });

  final String search;
  final _WorkerFilter filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<_WorkerFilter> onFilterChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Search
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 44,
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by name or job…',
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

        // Filter chips
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  _WorkerFilter.values.map((f) {
                    final selected = filter == f;
                    final label = switch (f) {
                      _WorkerFilter.all => 'All',
                      _WorkerFilter.active => 'Active',
                      _WorkerFilter.inactive => 'Inactive',
                      _WorkerFilter.hasAdvance => 'Has Advance',
                    };
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) => onFilterChanged(f),
                        selectedColor: C.brown700.withOpacity(.15),
                        checkmarkColor: C.brown700,
                        labelStyle: TextStyle(
                          color:
                              selected ? C.brown700 : const Color(0xFF888780),
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.normal,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color:
                              selected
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

        // Add button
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
          icon: const Icon(Icons.person_add_outlined, size: 18),
          label: const Text('Add Worker'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Worker card
// ─────────────────────────────────────────────────────────────
class _WorkerCard extends StatelessWidget {
  const _WorkerCard({
    required this.worker,
    required this.state,
    required this.text,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkerProfile worker;
  final AppState state;
  final AppText text;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  // Avatar palette – cycles through 5 colour pairs
  static const _avatarColors = [
    (Color(0xFFFAEEDA), Color(0xFF854F0B)),
    (Color(0xFFE1F5EE), Color(0xFF0F6E56)),
    (Color(0xFFE6F1FB), Color(0xFF185FA5)),
    (Color(0xFFF3E1C5), Color(0xFF4B2E1F)),
    (Color(0xFFFCEBEB), Color(0xFFA32D2D)),
  ];

  @override
  Widget build(BuildContext context) {
    final idx = state.workers.indexOf(worker) % _avatarColors.length;
    final (avatarBg, avatarFg) = _avatarColors[idx];

    final bricks = state.productionForWorker(worker.name);
    final earned = bricks * worker.pieceRate;

    // Advance as fraction of estimated earnings (capped at 1)
    final advanceFraction =
        earned == 0
            ? 0.0
            : (worker.advanceBalance / earned).clamp(0.0, 1.0).toDouble();

    // Attendance today
    final today = DateTime.now();
    final todayEntry =
        state.attendanceEntries
            .where(
              (a) =>
                  a.workerName == worker.name &&
                  a.date.year == today.year &&
                  a.date.month == today.month &&
                  a.date.day == today.day,
            )
            .toList();
    final isPresent = todayEntry.isEmpty || todayEntry.first.present;

    // Max bricks across all workers for relative bar
    final maxBricks = state.workers
        .map((w) => state.productionForWorker(w.name))
        .fold<int>(0, (a, b) => b > a ? b : a);
    final productionFraction =
        maxBricks == 0 ? 0.0 : (bricks / maxBricks).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              worker.active ? const Color(0xFFE7D8C7) : const Color(0xFFEEEEEE),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Avatar + status dot ─────────────────────────────
          Stack(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor:
                    worker.active ? avatarBg : const Color(0xFFF1EFE8),
                child: Text(
                  worker.name.characters.first,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: worker.active ? avatarFg : const Color(0xFFB4B2A9),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color:
                        isPresent && worker.active
                            ? C.safeMid
                            : const Color(0xFFB4B2A9),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),

          // ── Name / job / CNIC ───────────────────────────────
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        worker.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color:
                              worker.active
                                  ? const Color(0xFF2C2C2A)
                                  : const Color(0xFFB4B2A9),
                        ),
                      ),
                    ),
                    // Active / inactive pill
                    _WPill(
                      label: worker.active ? 'Active' : 'Inactive',
                      color: worker.active ? C.safe : const Color(0xFF888780),
                      bg: worker.active ? C.safeBg : const Color(0xFFF1EFE8),
                      border:
                          worker.active ? C.safeBdr : const Color(0xFFDDDDDD),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  worker.job,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888780),
                  ),
                ),
                Text(
                  worker.cnic,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFB4B2A9),
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // ── Production bar ──────────────────────────────────
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PRODUCTION',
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
                    value: productionFraction,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFF3E1C5),
                    valueColor: AlwaysStoppedAnimation(
                      worker.active ? avatarFg : const Color(0xFFB4B2A9),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$bricks bricks  ·  ${formatRs(earned)} earned',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF888780),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // ── Advance bar ─────────────────────────────────────
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ADVANCE',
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
                    value: advanceFraction,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFF3E1C5),
                    valueColor: AlwaysStoppedAnimation(
                      worker.advanceBalance == 0
                          ? C.safeMid
                          : advanceFraction > 0.6
                          ? C.danger
                          : C.warnMid,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  worker.advanceBalance == 0
                      ? 'No advance'
                      : '${formatRs(worker.advanceBalance)} outstanding',
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        worker.advanceBalance == 0
                            ? C.safeMid
                            : advanceFraction > 0.6
                            ? C.danger
                            : C.warnMid,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // ── Piece rate chip ─────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: C.infoBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: C.infoBdr),
                ),
                child: Text(
                  'Rs. ${worker.pieceRate.toStringAsFixed(2)}/brick',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: C.info,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Attendance chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPresent ? C.safeBg : C.dangerBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isPresent ? C.safeBdr : C.dangerBdr,
                  ),
                ),
                child: Text(
                  isPresent ? '✓ Present' : '✗ Absent',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isPresent ? C.safe : C.danger,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Edit / delete
              Row(
                children: [
                  _WIconBtn(
                    icon: Icons.edit_outlined,
                    color: C.brown700,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 4),
                  _WIconBtn(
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

// ─────────────────────────────────────────────────────────────
//  Small shared widgets
// ─────────────────────────────────────────────────────────────
class _WPill extends StatelessWidget {
  const _WPill({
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

class _WIconBtn extends StatelessWidget {
  const _WIconBtn({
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

class _EmptyWorkers extends StatelessWidget {
  const _EmptyWorkers({required this.filter, required this.search});

  final _WorkerFilter filter;
  final String search;

  @override
  Widget build(BuildContext context) {
    final msg =
        search.isNotEmpty
            ? 'No workers match "$search"'
            : 'No workers in this category';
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
          Icon(Icons.people_alt_outlined, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text(
            msg,
            style: const TextStyle(color: Color(0xFF888780), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

Future<WorkerProfile?> _showWorkerDialog(
  BuildContext context, {
  required AppText text,
  WorkerProfile? initial,
}) async {
  final name = TextEditingController(text: initial?.name ?? '');
  final job = TextEditingController(text: initial?.job ?? 'Pathera');
  final cnic = TextEditingController(text: initial?.cnic ?? '');
  final rate = TextEditingController(
    text: (initial?.pieceRate ?? 0.95).toStringAsFixed(2),
  );
  final advance = TextEditingController(
    text: (initial?.advanceBalance ?? 0).toStringAsFixed(0),
  );
  var active = initial?.active ?? true;

  return showDialog<WorkerProfile>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setLocalState) {
          return AlertDialog(
            title: Text(initial == null ? 'Add Worker' : 'Edit Worker'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: job,
                    decoration: const InputDecoration(
                      labelText: 'Job',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cnic,
                    decoration: const InputDecoration(
                      labelText: 'CNIC',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: rate,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Piece rate',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: advance,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Advance balance',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: active,
                    onChanged: (value) {
                      setLocalState(() {
                        active = value;
                      });
                    },
                    title: const Text('Active'),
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
                    WorkerProfile(
                      name: name.text.trim(),
                      job: job.text.trim(),
                      cnic: cnic.text.trim(),
                      pieceRate: double.tryParse(rate.text.trim()) ?? 0.95,
                      active: active,
                      advanceBalance: double.tryParse(advance.text.trim()) ?? 0,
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
