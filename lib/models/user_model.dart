class User {
  final int? id;
  final String name;
  final String email;
  final String password;
  final int? age;
  final double? weight;   // kg
  final double? height;   // cm
  final String? goal;    

  const User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.age,
    this.weight,
    this.height,
    this.goal,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id:       json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()),
      name:     json['name'] as String,
      email:    json['email'] as String,
      password: json['password'] as String,
      age:      json['age'] != null ? (json['age'] is int ? json['age'] : int.tryParse(json['age'].toString())) : null,
      weight:   json['weight'] != null ? (json['weight'] as num).toDouble() : null,
      height:   json['height'] != null ? (json['height'] as num).toDouble() : null,
      goal:     json['goal'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name':     name,
    'email':    email,
    'password': password,
    if (age != null)    'age':    age,
    if (weight != null) 'weight': weight,
    if (height != null) 'height': height,
    if (goal != null)   'goal':   goal,
  };

  // Copie avec modification 
  User copyWith({
    int? id, String? name, String? email, String? password,
    int? age, double? weight, double? height, String? goal,
  }) {
    return User(
      id:       id ?? this.id,
      name:     name ?? this.name,
      email:    email ?? this.email,
      password: password ?? this.password,
      age:      age ?? this.age,
      weight:   weight ?? this.weight,
      height:   height ?? this.height,
      goal:     goal ?? this.goal,
    );
  }
}