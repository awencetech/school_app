/// User model for the education app.
class User {
  User({
    required this.userId,
    required this.email,
    required this.role,
    this.id,
    this.token,
    this.fullName = '',
    this.phoneNumber = '',
    this.profileImageUrl = '',
  });

  final String? id;
  final String userId;
  final String email;
  final String role; // 'student', 'staff', or 'admin'
  final String? token;
  final String fullName;
  final String phoneNumber;
  final String profileImageUrl;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String?,
      userId: json['userId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'student',
      token: json['token'] as String?,
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'email': email,
      'role': role,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
    };
  }
}
