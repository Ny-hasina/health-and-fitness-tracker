class Workout {
  final int? id;
  final int userId;
  final String title;       
  final String type;         
  final int durationMinutes;
  final int? caloriesBurned;
  final String date;         // format ISO : "2025-06-10"
  final String? notes;

  const Workout({
    this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.durationMinutes,
    this.caloriesBurned,
    required this.date,
    this.notes,
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id:               json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      userId:           json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id'].toString()) ?? 0,
      title:            json['title'] as String,
      type:             json['type'] as String,
      durationMinutes:  json['duration_minutes'] is int
                          ? json['duration_minutes']
                          : int.tryParse(json['duration_minutes'].toString()) ?? 0,
      caloriesBurned:   json['calories_burned'] != null
                          ? (json['calories_burned'] is int
                              ? json['calories_burned']
                              : int.tryParse(json['calories_burned'].toString()))
                          : null,
      date:             json['date'] as String,
      notes:            json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'user_id':          userId,
    'title':            title,
    'type':             type,
    'duration_minutes': durationMinutes,
    if (caloriesBurned != null) 'calories_burned': caloriesBurned,
    'date':             date,
    if (notes != null)  'notes': notes,
  };

  Workout copyWith({
    int? id, int? userId, String? title, String? type,
    int? durationMinutes, int? caloriesBurned, String? date, String? notes,
  }) {
    return Workout(
      id:               id ?? this.id,
      userId:           userId ?? this.userId,
      title:            title ?? this.title,
      type:             type ?? this.type,
      durationMinutes:  durationMinutes ?? this.durationMinutes,
      caloriesBurned:   caloriesBurned ?? this.caloriesBurned,
      date:             date ?? this.date,
      notes:            notes ?? this.notes,
    );
  }
}