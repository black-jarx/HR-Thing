import 'dart:io';

import 'package:intl/intl.dart';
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
        await _seedData(db);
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

  Future<void> _seedData(Database db) async {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final yesterday =
        DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)));
    final monthKey = DateFormat('yyyy-MM').format(now);

    final departments = [
      const Department(
          name: 'Engineering', manager: 'Tariq Al-Mansoor', budget: 45000),
      const Department(
          name: 'Operations', manager: 'Nadia Hassan', budget: 24000),
      const Department(name: 'Finance', manager: 'Karim Haddad', budget: 22000),
      const Department(
          name: 'Human Resources', manager: 'Sara Al-Bayati', budget: 15000),
      const Department(
          name: 'Design & Product', manager: 'Lina Farouk', budget: 20000),
    ];

    for (final d in departments) {
      await db.insert('departments', d.toMap());
    }

    final employees = [
      const Employee(
        code: 'EMP-1001',
        fullName: 'Tariq Al-Mansoor',
        email: 'tariq@hrpulse.local',
        phone: '+964 770 100 2201',
        role: 'Lead Software Engineer',
        department: 'Engineering',
        baseSalary: 3200,
        hireDate: '2022-03-14',
        status: 'Active',
        notes: 'Backend architecture & desktop releases',
      ),
      const Employee(
        code: 'EMP-1002',
        fullName: 'Lina Farouk',
        email: 'lina@hrpulse.local',
        phone: '+964 770 100 2202',
        role: 'Senior Product Designer',
        department: 'Design & Product',
        baseSalary: 2650,
        hireDate: '2022-08-01',
        status: 'Active',
      ),
      const Employee(
        code: 'EMP-1003',
        fullName: 'Nadia Hassan',
        email: 'nadia@hrpulse.local',
        phone: '+964 770 100 2203',
        role: 'Operations Manager',
        department: 'Operations',
        baseSalary: 2800,
        hireDate: '2021-11-10',
        status: 'Active',
      ),
      const Employee(
        code: 'EMP-1004',
        fullName: 'Karim Haddad',
        email: 'karim@hrpulse.local',
        phone: '+964 770 100 2204',
        role: 'Finance Lead',
        department: 'Finance',
        baseSalary: 2950,
        hireDate: '2021-05-20',
        status: 'Active',
      ),
      const Employee(
        code: 'EMP-1005',
        fullName: 'Sara Al-Bayati',
        email: 'sara@hrpulse.local',
        phone: '+964 770 100 2205',
        role: 'HR Specialist',
        department: 'Human Resources',
        baseSalary: 2100,
        hireDate: '2023-02-05',
        status: 'Active',
      ),
      const Employee(
        code: 'EMP-1006',
        fullName: 'Omar Khalid',
        email: 'omar@hrpulse.local',
        phone: '+964 770 100 2206',
        role: 'Flutter Developer',
        department: 'Engineering',
        baseSalary: 2400,
        hireDate: '2023-09-12',
        status: 'On Leave',
      ),
      const Employee(
        code: 'EMP-1007',
        fullName: 'Dina Kareem',
        email: 'dina@hrpulse.local',
        phone: '+964 770 100 2207',
        role: 'Accountant',
        department: 'Finance',
        baseSalary: 1950,
        hireDate: '2024-01-15',
        status: 'Active',
      ),
      const Employee(
        code: 'EMP-1008',
        fullName: 'Yusuf Nabil',
        email: 'yusuf@hrpulse.local',
        phone: '+964 770 100 2208',
        role: 'Logistics Coordinator',
        department: 'Operations',
        baseSalary: 1650,
        hireDate: '2025-10-01',
        status: 'Probation',
      ),
    ];

    final empIds = <int>[];
    for (final e in employees) {
      empIds.add(await db.insert('employees', e.toMap()));
    }

    final todayStatuses = [
      ('Present', '08:52', '17:05'),
      ('Remote', '09:00', '17:10'),
      ('Present', '08:45', '17:00'),
      ('Late', '09:28', '17:30'),
      ('Present', '08:58', '17:02'),
      ('On Leave', null, null),
      ('Present', '08:49', '16:58'),
      ('Absent', null, null),
    ];

    for (var i = 0; i < empIds.length; i++) {
      final (status, ci, co) = todayStatuses[i];
      await db.insert(
        'attendance',
        AttendanceRecord(
          employeeId: empIds[i],
          date: today,
          status: status,
          checkIn: ci,
          checkOut: co,
        ).toMap(),
      );
      await db.insert(
        'attendance',
        AttendanceRecord(
          employeeId: empIds[i],
          date: yesterday,
          status: i == 5 ? 'On Leave' : 'Present',
          checkIn: i == 5 ? null : '08:55',
          checkOut: i == 5 ? null : '17:00',
        ).toMap(),
      );
    }

    final payrollBonuses = [250.0, 150.0, 200.0, 180.0, 100.0, 0.0, 80.0, 0.0];
    final payrollDeductions = [0.0, 0.0, 50.0, 0.0, 0.0, 120.0, 0.0, 60.0];
    final payrollStatuses = [
      'Paid',
      'Paid',
      'Approved',
      'Approved',
      'Pending',
      'Pending',
      'Pending',
      'Pending',
    ];

    for (var i = 0; i < empIds.length; i++) {
      await db.insert(
        'payroll',
        PayrollRecord(
          employeeId: empIds[i],
          monthKey: monthKey,
          baseSalary: employees[i].baseSalary,
          bonus: payrollBonuses[i],
          deductions: payrollDeductions[i],
          status: payrollStatuses[i],
          paidDate: payrollStatuses[i] == 'Paid' ? today : null,
        ).toMap(),
      );
    }

    final leaves = [
      LeaveRequest(
        employeeId: empIds[5],
        type: 'Annual',
        startDate: today,
        endDate:
            DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 3))),
        days: 4,
        reason: 'Family travel',
        status: 'Approved',
      ),
      LeaveRequest(
        employeeId: empIds[1],
        type: 'Remote',
        startDate:
            DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 2))),
        endDate:
            DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 4))),
        days: 3,
        reason: 'Working remotely from home office',
        status: 'Pending',
      ),
      LeaveRequest(
        employeeId: empIds[6],
        type: 'Sick',
        startDate:
            DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 5))),
        endDate:
            DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 4))),
        days: 2,
        reason: 'Dental appointment & recovery',
        status: 'Pending',
      ),
    ];

    for (final l in leaves) {
      await db.insert('leaves', l.toMap());
    }

    await db.insert('settings', {'key': 'company_name', 'value': 'HR Pulse Co.'});
    await db.insert('settings', {'key': 'currency_symbol', 'value': '\$'});
    await db.insert('settings', {'key': 'theme_mode', 'value': 'light'});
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

  // Reset database to sample seed data
  Future<void> resetAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('leaves');
      await txn.delete('payroll');
      await txn.delete('attendance');
      await txn.delete('employees');
      await txn.delete('departments');
      await txn.delete('settings');
    });
    await _seedData(db);
  }
}
