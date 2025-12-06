class HealthRecord {
  int? id;
  String date; 
  int steps;
  int calories;
  int water; 

  HealthRecord({
    this.id,
    required this.date,
    required this.steps,
    required this.calories,
    required this.water,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'date': date,
      'steps': steps,
      'calories': calories,
      'water': water,
    };
    if (id != null) {
      map['id'] = id as Object; 
    }
    return map;
  }

  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map['id'] as int?,
      date: map['date'] as String,
      steps: map['steps'] as int,
      calories: map['calories'] as int,
      water: map['water'] as int,
    );
  }
}
