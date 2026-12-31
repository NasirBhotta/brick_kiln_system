import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

Widget buildAttendanceModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return _AttendanceView(state: state, refresh: refresh);
}

class _AttendanceView extends StatefulWidget {
  const _AttendanceView({
    required this.state,
    required this.refresh,
  });

  final AppState state;
  final VoidCallback refresh;

  @override
  State<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<_AttendanceView> {
  String _search = '';
  _AttendanceFilter _filter = _AttendanceFilter.all;

  AppState get state => widget.state;

  List<WorkerProfile> get _filtered {
    return state.workers.where((worker) {
        final query = _search.toLowerCase();
        final matchesSearch =
            query.isEmpty ||
            worker.name.toLowerCase().contains(query) ||
            worker.job.toLowerCase().contains(query);
        final present = _attendanceForToday(worker);
        final matchesFilter = switch (_filter) {
          _AttendanceFilter.all => true,
          _AttendanceFilter.present => present,
          _AttendanceFilter.absent => !present,
          _AttendanceFilter.active => worker.active,
        };
        return matchesSearch && matchesFilter;
      }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    final workers = _filtered;

    return ListView(
      children: [
        _AttendanceKpiStrip(state: state),
        const SizedBox(height: 16),
        _AttendanceToolbar(
          search: _search,
          filter: _filter,
          onSearchChanged: (value) => setState(() => _search = value),
          onFilterChanged: (value) => setState(() => _filter = value),
          onMarkAllPresent: () => _setAllAttendance(true),
          onMarkAllAbsent: () => _setAllAttendance(false),
        ),
        const SizedBox(height: 16),
        if (workers.isEmpty)
          _EmptyAttendance(filter: _filter, search: _search)
        else
          ...workers.map(
            (worker) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AttendanceCard(
                worker: worker,
                state: state,
                present: _attendanceForToday(worker),
                onChanged: (value) => _setWorkerAttendance(worker, value),
              ),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  bool _attendanceForToday(WorkerProfile worker) {
    final today = DateTime.now();
    final existing = state.attendanceEntries.where((entry) {
      return entry.workerName == worker.name &&
          entry.date.year == today.year &&
          entry.date.month == today.month &&
          entry.date.day == today.day;
    }).toList();
    return existing.isEmpty ? true : existing.first.present;
  }

  void _setWorkerAttendance(WorkerProfile worker, bool value) {
    final today = DateTime.now();
    state.attendanceEntries.removeWhere((entry) {
      return entry.workerName == worker.name &&
          entry.date.year == today.year &&
          entry.date.month == today.month &&
          entry.date.day == today.day;
    });
    state.attendanceEntries.add(
      AttendanceEntry(date: today, workerName: worker.name, present: value),
    );
    widget.refresh();
    setState(() {});
  }

  void _setAllAttendance(bool value) {
    final today = DateTime.now();
    for (final worker in state.workers) {
      state.attendanceEntries.removeWhere((entry) {
        return entry.workerName == worker.name &&
            entry.date.year == today.year &&
            entry.date.month == today.month &&
            entry.date.day == today.day;
      });
      state.attendanceEntries.add(
        AttendanceEntry(date: today, workerName: worker.name, present: value),
      );
    }
    widget.refresh();
    setState(() {});
  }
}

enum _AttendanceFilter { all, present, absent, active }

class _AttendanceKpiStrip extends StatelessWidget {
  const _AttendanceKpiStrip({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final present = state.workers.where((worker) => _presentToday(worker, state, today)).length;
    final absent = state.workers.length - present;
    final active = state.workers.where((worker) => worker.active).length;
    final attendanceRate = state.workers.isEmpty ? 0 : ((present / state.workers.length) * 100).round();

    return Row(
      children: [
        Expanded(
          child: _AKpiCard(
            label: 'Present Today',
            value: '$present',
            sub: '${state.workers.length} workers on roster',
            accent: C.safeMid,
            icon: Icons.how_to_reg_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _AKpiCard(
            label: 'Absent Today',
            value: '$absent',
            sub: absent == 0 ? 'full attendance today' : 'needs follow-up',
            accent: absent == 0 ? C.infoMid : C.danger,
            icon: Icons.person_off_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _AKpiCard(
            label: 'Active Workers',
            value: '$active',
            sub: '${state.workers.length - active} inactive profiles',
            accent: C.brown700,
            icon: Icons.badge_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _AKpiCard(
            label: 'Attendance Rate',
            value: '$attendanceRate%',
            sub: 'based on today status',
            accent: attendanceRate >= 90 ? C.safeMid : C.warnMid,
            icon: Icons.insights_outlined,
          ),
        ),
      ],
    );
  }

  static bool _presentToday(WorkerProfile worker, AppState state, DateTime today) {
    final existing = state.attendanceEntries.where((entry) {
      return entry.workerName == worker.name &&
          entry.date.year == today.year &&
          entry.date.month == today.month &&
          entry.date.day == today.day;
    }).toList();
    return existing.isEmpty ? true : existing.first.present;
  }
}

class _AKpiCard extends StatelessWidget {
  const _AKpiCard({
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

class _AttendanceToolbar extends StatelessWidget {
  const _AttendanceToolbar({
    required this.search,
    required this.filter,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onMarkAllPresent,
    required this.onMarkAllAbsent,
  });

  final String search;
  final _AttendanceFilter filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<_AttendanceFilter> onFilterChanged;
  final VoidCallback onMarkAllPresent;
  final VoidCallback onMarkAllAbsent;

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
                hintText: 'Search by worker or role...',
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
              children: _AttendanceFilter.values.map((entry) {
                final selected = filter == entry;
                final label = switch (entry) {
                  _AttendanceFilter.all => 'All',
                  _AttendanceFilter.present => 'Present',
                  _AttendanceFilter.absent => 'Absent',
                  _AttendanceFilter.active => 'Active',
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
        OutlinedButton(
          onPressed: onMarkAllAbsent,
          style: OutlinedButton.styleFrom(
            foregroundColor: C.danger,
            side: BorderSide(color: C.danger.withOpacity(.25)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Mark All Absent'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: onMarkAllPresent,
          style: FilledButton.styleFrom(
            backgroundColor: C.brown700,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Mark All Present'),
        ),
      ],
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({
    required this.worker,
    required this.state,
    required this.present,
    required this.onChanged,
  });

  final WorkerProfile worker;
  final AppState state;
  final bool present;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final bricks = state.productionForWorker(worker.name);
    final earned = bricks * worker.pieceRate;
    final maxBricks = state.workers
        .map((entry) => state.productionForWorker(entry.name))
        .fold<int>(0, (a, b) => b > a ? b : a);
    final outputFraction =
        maxBricks == 0 ? 0.0 : (bricks / maxBricks).clamp(0.0, 1.0).toDouble();
    final accent = present ? C.safeMid : C.danger;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: present ? const Color(0xFFE7D8C7) : C.dangerBdr,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: present ? C.safeBg : C.dangerBg,
            child: Text(
              worker.name.characters.first,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: present ? C.safe : C.danger,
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
                        worker.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2C2C2A),
                        ),
                      ),
                    ),
                    _AttendPill(
                      label: present ? 'Present' : 'Absent',
                      color: present ? C.safe : C.danger,
                      bg: present ? C.safeBg : C.dangerBg,
                      border: present ? C.safeBdr : C.dangerBdr,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  worker.job,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888780),
                  ),
                ),
                Text(
                  worker.active ? 'Active profile' : 'Inactive profile',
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
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OUTPUT SNAPSHOT',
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
                    value: outputFraction,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFF3E1C5),
                    valueColor: AlwaysStoppedAnimation(
                      present ? C.brown700 : const Color(0xFFB4B2A9),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$bricks bricks • ${formatRs(earned)} earned',
                  style: const TextStyle(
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
                  'TODAY STATUS',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Switch.adaptive(
                  value: present,
                  activeColor: C.brown700,
                  onChanged: onChanged,
                ),
                Text(
                  present ? 'Marked available for work' : 'Marked absent today',
                  style: TextStyle(
                    fontSize: 11,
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

class _AttendPill extends StatelessWidget {
  const _AttendPill({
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

class _EmptyAttendance extends StatelessWidget {
  const _EmptyAttendance({required this.filter, required this.search});

  final _AttendanceFilter filter;
  final String search;

  @override
  Widget build(BuildContext context) {
    final message = search.isNotEmpty
        ? 'No workers match "$search"'
        : switch (filter) {
            _AttendanceFilter.all => 'No workers available for attendance',
            _AttendanceFilter.present => 'No workers marked present',
            _AttendanceFilter.absent => 'No workers marked absent',
            _AttendanceFilter.active => 'No active workers found',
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
          Icon(Icons.event_available_outlined, size: 48, color: Colors.grey[300]),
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
