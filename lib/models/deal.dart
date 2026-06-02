class Deal {
  final String id;
  String name;
  String contactId;
  String contactName;
  String pipelineStage;
  double value;
  DateTime expectedCloseDate;
  String notes;
  DateTime createdAt;
  String priority;

  Deal({
    required this.id,
    required this.name,
    required this.contactId,
    required this.contactName,
    this.pipelineStage = 'Lead',
    this.value = 0.0,
    required this.expectedCloseDate,
    this.notes = '',
    DateTime? createdAt,
    this.priority = 'Medium',
  }) : createdAt = createdAt ?? DateTime.now();

  Deal copyWith({
    String? id,
    String? name,
    String? contactId,
    String? contactName,
    String? pipelineStage,
    double? value,
    DateTime? expectedCloseDate,
    String? notes,
    DateTime? createdAt,
    String? priority,
  }) {
    return Deal(
      id: id ?? this.id,
      name: name ?? this.name,
      contactId: contactId ?? this.contactId,
      contactName: contactName ?? this.contactName,
      pipelineStage: pipelineStage ?? this.pipelineStage,
      value: value ?? this.value,
      expectedCloseDate: expectedCloseDate ?? this.expectedCloseDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      priority: priority ?? this.priority,
    );
  }
}