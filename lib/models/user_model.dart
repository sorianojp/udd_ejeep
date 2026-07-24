enum UserRole { student, driver, admin }

UserRole userRoleFromValue(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'student':
      return UserRole.student;
    case 'driver':
      return UserRole.driver;
    case 'admin':
      return UserRole.admin;
    default:
      return UserRole.student;
  }
}

class UserModel {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String ejeepName;
  final String ejeepRoute;
  final String ejeepDayRange;
  final String ejeepStartTime;
  final String ejeepEndTime;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.ejeepName = '',
    this.ejeepRoute = '',
    this.ejeepDayRange = '',
    this.ejeepStartTime = '',
    this.ejeepEndTime = '',
  });

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    String? ejeepName,
    String? ejeepRoute,
    String? ejeepDayRange,
    String? ejeepStartTime,
    String? ejeepEndTime,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      ejeepName: ejeepName ?? this.ejeepName,
      ejeepRoute: ejeepRoute ?? this.ejeepRoute,
      ejeepDayRange: ejeepDayRange ?? this.ejeepDayRange,
      ejeepStartTime: ejeepStartTime ?? this.ejeepStartTime,
      ejeepEndTime: ejeepEndTime ?? this.ejeepEndTime,
    );
  }

  factory UserModel.fromFirestore(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      email: data['email'] as String? ?? '',
      name: data['name'] as String? ?? id,
      role: userRoleFromValue(data['role']),
      ejeepName: data['ejeepName'] as String? ?? '',
      ejeepRoute: data['ejeepRoute'] as String? ?? '',
      ejeepDayRange: data['ejeepDayRange'] as String? ?? '',
      ejeepStartTime: data['ejeepStartTime'] as String? ?? '',
      ejeepEndTime: data['ejeepEndTime'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'role': role.name,
      'ejeepName': ejeepName,
      'ejeepRoute': ejeepRoute,
      'ejeepDayRange': ejeepDayRange,
      'ejeepStartTime': ejeepStartTime,
      'ejeepEndTime': ejeepEndTime,
    };
  }
}
