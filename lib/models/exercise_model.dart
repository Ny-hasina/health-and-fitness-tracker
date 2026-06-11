// Viendra de l'API REST (exercices publics)
class Exercise {
  final String id;
  final String name;
  final String bodyPart;   
  final String equipment; 
  final String gifUrl;    
  final String target;     

  const Exercise({
    required this.id,
    required this.name,
    required this.bodyPart,
    required this.equipment,
    required this.gifUrl,
    required this.target,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id:        json['id'] as String,
      name:      json['name'] as String,
      bodyPart:  json['bodyPart'] as String,
      equipment: json['equipment'] as String,
      gifUrl:    json['gifUrl'] as String,
      target:    json['target'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':        id,
    'name':      name,
    'bodyPart':  bodyPart,
    'equipment': equipment,
    'gifUrl':    gifUrl,
    'target':    target,
  };
}