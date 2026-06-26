class Service {
  final String id;
  final String name;
  final int durationMinutes;
  final double price;

  Service({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.price,
  });

  Service copyWith({
    String? id,
    String? name,
    int? durationMinutes,
    double? price,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'durationMinutes': durationMinutes,
      'price': price,
    };
  }

  factory Service.fromMap(Map<dynamic, dynamic> map) {
    return Service(
      id: map['id'] as String,
      name: map['name'] as String,
      durationMinutes: (map['durationMinutes'] as num).toInt(),
      price: (map['price'] as num).toDouble(),
    );
  }
}
