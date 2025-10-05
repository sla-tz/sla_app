class UserModel {
  final String _id;
  final String?
  _partnerId; // partnerId is now nullable based on register response
  final String _name;
  final String _email;
  final DateTime _createdAt;
  final DateTime _updatedAt;

  UserModel({
    required String id,
    required String name,
    required String email,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? partnerId,
  }) : _id = id,
       _name = name,
       _email = email,
       _createdAt = createdAt,
       _updatedAt = updatedAt,
       _partnerId = partnerId;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      partnerId: json['partnerId'] as String?,
      name: json['name'] as String,
      email: json['email'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  // Public Getters (read-only access)
  String get id => _id;
  String? get partnerId => _partnerId;
  String get name => _name;
  String get email => _email;
  DateTime get createdAt => _createdAt;
  DateTime get updatedAt => _updatedAt;
}
