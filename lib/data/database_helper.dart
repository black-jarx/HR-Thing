import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

import '../models/attendance.dart';
import '../models/department.dart';
import '../models/employee.dart';
import '../models/leave_request.dart';
import '../models/payroll.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'hr_pulse.db';
  static const _dbVersion = 1;

  Database? _database;
  String? _dbPath;

  String get databasePath => _dbPath ?? _dbName;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dir = await getApplicationSupportDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dbPath = p.join(dir.path, _dbName);

    return openDatabase(
      _dbPath!,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _initDefaultSettings(db);
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        manager TEXT NOT NULL DEFAULT '',
        budget REAL NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE employees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        role TEXT NOT NULL,
        department TEXT NOT NULL,
        base_salary REAL NOT NULL,
        hire_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Active',
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        check_in TEXT,
        check_out TEXT,
        note TEXT,
        UNIQUE(employee_id, date),
        FOREIGN KEY (employee_id) REFERENCES employees (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE payroll (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        month_key TEXT NOT NULL,
        base_salary REAL NOT NULL,
        bonus REAL NOT NULL DEFAULT 0,
        deductions REAL NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'Pending',
        paid_date TEXT,
        UNIQUE(employee_id, month_key),
        FOREIGN KEY (employee_id) REFERENCES employees (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE leaves (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        days INTEGER NOT NULL,
        reason TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'Pending',
        FOREIGN KEY (employee_id) REFERENCES employees (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _initDefaultSettings(Database db) async {
    await db.insert(
      'settings',
      {'key': 'company_name', 'value': 'HR Pulse Co.'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.insert(
      'settings',
      {'key': 'currency_symbol', 'value': '\$'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.insert(
      'settings',
      {'key': 'theme_mode', 'value': 'light'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.insert(
      'settings',
      {'key': 'language', 'value': 'en'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Settings
  Future<Map<String, String>> getSettings() async {
    final db = await database;
    final rows = await db.query('settings');
    return {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Departments
  Future<List<Department>> getDepartments() async {
    final db = await database;
    final rows = await db.query('departments', orderBy: 'name ASC');
    return rows.map(Department.fromMap).toList();
  }

  Future<int> insertDepartment(Department dept) async {
    final db = await database;
    return db.insert('departments', dept.toMap());
  }

  Future<void> deleteDepartment(int id) async {
    final db = await database;
    await db.delete('departments', where: 'id = ?', whereArgs: [id]);
  }

  // Employees
  Future<List<Employee>> getEmployees() async {
    final db = await database;
    final rows = await db.query('employees', orderBy: 'full_name ASC');
    return rows.map(Employee.fromMap).toList();
  }

  Future<int> insertEmployee(Employee employee) async {
    final db = await database;
    return db.insert('employees', employee.toMap());
  }

  Future<void> updateEmployee(Employee employee) async {
    final db = await database;
    await db.update(
      'employees',
      employee.toMap(),
      where: 'id = ?',
      whereArgs: [employee.id],
    );
  }

  Future<void> deleteEmployee(int id) async {
    final db = await database;
    await db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  // Attendance
  Future<List<AttendanceRecord>> getAttendanceForDate(String date) async {
    final db = await database;
    final rows = await db.query(
      'attendance',
      where: 'date = ?',
      whereArgs: [date],
    );
    return rows.map(AttendanceRecord.fromMap).toList();
  }

  Future<List<AttendanceRecord>> getAllAttendance() async {
    final db = await database;
    final rows = await db.query('attendance', orderBy: 'date DESC');
    return rows.map(AttendanceRecord.fromMap).toList();
  }

  Future<void> upsertAttendance(AttendanceRecord record) async {
    final db = await database;
    await db.insert(
      'attendance',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Payroll
  Future<List<PayrollRecord>> getPayrollForMonth(String monthKey) async {
    final db = await database;
    final rows = await db.query(
      'payroll',
      where: 'month_key = ?',
      whereArgs: [monthKey],
    );
    return rows.map(PayrollRecord.fromMap).toList();
  }

  Future<void> upsertPayroll(PayrollRecord record) async {
    final db = await database;
    await db.insert(
      'payroll',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Leaves
  Future<List<LeaveRequest>> getLeaves() async {
    final db = await database;
    final rows = await db.query('leaves', orderBy: 'id DESC');
    return rows.map(LeaveRequest.fromMap).toList();
  }

  Future<int> insertLeave(LeaveRequest leave) async {
    final db = await database;
    return db.insert('leaves', leave.toMap());
  }

  Future<void> updateLeaveStatus(int id, String status) async {
    final db = await database;
    await db.update(
      'leaves',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteLeave(int id) async {
    final db = await database;
    await db.delete('leaves', where: 'id = ?', whereArgs: [id]);
  }

  // Clear all user records (no demo data)
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('leaves');
      await txn.delete('payroll');
      await txn.delete('attendance');
      await txn.delete('employees');
      await txn.delete('departments');
    });
  }
}
