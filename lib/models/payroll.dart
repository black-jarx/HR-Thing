class PayrollRecord {
  final int? id;
  final int employeeId;
  final String monthKey; // YYYY-MM
  final double baseSalary;
  final double bonus;
  final double deductions;
  final String status; // Pending, Approved, Paid
  final String? paidDate; // YYYY-MM-DD

  const PayrollRecord({
    this.id,
    required this.employeeId,
    required this.monthKey,
    required this.baseSalary,
    this.bonus = 0,
    this.deductions = 0,
    this.status = 'Pending',
    this.paidDate,
  });

  double get netSalary => (baseSalary + bonus - deductions).clamp(0, double.infinity);

  PayrollRecord copyWith({
    int? id,
    int? employeeId,
    String? monthKey,
    double? baseSalary,
    double? bonus,
    double? deductions,
    String? status,
    String? paidDate,
  }) {
    return PayrollRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      monthKey: monthKey ?? this.monthKey,
      baseSalary: baseSalary ?? this.baseSalary,
      bonus: bonus ?? this.bonus,
      deductions: deductions ?? this.deductions,
      status: status ?? this.status,
      paidDate: paidDate ?? this.paidDate,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'employee_id': employeeId,
      'month_key': monthKey,
      'base_salary': baseSalary,
      'bonus': bonus,
      'deductions': deductions,
      'status': status,
      'paid_date': paidDate,
    };
  }

  factory PayrollRecord.fromMap(Map<String, Object?> map) {
    return PayrollRecord(
      id: map['id'] as int?,
      employeeId: map['employee_id'] as int,
      monthKey: map['month_key'] as String,
      baseSalary: (map['base_salary'] as num).toDouble(),
      bonus: ((map['bonus'] as num?) ?? 0).toDouble(),
      deductions: ((map['deductions'] as num?) ?? 0).toDouble(),
      status: (map['status'] as String?) ?? 'Pending',
      paidDate: map['paid_date'] as String?,
    );
  }
}
