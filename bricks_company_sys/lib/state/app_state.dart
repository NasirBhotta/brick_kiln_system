import 'package:bricks_company_sys/data/sample_data.dart';
import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/models/enums.dart';

class AppState {
  AppState()
    : users = SampleData.users,
      workers = SampleData.workers(),
      inventory = SampleData.inventory(),
      productionEntries = SampleData.productionEntries(),
      attendanceEntries = SampleData.attendanceEntries(),
      loanEntries = SampleData.loanEntries(),
      purchaseEntries = SampleData.purchaseEntries(),
      salesInvoices = SampleData.salesInvoices(),
      debtors = SampleData.debtors(),
      payrollRuns = SampleData.payrollRuns() {
    ensureSystemInventoryItems();
  }

  static const coalItemName = 'Coal';
  static const firstQualityBrickItemName = 'First Quality Brick';
  static const secondQualityBrickItemName = 'Second Quality Brick';
  static const protectedInventoryItemNames = {
    coalItemName,
    firstQualityBrickItemName,
    secondQualityBrickItemName,
  };

  final List<AppUser> users;
  final List<WorkerProfile> workers;
  final List<InventoryItem> inventory;
  final List<ProductionEntry> productionEntries;
  final List<AttendanceEntry> attendanceEntries;
  final List<LoanEntry> loanEntries;
  final List<PurchaseEntry> purchaseEntries;
  final List<SalesInvoice> salesInvoices;
  final List<DebtorProfile> debtors;
  final List<PayrollRun> payrollRuns;

  double get totalSalesValue =>
      salesInvoices.fold<double>(0, (sum, entry) => sum + entry.total);

  double get totalReceivables =>
      salesInvoices.fold<double>(0, (sum, entry) => sum + entry.pending);

  double get totalCashCollected =>
      salesInvoices.fold<double>(0, (sum, entry) => sum + entry.paidAmount);

  double get totalPurchasesValue =>
      purchaseEntries.fold<double>(0, (sum, entry) => sum + entry.total);

  double get totalWorkerLoanExposure =>
      workers.fold<double>(0, (sum, worker) => sum + worker.advanceBalance);

  double get totalPayrollGross {
    return workers.fold<double>(0, (sum, worker) {
      return sum + (productionForWorker(worker.name) * worker.pieceRate);
    });
  }

  double get totalPayrollDeductions {
    return workers.fold<double>(0, (sum, worker) {
      final gross = productionForWorker(worker.name) * worker.pieceRate;
      final deduction =
          worker.advanceBalance > gross * 0.3
              ? gross * 0.3
              : worker.advanceBalance;
      return sum + deduction;
    });
  }

  double get totalPayrollNet => totalPayrollGross - totalPayrollDeductions;

  double get estimatedOperatingProfit =>
      totalSalesValue - totalPurchasesValue - totalPayrollGross;

  double get estimatedCashPosition =>
      totalCashCollected - totalPurchasesValue - totalPayrollNet;

  double get grossMarginPercent {
    if (totalSalesValue == 0) {
      return 0;
    }
    return (estimatedOperatingProfit / totalSalesValue) * 100;
  }

  List<DebtorProfile> get highRiskDebtors {
    final items = [...debtors];
    items.sort((a, b) => b.outstandingBalance.compareTo(a.outstandingBalance));
    return items.take(3).toList();
  }

  DateTime get _today => DateTime.now();

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _inRange(DateTime value, ReportRange range) {
    switch (range) {
      case ReportRange.daily:
        return _sameDay(value, _today);
      case ReportRange.weekly:
        final start = _today.subtract(Duration(days: _today.weekday - 1));
        final end = start.add(const Duration(days: 6));
        return !value.isBefore(DateTime(start.year, start.month, start.day)) &&
            !value.isAfter(DateTime(end.year, end.month, end.day, 23, 59, 59));
      case ReportRange.monthly:
        return value.year == _today.year && value.month == _today.month;
      case ReportRange.yearly:
        return value.year == _today.year;
    }
  }

  String rangeLabel(ReportRange range) {
    switch (range) {
      case ReportRange.daily:
        return 'Daily';
      case ReportRange.weekly:
        return 'Weekly';
      case ReportRange.monthly:
        return 'Monthly';
      case ReportRange.yearly:
        return 'Yearly';
    }
  }

  List<ProductionEntry> filteredProductionEntries(ReportRange range) {
    return productionEntries
        .where((entry) => _inRange(entry.date, range))
        .toList();
  }

  List<SalesInvoice> filteredSalesInvoices(ReportRange range) {
    return salesInvoices.where((entry) => _inRange(entry.date, range)).toList();
  }

  List<PurchaseEntry> filteredPurchaseEntries(ReportRange range) {
    return purchaseEntries
        .where((entry) => _inRange(entry.date, range))
        .toList();
  }

  List<AttendanceEntry> filteredAttendanceEntries(ReportRange range) {
    return attendanceEntries
        .where((entry) => _inRange(entry.date, range))
        .toList();
  }

  double salesForRange(ReportRange range) {
    return filteredSalesInvoices(
      range,
    ).fold<double>(0, (sum, entry) => sum + entry.total);
  }

  double collectionsForRange(ReportRange range) {
    return filteredSalesInvoices(
      range,
    ).fold<double>(0, (sum, entry) => sum + entry.paidAmount);
  }

  double purchasesForRange(ReportRange range) {
    return filteredPurchaseEntries(
      range,
    ).fold<double>(0, (sum, entry) => sum + entry.total);
  }

  int productionForRange(ReportRange range) {
    return filteredProductionEntries(
      range,
    ).fold<int>(0, (sum, entry) => sum + entry.quantity);
  }

  int presentWorkersForRange(ReportRange range) {
    return filteredAttendanceEntries(
      range,
    ).where((entry) => entry.present).length;
  }

  double grossPayrollForRange(ReportRange range) {
    final entries = filteredProductionEntries(range);
    final names = entries.map((entry) => entry.workerName).toSet();
    var total = 0.0;
    for (final name in names) {
      final workerMatch = workers.where((item) => item.name == name).toList();
      if (workerMatch.isEmpty) {
        continue;
      }
      final worker = workerMatch.first;
      final qty = entries
          .where((entry) => entry.workerName == name)
          .fold<int>(0, (sum, entry) => sum + entry.quantity);
      total += qty * worker.pieceRate;
    }
    return total;
  }

  void addPayrollRun(PayrollRun run) {
    payrollRuns.insert(0, run);
  }

  double get fuelCostEstimate {
    ensureSystemInventoryItems();
    final coalPurchases =
        purchaseEntries.where((entry) => entry.itemName == coalItemName).toList();
    if (coalPurchases.isEmpty) {
      return 0;
    }
    final totalCoalQty = coalPurchases.fold<double>(
      0,
      (sum, entry) => sum + entry.quantity,
    );
    if (totalCoalQty == 0) {
      return 0;
    }
    final averageCoalRate =
        coalPurchases.fold<double>(0, (sum, entry) => sum + entry.total) /
        totalCoalQty;
    final totalFuelUsed = productionEntries.fold<double>(
      0,
      (sum, entry) => sum + entry.fuelKg,
    );
    return totalFuelUsed * averageCoalRate;
  }

  bool isProtectedInventoryItemName(String name) {
    return protectedInventoryItemNames.contains(name);
  }

  void ensureSystemInventoryItems() {
    _ensureInventoryRecord(
      name: coalItemName,
      unit: 'kg',
      category: 'Fuel',
      reorderLevel: 2500,
    );
    _ensureInventoryRecord(
      name: firstQualityBrickItemName,
      unit: 'pieces',
      category: 'Finished Goods',
      reorderLevel: 50000,
    );
    _ensureInventoryRecord(
      name: secondQualityBrickItemName,
      unit: 'pieces',
      category: 'Finished Goods',
      reorderLevel: 10000,
    );
  }

  double itemStock(String itemName) {
    ensureSystemInventoryItems();
    final item = inventory.where((entry) => entry.name == itemName).toList();
    return item.isEmpty ? 0 : item.first.stock;
  }

  void adjustStock(String itemName, double delta) {
    ensureSystemInventoryItems();
    final item = inventory.firstWhere(
      (entry) => entry.name == itemName,
      orElse:
          () => _ensureInventoryRecord(
            name: itemName,
            unit: 'pieces',
            category: 'General',
            reorderLevel: 0,
          ),
    );
    item.stock += delta;
  }

  double averageFuelPerFiring() {
    final firingEntries =
        productionEntries
            .where((entry) => entry.processType == ProcessType.firing)
            .toList();
    if (firingEntries.isEmpty) {
      return 0;
    }
    final totalFuel = firingEntries.fold<double>(
      0,
      (sum, entry) => sum + entry.fuelKg,
    );
    return totalFuel / firingEntries.length;
  }

  int productionForWorker(String workerName) {
    return productionEntries
        .where((entry) => entry.workerName == workerName)
        .fold<int>(0, (sum, entry) => sum + entry.quantity);
  }

  List<Module> modulesForRole(AppRole role) {
    switch (role) {
      case AppRole.owner:
        return Module.values;
      case AppRole.manager:
        return const [
          Module.dashboard,
          Module.workers,
          Module.inventory,
          Module.production,
          Module.attendance,
          Module.payroll,
          Module.reports,
        ];
      case AppRole.foreman:
        return const [
          Module.dashboard,
          Module.production,
          Module.attendance,
          Module.payroll,
        ];
      case AppRole.accountant:
        return const [
          Module.dashboard,
          Module.inventory,
          Module.sales,
          Module.finance,
          Module.reports,
        ];
      case AppRole.worker:
        return const [Module.dashboard, Module.attendance, Module.payroll];
    }
  }

  InventoryItem _ensureInventoryRecord({
    required String name,
    required String unit,
    required String category,
    required double reorderLevel,
  }) {
    final existing = inventory.where((item) => item.name == name).toList();
    if (existing.isNotEmpty) {
      existing.first.unit = unit;
      existing.first.category = category;
      if (existing.first.reorderLevel <= 0) {
        existing.first.reorderLevel = reorderLevel;
      }
      return existing.first;
    }

    final item = InventoryItem(
      name: name,
      unit: unit,
      category: category,
      stock: 0,
      reorderLevel: reorderLevel,
    );
    inventory.add(item);
    return item;
  }
}
