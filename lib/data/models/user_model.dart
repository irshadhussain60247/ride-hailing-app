class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final double rating;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.rating,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'rating': rating,
      };
}
