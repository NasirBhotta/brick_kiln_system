import 'package:bricks_company_sys/models/domain_models.dart';
import 'package:bricks_company_sys/models/enums.dart';

class SampleData {
  static const users = [
    AppUser(name: 'Haji Imran', role: AppRole.owner, pin: '1111'),
    AppUser(name: 'Munshi Aslam', role: AppRole.manager, pin: '2222'),
    AppUser(name: 'Jamadar Bilal', role: AppRole.foreman, pin: '3333'),
    AppUser(name: 'Accountant Sana', role: AppRole.accountant, pin: '4444'),
    AppUser(name: 'Ali Pathera', role: AppRole.worker, pin: '5555'),
  ];

  static List<WorkerProfile> workers() => [
    WorkerProfile(
      name: 'Ali Pathera',
      job: 'Pathera',
      cnic: '35202-1234567-1',
      pieceRate: 0.96,
      active: true,
      advanceBalance: 2200,
    ),
    WorkerProfile(
      name: 'Aisha Bibi',
      job: 'Nikasi Helper',
      cnic: '35202-7654321-8',
      pieceRate: 0.82,
      active: true,
      advanceBalance: 1200,
    ),
    WorkerProfile(
      name: 'Bilal Loader',
      job: 'Kachi Carrier',
      cnic: '35201-4444444-4',
      pieceRate: 0.74,
      active: true,
      advanceBalance: 400,
    ),
    WorkerProfile(
      name: 'Shahbaz Firing',
      job: 'Jalayee',
      cnic: '35201-8888888-2',
      pieceRate: 1.10,
      active: true,
      advanceBalance: 0,
    ),
  ];

  static List<InventoryItem> inventory() => [
    InventoryItem(
      name: 'Clay',
      unit: 'tons',
      category: 'Raw Material',
      stock: 120,
      reorderLevel: 40,
    ),
    InventoryItem(
      name: 'Coal',
      unit: 'kg',
      category: 'Fuel',
      stock: 8600,
      reorderLevel: 2500,
    ),
    InventoryItem(
      name: 'First Quality Brick',
      unit: 'pieces',
      category: 'Finished Goods',
      stock: 185000,
      reorderLevel: 50000,
    ),
    InventoryItem(
      name: 'Second Quality Brick',
      unit: 'pieces',
      category: 'Finished Goods',
      stock: 37000,
      reorderLevel: 10000,
    ),
  ];

  static List<ProductionEntry> productionEntries() => [
    ProductionEntry(
      date: DateTime(2026, 4, 20),
      workerName: 'Ali Pathera',
      processType: ProcessType.pathai,
      quantity: 4200,
      kilnLine: 'Line 1',
      fuelKg: 0,
    ),
    ProductionEntry(
      date: DateTime(2026, 4, 20),
      workerName: 'Bilal Loader',
      processType: ProcessType.kachiBharai,
      quantity: 3000,
      kilnLine: 'Line 2',
      fuelKg: 0,
    ),
    ProductionEntry(
      date: DateTime(2026, 4, 19),
      workerName: 'Shahbaz Firing',
      processType: ProcessType.firing,
      quantity: 18000,
      kilnLine: 'Line 2',
      fuelKg: 1350,
    ),
    ProductionEntry(
      date: DateTime(2026, 4, 18),
      workerName: 'Aisha Bibi',
      processType: ProcessType.nikasi,
      quantity: 8600,
      kilnLine: 'Line 1',
      fuelKg: 0,
    ),
  ];

  static List<AttendanceEntry> attendanceEntries() => [
    AttendanceEntry(
      date: DateTime(2026, 4, 20),
      workerName: 'Ali Pathera',
      present: true,
    ),
    AttendanceEntry(
      date: DateTime(2026, 4, 20),
      workerName: 'Aisha Bibi',
      present: true,
    ),
    AttendanceEntry(
      date: DateTime(2026, 4, 20),
      workerName: 'Bilal Loader',
      present: true,
    ),
    AttendanceEntry(
      date: DateTime(2026, 4, 20),
      workerName: 'Shahbaz Firing',
      present: false,
    ),
  ];

  static List<LoanEntry> loanEntries() => [
    LoanEntry(
      date: DateTime(2026, 4, 14),
      workerName: 'Ali Pathera',
      amount: 1000,
      purpose: 'Family medical expense',
    ),
    LoanEntry(
      date: DateTime(2026, 4, 17),
      workerName: 'Aisha Bibi',
      amount: 500,
      purpose: 'Groceries',
    ),
  ];

  static List<PurchaseEntry> purchaseEntries() => [
    PurchaseEntry(
      date: DateTime(2026, 4, 18),
      supplier: 'Punjab Coal Traders',
      itemName: 'Coal',
      quantity: 1500,
      unitCost: 48,
    ),
    PurchaseEntry(
      date: DateTime(2026, 4, 17),
      supplier: 'Ravi Clay Movers',
      itemName: 'Clay',
      quantity: 25,
      unitCost: 3200,
    ),
  ];

  static List<SalesInvoice> salesInvoices() => [
    SalesInvoice(
      date: DateTime(2026, 4, 20),
      customer: 'Al Noor Builders',
      itemName: 'First Quality Brick',
      quantity: 12000,
      unitPrice: 15.5,
      paidAmount: 90000,
      vehicle: 'LEA-1245',
    ),
    SalesInvoice(
      date: DateTime(2026, 4, 18),
      customer: 'Rahim Construction',
      itemName: 'Second Quality Brick',
      quantity: 5000,
      unitPrice: 10.2,
      paidAmount: 30000,
      vehicle: 'BWP-2201',
    ),
  ];

  static List<DebtorProfile> debtors() => [
    DebtorProfile(
      name: 'Al Noor Builders',
      contact: '0300-5557788',
      city: 'Lahore',
      creditLimit: 200000,
      outstandingBalance: 96000,
      overdueDays: 8,
      riskLevel: 'Medium',
    ),
    DebtorProfile(
      name: 'Rahim Construction',
      contact: '0301-8833991',
      city: 'Kasur',
      creditLimit: 120000,
      outstandingBalance: 21000,
      overdueDays: 2,
      riskLevel: 'Low',
    ),
    DebtorProfile(
      name: 'Bismillah Developers',
      contact: '0302-9911772',
      city: 'Sheikhupura',
      creditLimit: 175000,
      outstandingBalance: 142000,
      overdueDays: 21,
      riskLevel: 'High',
    ),
  ];

  static List<PayrollRun> payrollRuns() => [
    PayrollRun(
      periodLabel: 'April 2026 - Week 2',
      startDate: DateTime(2026, 4, 8),
      endDate: DateTime(2026, 4, 14),
      paymentDate: DateTime(2026, 4, 15),
      paymentMethod: 'Cash',
      totalGross: 28500,
      totalDeductions: 4300,
      totalNet: 24200,
      status: 'Paid',
    ),
  ];

  static const productionTrend = [
    TrendPoint(label: 'Mon', value: 18000),
    TrendPoint(label: 'Tue', value: 22000),
    TrendPoint(label: 'Wed', value: 21000),
    TrendPoint(label: 'Thu', value: 26000),
    TrendPoint(label: 'Fri', value: 24000),
    TrendPoint(label: 'Sat', value: 28000),
  ];

  static const financeTrend = [
    TrendPoint(label: 'Jan', value: 5.4),
    TrendPoint(label: 'Feb', value: 6.1),
    TrendPoint(label: 'Mar', value: 5.9),
    TrendPoint(label: 'Apr', value: 6.7),
    TrendPoint(label: 'May', value: 7.2),
    TrendPoint(label: 'Jun', value: 7.0),
  ];
}
