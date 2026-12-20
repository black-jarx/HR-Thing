class Department {
  final int? id;
  final String name;
  final String manager;
  final double budget;

  const Department({
    this.id,
    required this.name,
    this.manager = '',
    this.budget = 0,
  });

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'manager': manager,
      'budget': budget,
    };
  }

  factory Department.fromMap(Map<String, Object?> map) {
    return Department(
      id: map['id'] as int?,
      name: map['name'] as String,
      manager: (map['manager'] as String?) ?? '',
      budget: ((map['budget'] as num?) ?? 0).toDouble(),
    );
  }
}
