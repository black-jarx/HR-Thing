class AttendanceRecord {
  final int? id;
  final int employeeId;
  final String date; // YYYY-MM-DD
  final String status; // Present, Remote, Late, Absent, On Leave
  final String? checkIn; // HH:mm
  final String? checkOut; // HH:mm
  final String? note;

  const AttendanceRecord({
    this.id,
    required this.employeeId,
    required this.date,
    required this.status,
    this.checkIn,
    this.checkOut,
    this.note,
  });

  AttendanceRecord copyWith({
    int? id,
    int? employeeId,
    String? date,
    String? status,
    String? checkIn,
    String? checkOut,
    String? note,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      status: status ?? this.status,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'employee_id': employeeId,
      'date': date,
      'status': status,
      'check_in': checkIn,
      'check_out': checkOut,
      'note': note,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, Object?> map) {
    return AttendanceRecord(
      id: map['id'] as int?,
      employeeId: map['employee_id'] as int,
      date: map['date'] as String,
      status: map['status'] as String,
      checkIn: map['check_in'] as String?,
      checkOut: map['check_out'] as String?,
      note: map['note'] as String?,
    );
  }
}
