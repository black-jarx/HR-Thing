class LeaveRequest {
  final int? id;
  final int employeeId;
  final String type; // Annual, Sick, Unpaid, Remote, Emergency
  final String startDate; // YYYY-MM-DD
  final String endDate; // YYYY-MM-DD
  final int days;
  final String reason;
  final String status; // Pending, Approved, Rejected

  const LeaveRequest({
    this.id,
    required this.employeeId,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.reason,
    this.status = 'Pending',
  });

  LeaveRequest copyWith({
    int? id,
    int? employeeId,
    String? type,
    String? startDate,
    String? endDate,
    int? days,
    String? reason,
    String? status,
  }) {
    return LeaveRequest(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      days: days ?? this.days,
      reason: reason ?? this.reason,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'employee_id': employeeId,
      'type': type,
      'start_date': startDate,
      'end_date': endDate,
      'days': days,
      'reason': reason,
      'status': status,
    };
  }

  factory LeaveRequest.fromMap(Map<String, Object?> map) {
    return LeaveRequest(
      id: map['id'] as int?,
      employeeId: map['employee_id'] as int,
      type: map['type'] as String,
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String,
      days: (map['days'] as num).toInt(),
      reason: (map['reason'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'Pending',
    );
  }
}
