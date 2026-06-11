// Suivi du poids dans le temps (pour le graphique Progress)
class WeightEntry {
  final int? id;
  final int userId;
  final double weight;   // kg
  final String date;     // format ISO : "2025-06-10"

  const WeightEntry({
    this.id,
    required this.userId,
    required this.weight,
    required this.date,
  });

  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry(
      id:     json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id'].toString()) ?? 0,
      weight: (json['weight'] as num).toDouble(),
      date:   json['date'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'user_id': userId,
    'weight':  weight,
    'date':    date,
  };
}