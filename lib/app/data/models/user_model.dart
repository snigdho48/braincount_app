class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String userId;
  final String? phone;
  final double balance;
  final String? username; // Add username field

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.userId,
    this.phone,
    this.balance = 0.0,
    this.username, // Add username to constructor
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      photoUrl: json['photo_url'],
      userId: json['user_id'] ?? '',
      phone: json['phone'],
      balance: (json['balance'] ?? 0).toDouble(),
      username: json['username'], // Parse username from JSON
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photo_url': photoUrl,
      'user_id': userId,
      'phone': phone,
      'balance': balance,
      'username': username, // Include username in toJson
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    String? userId,
    String? phone,
    double? balance,
    String? username, // Add username to copyWith
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      balance: balance ?? this.balance,
      username: username ?? this.username, // Include username in copyWith
    );
  }
}


