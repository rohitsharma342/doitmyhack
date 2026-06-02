class Contact {
  final String id;
  String name;
  String email;
  String phone;
  String company;
  String notes;
  List<Interaction> interactions;
  DateTime createdAt;
  String status;
  String priority;

  Contact({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    this.notes = '',
    List<Interaction>? interactions,
    DateTime? createdAt,
    this.status = 'Active',
    this.priority = 'Medium',
  })  : interactions = interactions ?? [],
        createdAt = createdAt ?? DateTime.now();

  Contact copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? notes,
    List<Interaction>? interactions,
    DateTime? createdAt,
    String? status,
    String? priority,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      notes: notes ?? this.notes,
      interactions: interactions ?? this.interactions,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      priority: priority ?? this.priority,
    );
  }
}

class Interaction {
  final String id;
  final String type;
  final String description;
  final DateTime date;

  Interaction({
    required this.id,
    required this.type,
    required this.description,
    required this.date,
  });
}