class Employee {
  final int? id;
  final String code;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String department;
  final double baseSalary;
  final String hireDate; // YYYY-MM-DD
  final String status; // Active, On Leave, Probation, Terminated
  final String? notes;

  const Employee({
    this.id,
    required this.code,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.department,
    required this.baseSalary,
    required this.hireDate,
    this.status = 'Active',
    this.notes,
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Employee copyWith({
    int? id,
    String? code,
    String? fullName,
    String? email,
    String? phone,
    String? role,
    String? department,
    double? baseSalary,
    String? hireDate,
    String? status,
    String? notes,
  }) {
    return Employee(
      id: id ?? this.id,
      code: code ?? this.code,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      department: department ?? this.department,
      baseSalary: baseSalary ?? this.baseSalary,
      hireDate: hireDate ?? this.hireDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'department': department,
      'base_salary': baseSalary,
      'hire_date': hireDate,
      'status': status,
      'notes': notes,
    };
  }

  factory Employee.fromMap(Map<String, Object?> map) {
    return Employee(
      id: map['id'] as int?,
      code: map['code'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      role: map['role'] as String,
      department: map['department'] as String,
      baseSalary: (map['base_salary'] as num).toDouble(),
      hireDate: map['hire_date'] as String,
      status: (map['status'] as String?) ?? 'Active',
      notes: map['notes'] as String?,
    );
  }
}
