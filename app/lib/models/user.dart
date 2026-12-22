import 'json_utils.dart';

class AppUser {
  final int id;
  final String name;
  final String email;
  final String phone;
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: asInt(j['student_id'] ?? j['id']),
        name: asNullableString(j['name']) ?? 'Student',
        email: asNullableString(j['email']) ?? '',
        phone: asNullableString(j['phone_number'] ?? j['phone']) ?? '',
      );

  Map<String, dynamic> toJson() => {
        'student_id': id,
        'name': name,
        'email': email,
        'phone_number': phone,
      };
}
