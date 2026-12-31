import 'package:bricks_company_sys/app.dart';
import 'package:bricks_company_sys/models/enums.dart';
import 'package:flutter/material.dart';

class AppText {
  const AppText(this.language);

  final Language language;

  String t(String english, String urdu) {
    return language == Language.english ? english : urdu;
  }

  String moduleLabel(Module module) {
    switch (module) {
      case Module.dashboard:
        return t('Dashboard', 'Dashboard Urdu');
      case Module.workers:
        return t('Workers', 'Workers Urdu');
      case Module.inventory:
        return t('Inventory', 'Inventory Urdu');
      case Module.production:
        return t('Production', 'Production Urdu');
      case Module.attendance:
        return t('Attendance', 'Attendance Urdu');
      case Module.payroll:
        return t('Payroll', 'Payroll Urdu');
      case Module.sales:
        return t('Sales', 'Sales Urdu');
      case Module.finance:
        return t('Finance', 'Finance Urdu');
      case Module.reports:
        return t('Reports', 'Reports Urdu');
    }
  }

  String roleLabel(AppRole role) {
    switch (role) {
      case AppRole.owner:
        return t('Owner', 'Owner Urdu');
      case AppRole.manager:
        return t('Manager', 'Manager Urdu');
      case AppRole.foreman:
        return t('Foreman', 'Foreman Urdu');
      case AppRole.accountant:
        return t('Accountant', 'Accountant Urdu');
      case AppRole.worker:
        return t('Worker', 'Worker Urdu');
    }
  }

  String processLabel(ProcessType type) {
    switch (type) {
      case ProcessType.pathai:
        return t('Pathai', 'Pathai Urdu');
      case ProcessType.drying:
        return t('Drying', 'Drying Urdu');
      case ProcessType.kachiBharai:
        return t('Kachi Bharai', 'Kachi Bharai Urdu');
      case ProcessType.firing:
        return t('Jalayee', 'Jalayee Urdu');
      case ProcessType.nikasi:
        return t('Nikasi', 'Nikasi Urdu');
    }
  }

  IconData moduleIcon(Module module) {
    switch (module) {
      case Module.dashboard:
        return Icons.dashboard_outlined;
      case Module.workers:
        return Icons.people_alt_outlined;
      case Module.inventory:
        return Icons.inventory_2_outlined;
      case Module.production:
        return Icons.factory_outlined;
      case Module.attendance:
        return Icons.event_available_outlined;
      case Module.payroll:
        return Icons.payments_outlined;
      case Module.sales:
        return Icons.receipt_long_outlined;
      case Module.finance:
        return Icons.account_balance_wallet_outlined;
      case Module.reports:
        return Icons.analytics_outlined;
    }
  }

  IconData processIcon(ProcessType type) {
    switch (type) {
      case ProcessType.pathai:
        return Icons.grid_view_rounded;
      case ProcessType.drying:
        return Icons.wb_sunny_outlined;
      case ProcessType.kachiBharai:
        return Icons.move_down_outlined;
      case ProcessType.firing:
        return Icons.local_fire_department_outlined;
      case ProcessType.nikasi:
        return Icons.outbox_outlined;
    }
  }
}

String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String formatRs(double value) {
  return 'Rs. ${value.toStringAsFixed(0)}';
}
