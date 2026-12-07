import 'package:equatable/equatable.dart';

/// Immutable user domain entity.
class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final double rating;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.rating = 4.92,
  });

  @override
  List<Object?> get props => [id, name, email, phone, rating];
}
