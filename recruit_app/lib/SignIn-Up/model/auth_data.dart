// lib/SignIn-Up/model/auth_data.dart
import 'package:hive/hive.dart';
import 'user_model.dart';

part 'auth_data.g.dart';

@HiveType(typeId: 4)
class AuthData {
  @HiveField(0)
  final User user;

  @HiveField(1)
  final String token;

  AuthData({required this.user, required this.token});

  factory AuthData.fromJson(Map<String, dynamic> json) {
    return AuthData(
      user: User.fromJson(json['user']),
      token: json['token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'user': user.toJson(), 'token': token};
  }
}
