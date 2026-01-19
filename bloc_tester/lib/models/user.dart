import 'package:equatable/equatable.dart';

/// User model for testing complex data structure serialization
class User extends Equatable {
  final int id;
  final String name;
  final String email;

  const User({required this.id, required this.name, required this.email});

  /// Convert to JSON for AI-friendly serialization
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email};
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }

  @override
  List<Object?> get props => [id, name, email];

  @override
  String toString() => 'User(id: $id, name: $name, email: $email)';
}
