class Client {
  final String id;
  final String name;
  final String phone;
  final String? birthday;
  final String notes;
  final double totalSpent;
  final int totalVisits;

  Client({
    required this.id,
    required this.name,
    required this.phone,
    this.birthday,
    required this.notes,
    this.totalSpent = 0.0,
    this.totalVisits = 0,
  });

  Client copyWith({
    String? id,
    String? name,
    String? phone,
    String? birthday,
    String? notes,
    double? totalSpent,
    int? totalVisits,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      birthday: birthday ?? this.birthday,
      notes: notes ?? this.notes,
      totalSpent: totalSpent ?? this.totalSpent,
      totalVisits: totalVisits ?? this.totalVisits,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'birthday': birthday,
      'notes': notes,
      'totalSpent': totalSpent,
      'totalVisits': totalVisits,
    };
  }

  factory Client.fromMap(Map<dynamic, dynamic> map) {
    return Client(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      birthday: map['birthday'] as String?,
      notes: map['notes'] as String? ?? '',
      totalSpent: (map['totalSpent'] as num?)?.toDouble() ?? 0.0,
      totalVisits: (map['totalVisits'] as num?)?.toInt() ?? 0,
    );
  }
}
