class Project {
  final String id;
  final String name;
  final String type; // residential / commercial
  final String client, location, reference, notes;
  final DateTime createdAt;

  Project({
    required this.id,
    required this.name,
    required this.type,
    this.client = '', this.location = '', this.reference = '', this.notes = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'client':client, 'location':location, 'reference':reference, 'notes':notes,
        'created_at': createdAt.toIso8601String(),
      };

  factory Project.fromMap(Map<String, dynamic> map) => Project(
        id: map['id'] as String,
        name: map['name'] as String,
        type: map['type'] as String,
        client:map['client'] as String? ?? '', location:map['location'] as String? ?? '',
        reference:map['reference'] as String? ?? '', notes:map['notes'] as String? ?? '',
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}

class CalculationRecord {
  final String id;
  final String projectId;
  final String type; // electrical, cable, lighting, plumbing, ac
  final String inputJson;
  final String outputJson;
  final String building, floor, room, label;
  final DateTime createdAt;

  CalculationRecord({
    required this.id,
    required this.projectId,
    required this.type,
    required this.inputJson,
    required this.outputJson,
    this.building = '', this.floor = '', this.room = '', this.label = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'type': type,
        'input_data': inputJson,
        'output_data': outputJson,
        'building':building, 'floor':floor, 'room':room, 'label':label,
        'created_at': createdAt.toIso8601String(),
      };

  factory CalculationRecord.fromMap(Map<String, dynamic> map) => CalculationRecord(
        id: map['id'] as String,
        projectId: map['project_id'] as String,
        type: map['type'] as String,
        inputJson: map['input_data'] as String,
        outputJson: map['output_data'] as String,
        building:map['building'] as String? ?? '', floor:map['floor'] as String? ?? '',
        room:map['room'] as String? ?? '', label:map['label'] as String? ?? '',
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
