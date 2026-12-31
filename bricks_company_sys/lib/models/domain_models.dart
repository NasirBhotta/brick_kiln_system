import 'package:bricks_company_sys/models/enums.dart';

class AppUser {
  const AppUser({required this.name, required this.role, required this.pin});

  final String name;
  final AppRole role;
  final String pin;
}

class WorkerProfile {
  WorkerProfile({
    required this.name,
    required this.job,
    required this.cnic,
    required this.pieceRate,
    required this.active,
    required this.advanceBalance,
  });

  String name;
  String job;
  String cnic;
  double pieceRate;
  bool active;
  double advanceBalance;
}

class InventoryItem {
  InventoryItem({
    required this.name,
    required this.unit,
    required this.category,
    required this.stock,
    required this.reorderLevel,
  });

  String name;
  String unit;
  String category;
  double stock;
  double reorderLevel;
}

class ProductionEntry {
  ProductionEntry({
    required this.date,
    required this.workerName,
    required this.processType,
    required this.quantity,
    required this.kilnLine,
    required this.fuelKg,
  });

  DateTime date;
  String workerName;
  ProcessType processType;
  int quantity;
  String kilnLine;
  double fuelKg;
}

class AttendanceEntry {
  AttendanceEntry({
    required this.date,
    required this.workerName,
    required this.present,
  });

  final DateTime date;
  final String workerName;
  final bool present;
}

class LoanEntry {
  LoanEntry({
    required this.date,
    required this.workerName,
    required this.amount,
    required this.purpose,
  });

  final DateTime date;
  final String workerName;
  final double amount;
  final String purpose;
}

class PurchaseEntry {
  PurchaseEntry({
    required this.date,
    required this.supplier,
    required this.itemName,
    required this.quantity,
    required this.unitCost,
  });

  final DateTime date;
  final String supplier;
  final String itemName;
  final double quantity;
  final double unitCost;

  double get total => quantity * unitCost;
}

class SalesInvoice {
  SalesInvoice({
    required this.date,
    required this.customer,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.paidAmount,
    required this.vehicle,
  });

  DateTime date;
  String customer;
  String itemName;
  double quantity;
  double unitPrice;
  double paidAmount;
  String vehicle;

  double get total => quantity * unitPrice;
  double get pending => total - paidAmount;
}

class DebtorProfile {
  DebtorProfile({
    required this.name,
    required this.contact,
    required this.city,
    required this.creditLimit,
    required this.outstandingBalance,
    required this.overdueDays,
    required this.riskLevel,
  });

  final String name;
  final String contact;
  final String city;
  final double creditLimit;
  double outstandingBalance;
  final int overdueDays;
  final String riskLevel;
}

class TrendPoint {
  const TrendPoint({required this.label, required this.value});

  final String label;
  final double value;
}

class PayrollRun {
  PayrollRun({
    required this.periodLabel,
    required this.startDate,
    required this.endDate,
    required this.paymentDate,
    required this.paymentMethod,
    required this.totalGross,
    required this.totalDeductions,
    required this.totalNet,
    required this.status,
  });

  final String periodLabel;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime paymentDate;
  final String paymentMethod;
  final double totalGross;
  final double totalDeductions;
  final double totalNet;
  final String status;
}
