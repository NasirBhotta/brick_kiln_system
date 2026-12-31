import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/screens/modules.dart';
import 'package:bricks_company_sys/state/app_state.dart';
import 'package:bricks_company_sys/utils/app_text.dart';
import 'package:flutter/material.dart';

Widget buildInventoryModule({
  required BuildContext context,
  required AppState state,
  required AppText text,
  required VoidCallback refresh,
}) {
  return _InventoryView(state: state, text: text, refresh: refresh);
}

class _InventoryView extends StatefulWidget {
  const _InventoryView({
    required this.state,
    required this.text,
    required this.refresh,
  });

  final AppState state;
  final AppText text;
  final VoidCallback refresh;

  @override
  State<_InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<_InventoryView> {
  String _search = '';
  _InventoryFilter _filter = _InventoryFilter.all;

  AppState get state => widget.state;
  AppText get text => widget.text;

  List<InventoryItem> get _filtered {
    return state.inventory.where((item) {
        final query = _search.toLowerCase();
        final matchesSearch =
            query.isEmpty ||
            item.name.toLowerCase().contains(query) ||
            item.category.toLowerCase().contains(query) ||
            item.unit.toLowerCase().contains(query);

        final matchesFilter = switch (_filter) {
          _InventoryFilter.all => true,
          _InventoryFilter.lowStock => item.stock <= item.reorderLevel,
          _InventoryFilter.rawMaterial => item.category == 'Raw Material',
          _InventoryFilter.fuel => item.category == 'Fuel',
          _InventoryFilter.finishedGoods => item.category == 'Finished Goods',
        };

        return matchesSearch && matchesFilter;
      }).toList()
      ..sort((a, b) {
        final aLow = a.stock <= a.reorderLevel;
        final bLow = b.stock <= b.reorderLevel;
        if (aLow != bLow) {
          return aLow ? -1 : 1;
        }
        return a.name.compareTo(b.name);
      });
  }

  @override
  Widget build(BuildContext context) {
    state.ensureSystemInventoryItems();
    final items = _filtered;

    return ListView(
      children: [
        _InventoryKpiStrip(state: state, text: text),
        const SizedBox(height: 16),
        _InventoryToolbar(
          search: _search,
          filter: _filter,
          onSearchChanged: (value) => setState(() => _search = value),
          onFilterChanged: (value) => setState(() => _filter = value),
          onAdd: () async {
            final item = await showInventoryDialog(context);
            if (item != null) {
              if (_hasDuplicateName(item.name)) {
                _showSyncMessage(
                  'An inventory item named ${item.name} already exists.',
                );
                return;
              }
              state.inventory.add(item);
              widget.refresh();
              setState(() {});
            }
          },
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          _EmptyInventory(filter: _filter, search: _search)
        else
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _InventoryCard(
                item: item,
                state: state,
                onAdjust: () async {
                  final qty = await showQuantityDialog(
                    context,
                    title: 'Adjust stock for ${item.name}',
                  );
                  if (qty != null) {
                    item.stock += qty;
                    widget.refresh();
                    setState(() {});
                  }
                },
                onEdit: () async {
                  final protected = state.isProtectedInventoryItemName(
                    item.name,
                  );
                  final updated = await showInventoryDialog(
                    context,
                    initial: item,
                  );
                  if (updated != null) {
                    if (_hasDuplicateName(updated.name, exclude: item)) {
                      _showSyncMessage(
                        'An inventory item named ${updated.name} already exists.',
                      );
                      return;
                    }
                    item.name = protected ? item.name : updated.name;
                    item.unit = protected ? item.unit : updated.unit;
                    item.category =
                        protected ? item.category : updated.category;
                    item.stock = updated.stock;
                    item.reorderLevel = updated.reorderLevel;
                    state.ensureSystemInventoryItems();
                    if (protected) {
                      _showSyncMessage(
                        '${item.name} is linked across modules, so only stock and reorder values were updated.',
                      );
                    }
                    widget.refresh();
                    setState(() {});
                  }
                },
                onDelete: () async {
                  if (state.isProtectedInventoryItemName(item.name)) {
                    _showSyncMessage(
                      '${item.name} is used by other modules and cannot be deleted.',
                    );
                    return;
                  }
                  if (await confirmDelete(
                    context,
                    'Delete inventory item ${item.name}?',
                  )) {
                    state.inventory.remove(item);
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

  bool _hasDuplicateName(String name, {InventoryItem? exclude}) {
    final normalized = name.trim().toLowerCase();
    return state.inventory.any(
      (item) =>
          !identical(item, exclude) &&
          item.name.trim().toLowerCase() == normalized,
    );
  }

  void _showSyncMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

enum _InventoryFilter { all, lowStock, rawMaterial, fuel, finishedGoods }

class _InventoryKpiStrip extends StatelessWidget {
  const _InventoryKpiStrip({required this.state, required this.text});

  final AppState state;
  final AppText text;

  @override
  Widget build(BuildContext context) {
    final totalItems = state.inventory.length;
    final lowStock =
        state.inventory.where((item) => item.stock <= item.reorderLevel).length;
    final healthy = totalItems - lowStock;
    final categories =
        state.inventory.map((item) => item.category).toSet().length;
    final reorderGap = state.inventory.fold<double>(
      0,
      (sum, item) =>
          sum +
          ((item.reorderLevel - item.stock) > 0
              ? (item.reorderLevel - item.stock)
              : 0),
    );

    return Row(
      children: [
        Expanded(
          child: _IKpiCard(
            label: 'Total Items',
            value: '$totalItems',
            sub: '$categories categories tracked',
            accent: C.brown700,
            icon: Icons.inventory_2_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _IKpiCard(
            label: 'Low Stock',
            value: '$lowStock',
            sub:
                lowStock == 0
                    ? 'all items above reorder level'
                    : 'needs restocking attention',
            accent: lowStock == 0 ? C.safeMid : C.danger,
            icon: Icons.warning_amber_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _IKpiCard(
            label: 'Healthy Items',
            value: '$healthy',
            sub: 'stock position stable',
            accent: C.safeMid,
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _IKpiCard(
            label: 'Reorder Gap',
            value: reorderGap.toStringAsFixed(0),
            sub: 'units below target levels',
            accent: reorderGap > 0 ? C.warnMid : C.infoMid,
            icon: Icons.trending_down_outlined,
          ),
        ),
      ],
    );
  }
}

class _IKpiCard extends StatelessWidget {
  const _IKpiCard({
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

class _InventoryToolbar extends StatelessWidget {
  const _InventoryToolbar({
    required this.search,
    required this.filter,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onAdd,
  });

  final String search;
  final _InventoryFilter filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<_InventoryFilter> onFilterChanged;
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
                hintText: 'Search by item, category or unit...',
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
              children:
                  _InventoryFilter.values.map((entry) {
                    final selected = filter == entry;
                    final label = switch (entry) {
                      _InventoryFilter.all => 'All',
                      _InventoryFilter.lowStock => 'Low Stock',
                      _InventoryFilter.rawMaterial => 'Raw Material',
                      _InventoryFilter.fuel => 'Fuel',
                      _InventoryFilter.finishedGoods => 'Finished Goods',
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
          icon: const Icon(Icons.add_box_outlined, size: 18),
          label: const Text('Add Item'),
        ),
      ],
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({
    required this.item,
    required this.state,
    required this.onAdjust,
    required this.onEdit,
    required this.onDelete,
  });

  final InventoryItem item;
  final AppState state;
  final VoidCallback onAdjust;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isLow = item.stock <= item.reorderLevel;
    final target = [
      item.reorderLevel * 3,
      item.stock,
      1.0,
    ].reduce((a, b) => a > b ? a : b);
    final stockFraction = (item.stock / target).clamp(0.0, 1.0);
    final delta = item.stock - item.reorderLevel;
    final (accent, bg, border, icon) = _styleForCategory(item.category, isLow);
    final positionText =
        isLow
            ? '${(item.reorderLevel - item.stock).toStringAsFixed(0)} ${item.unit} below reorder'
            : '${delta.toStringAsFixed(0)} ${item.unit} buffer above reorder';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isLow ? C.dangerBdr : const Color(0xFFE7D8C7),
        ),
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
            child: Icon(icon, color: accent, size: 24),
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
                        item.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2C2C2A),
                        ),
                      ),
                    ),
                    _IPill(
                      label: isLow ? 'Low Stock' : 'Healthy',
                      color: isLow ? C.danger : C.safe,
                      bg: isLow ? C.dangerBg : C.safeBg,
                      border: isLow ? C.dangerBdr : C.safeBdr,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888780),
                  ),
                ),
                Text(
                  'Tracked in ${item.unit}',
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
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STOCK POSITION',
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
                    value: stockFraction,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFF3E1C5),
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  positionText,
                  style: TextStyle(
                    fontSize: 11,
                    color: isLow ? C.danger : accent,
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
                  'LEVELS',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: .6,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${item.stock.toStringAsFixed(0)} ${item.unit}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                Text(
                  'Reorder at ${item.reorderLevel.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF888780),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: border.withOpacity(.35),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border),
                ),
                child: Text(
                  _inventoryShareLabel(state, item),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: onAdjust,
                style: FilledButton.styleFrom(
                  backgroundColor: C.brown700,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.add_chart_outlined, size: 16),
                label: const Text('Adjust'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _IIconBtn(
                    icon: Icons.edit_outlined,
                    color: C.brown700,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 4),
                  _IIconBtn(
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

  static (Color, Color, Color, IconData) _styleForCategory(
    String category,
    bool isLow,
  ) {
    switch (category) {
      case 'Raw Material':
        return (C.warnMid, C.warnBg, C.warnBdr, Icons.terrain_outlined);
      case 'Fuel':
        return (
          isLow ? C.danger : const Color(0xFF6C6258),
          isLow ? C.dangerBg : const Color(0xFFF1EFE8),
          isLow ? C.dangerBdr : const Color(0xFFDDD6CE),
          Icons.local_fire_department_outlined,
        );
      case 'Finished Goods':
        return (
          isLow ? C.danger : C.safeMid,
          isLow ? C.dangerBg : C.safeBg,
          isLow ? C.dangerBdr : C.safeBdr,
          Icons.inventory_2_outlined,
        );
      default:
        return (C.infoMid, C.infoBg, C.infoBdr, Icons.widgets_outlined);
    }
  }

  static String _inventoryShareLabel(AppState state, InventoryItem item) {
    final totalStock = state.inventory.fold<double>(
      0,
      (sum, entry) => sum + entry.stock,
    );
    if (totalStock <= 0) {
      return '0% share';
    }
    final percent = ((item.stock / totalStock) * 100).clamp(0, 100);
    return '${percent.toStringAsFixed(0)}% share';
  }
}

class _IPill extends StatelessWidget {
  const _IPill({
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

class _IIconBtn extends StatelessWidget {
  const _IIconBtn({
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

class _EmptyInventory extends StatelessWidget {
  const _EmptyInventory({required this.filter, required this.search});

  final _InventoryFilter filter;
  final String search;

  @override
  Widget build(BuildContext context) {
    final message =
        search.isNotEmpty
            ? 'No inventory items match "$search"'
            : switch (filter) {
              _InventoryFilter.all => 'No inventory items added yet',
              _InventoryFilter.lowStock => 'No low stock items right now',
              _InventoryFilter.rawMaterial =>
                'No raw material items in inventory',
              _InventoryFilter.fuel => 'No fuel items in inventory',
              _InventoryFilter.finishedGoods =>
                'No finished goods items in inventory',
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
          Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey[300]),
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
