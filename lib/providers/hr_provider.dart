import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/database_helper.dart';
import '../l10n/app_localizations.dart';
import '../models/attendance.dart';
import '../models/department.dart';
import '../models/employee.dart';
import '../models/leave_request.dart';
import '../models/payroll.dart';

class HrProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  bool isLoading = true;
  String? errorMessage;

  List<Employee> employees = [];
  List<Department> departments = [];
  List<AttendanceRecord> attendanceForSelectedDate = [];
  List<PayrollRecord> payrollForSelectedMonth = [];
  List<LeaveRequest> leaves = [];

  DateTime selectedDate = DateTime.now();
  String selectedMonthKey =
      DateFormat('yyyy-MM', 'en_US').format(DateTime.now());

  String companyName = 'HR Pulse Co.';
  String currencySymbol = '\$';
  ThemeMode themeMode = ThemeMode.light;
  String languageCode = 'en';

  Locale get locale => Locale(languageCode);
  bool get isArabic => languageCode == 'ar';

  String get selectedDateKey =>
      DateFormat('yyyy-MM-dd', 'en_US').format(selectedDate);
  String get databasePath => _db.databasePath;

  /// Always formats numbers with English/Western digits (0-9).
  String formatMoney(double amount) {
    final formatter = NumberFormat('#,##0.##', 'en_US');
    return '$currencySymbol${formatter.format(amount)}';
  }

  String formatNumber(num value) {
    return NumberFormat('#,##0.##', 'en_US').format(value);
  }

  String formatReadableDate(DateTime date) {
    final formatted = DateFormat(
      'EEEE, MMM d, yyyy',
      isArabic ? 'ar' : 'en_US',
    ).format(date);
    return AppLocalizations.toEnglishDigits(formatted);
  }

  Future<void> init() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final settings = await _db.getSettings();
      companyName = settings['company_name'] ?? 'HR Pulse Co.';
      currencySymbol = settings['currency_symbol'] ?? '\$';
      themeMode =
          (settings['theme_mode'] == 'dark') ? ThemeMode.dark : ThemeMode.light;
      languageCode = settings['language'] == 'ar' ? 'ar' : 'en';

      await _refreshAll();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _refreshAll() async {
    employees = await _db.getEmployees();
    departments = await _db.getDepartments();
    attendanceForSelectedDate = await _db.getAttendanceForDate(selectedDateKey);
    payrollForSelectedMonth = await _db.getPayrollForMonth(selectedMonthKey);
    leaves = await _db.getLeaves();
  }

  // Settings actions
  Future<void> toggleTheme() async {
    themeMode =
        themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await _db.setSetting(
        'theme_mode', themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    final normalized = code == 'ar' ? 'ar' : 'en';
    if (languageCode == normalized) return;
    languageCode = normalized;
    await _db.setSetting('language', normalized);
    notifyListeners();
  }

  Future<void> updateCompanyName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    companyName = trimmed;
    await _db.setSetting('company_name', trimmed);
    notifyListeners();
  }

  Future<void> updateCurrency(String symbol) async {
    currencySymbol = symbol;
    await _db.setSetting('currency_symbol', symbol);
    notifyListeners();
  }

  // Employee actions
  Employee? employeeById(int id) {
    for (final e in employees) {
      if (e.id == id) return e;
    }
    return null;
  }

  String generateNextEmployeeCode() {
    var maxNum = 1000;
    for (final e in employees) {
      final digits = RegExp(r'\d+').firstMatch(e.code)?.group(0);
      if (digits != null) {
        final val = int.tryParse(digits) ?? 0;
        if (val > maxNum) maxNum = val;
      }
    }
    return 'EMP-${maxNum + 1}';
  }

  Future<void> addEmployee(Employee employee) async {
    await _db.insertEmployee(employee);
    await _refreshAll();
    notifyListeners();
  }

  Future<void> updateEmployee(Employee employee) async {
    await _db.updateEmployee(employee);
    await _refreshAll();
    notifyListeners();
  }

  Future<void> deleteEmployee(int id) async {
    await _db.deleteEmployee(id);
    await _refreshAll();
    notifyListeners();
  }

  // Department actions
  Future<void> addDepartment(Department dept) async {
    await _db.insertDepartment(dept);
    departments = await _db.getDepartments();
    notifyListeners();
  }

  Future<void> deleteDepartment(int id) async {
    await _db.deleteDepartment(id);
    departments = await _db.getDepartments();
    notifyListeners();
  }

  // Attendance actions
  Future<void> setAttendanceDate(DateTime date) async {
    selectedDate = date;
    attendanceForSelectedDate = await _db.getAttendanceForDate(selectedDateKey);
    notifyListeners();
  }

  AttendanceRecord? attendanceForEmployee(int employeeId) {
    for (final a in attendanceForSelectedDate) {
      if (a.employeeId == employeeId) return a;
    }
    return null;
  }

  Future<void> markAttendance({
    required int employeeId,
    required String status,
    String? checkIn,
    String? checkOut,
    String? note,
  }) async {
    final existing = attendanceForEmployee(employeeId);
    final nowTime = DateFormat('HH:mm', 'en_US').format(DateTime.now());
    final resolvedIn = (status == 'Absent' || status == 'On Leave')
        ? null
        : (checkIn ?? existing?.checkIn ?? nowTime);
    final resolvedOut = (status == 'Absent' || status == 'On Leave')
        ? null
        : (checkOut ?? existing?.checkOut);

    await _db.upsertAttendance(
      AttendanceRecord(
        id: existing?.id,
        employeeId: employeeId,
        date: selectedDateKey,
        status: status,
        checkIn: resolvedIn,
        checkOut: resolvedOut,
        note: note ?? existing?.note,
      ),
    );
    attendanceForSelectedDate = await _db.getAttendanceForDate(selectedDateKey);
    notifyListeners();
  }

  Future<void> markAllPresent() async {
    for (final e in employees) {
      if (e.id == null || e.status == 'Terminated') continue;
      final existing = attendanceForEmployee(e.id!);
      if (existing?.status == 'On Leave') continue;
      await _db.upsertAttendance(
        AttendanceRecord(
          id: existing?.id,
          employeeId: e.id!,
          date: selectedDateKey,
          status: 'Present',
          checkIn: existing?.checkIn ?? '09:00',
          checkOut: existing?.checkOut ?? '17:00',
        ),
      );
    }
    attendanceForSelectedDate = await _db.getAttendanceForDate(selectedDateKey);
    notifyListeners();
  }

  // Payroll actions
  Future<void> setPayrollMonth(String monthKey) async {
    selectedMonthKey = monthKey;
    payrollForSelectedMonth = await _db.getPayrollForMonth(selectedMonthKey);
    notifyListeners();
  }

  PayrollRecord? payrollForEmployee(int employeeId) {
    for (final r in payrollForSelectedMonth) {
      if (r.employeeId == employeeId) return r;
    }
    return null;
  }

  Future<void> generateMonthlyPayroll() async {
    for (final e in employees) {
      if (e.id == null || e.status == 'Terminated') continue;
      final existing = payrollForEmployee(e.id!);
      if (existing != null) continue;
      await _db.upsertPayroll(
        PayrollRecord(
          employeeId: e.id!,
          monthKey: selectedMonthKey,
          baseSalary: e.baseSalary,
          bonus: 0,
          deductions: 0,
          status: 'Pending',
        ),
      );
    }
    payrollForSelectedMonth = await _db.getPayrollForMonth(selectedMonthKey);
    notifyListeners();
  }

  Future<void> savePayrollRecord(PayrollRecord record) async {
    await _db.upsertPayroll(record);
    payrollForSelectedMonth = await _db.getPayrollForMonth(selectedMonthKey);
    notifyListeners();
  }

  Future<void> markAllPayrollPaid() async {
    final today = DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now());
    for (final r in payrollForSelectedMonth) {
      if (r.status != 'Paid') {
        await _db.upsertPayroll(r.copyWith(status: 'Paid', paidDate: today));
      }
    }
    payrollForSelectedMonth = await _db.getPayrollForMonth(selectedMonthKey);
    notifyListeners();
  }

  // Leave actions
  Future<void> addLeave(LeaveRequest request) async {
    await _db.insertLeave(request);
    leaves = await _db.getLeaves();
    notifyListeners();
  }

  Future<void> updateLeaveStatus(int id, String status) async {
    await _db.updateLeaveStatus(id, status);
    leaves = await _db.getLeaves();
    notifyListeners();
  }

  Future<void> deleteLeave(int id) async {
    await _db.deleteLeave(id);
    leaves = await _db.getLeaves();
    notifyListeners();
  }

  // Computed metrics
  int get totalEmployees =>
      employees.where((e) => e.status != 'Terminated').length;

  int get presentCount => attendanceForSelectedDate
      .where((a) =>
          a.status == 'Present' || a.status == 'Remote' || a.status == 'Late')
      .length;

  int get absentCount =>
      attendanceForSelectedDate.where((a) => a.status == 'Absent').length;

  int get lateCount =>
      attendanceForSelectedDate.where((a) => a.status == 'Late').length;

  int get remoteCount =>
      attendanceForSelectedDate.where((a) => a.status == 'Remote').length;

  int get onLeaveCount =>
      attendanceForSelectedDate.where((a) => a.status == 'On Leave').length;

  double get attendanceRate {
    if (totalEmployees == 0) return 0;
    return (presentCount / totalEmployees) * 100;
  }

  double get monthlyPayrollTotal {
    if (payrollForSelectedMonth.isNotEmpty) {
      return payrollForSelectedMonth.fold(0.0, (sum, r) => sum + r.netSalary);
    }
    return employees
        .where((e) => e.status != 'Terminated')
        .fold(0.0, (sum, e) => sum + e.baseSalary);
  }

  int get pendingLeavesCount =>
      leaves.where((l) => l.status == 'Pending').length;

  Map<String, int> get departmentHeadcount {
    final map = <String, int>{};
    for (final e in employees) {
      if (e.status == 'Terminated') continue;
      map[e.department] = (map[e.department] ?? 0) + 1;
    }
    return map;
  }

  // Export CSV reports locally
  Future<String> exportPayrollCsv() async {
    final buffer = StringBuffer();
    buffer.writeln(
        'Employee Code,Employee Name,Department,Month,Base Salary,Bonus,Deductions,Net Salary,Status,Paid Date');
    for (final r in payrollForSelectedMonth) {
      final emp = employeeById(r.employeeId);
      final name = _csvEscape(emp?.fullName ?? 'Unknown');
      final code = _csvEscape(emp?.code ?? '');
      final dept = _csvEscape(emp?.department ?? '');
      buffer.writeln(
        '$code,$name,$dept,${r.monthKey},${r.baseSalary.toStringAsFixed(2)},${r.bonus.toStringAsFixed(2)},${r.deductions.toStringAsFixed(2)},${r.netSalary.toStringAsFixed(2)},${r.status},${r.paidDate ?? ''}',
      );
    }

    final dir = await getApplicationDocumentsDirectory();
    final filePath = p.join(dir.path, 'payroll_$selectedMonthKey.csv');
    final file = File(filePath);
    await file.writeAsString(buffer.toString());
    return filePath;
  }

  Future<String> exportEmployeesCsv() async {
    final buffer = StringBuffer();
    buffer.writeln(
        'Code,Full Name,Email,Phone,Role,Department,Base Salary,Hire Date,Status');
    for (final e in employees) {
      buffer.writeln(
        '${_csvEscape(e.code)},${_csvEscape(e.fullName)},${_csvEscape(e.email)},${_csvEscape(e.phone)},${_csvEscape(e.role)},${_csvEscape(e.department)},${e.baseSalary.toStringAsFixed(2)},${e.hireDate},${e.status}',
      );
    }
    final dir = await getApplicationDocumentsDirectory();
    final filePath = p.join(dir.path, 'employees_export.csv');
    final file = File(filePath);
    await file.writeAsString(buffer.toString());
    return filePath;
  }

  String _csvEscape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<void> clearAllData() async {
    isLoading = true;
    notifyListeners();
    await _db.clearAllData();
    await init();
  }
}
