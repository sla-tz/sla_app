class TokenModel {
  final String _type;
  final String _accessToken; // Renamed 'token' to 'accessToken' for clarity
  final List<String> _abilities;

  TokenModel({
    required String type,
    required String accessToken,
    required List<String> abilities,
  }) : _type = type,
       _accessToken = accessToken,
       _abilities = abilities;

  factory TokenModel.fromJson(Map<String, dynamic> json) {
    return TokenModel(
      type: json['type'] as String,
      accessToken: json['token'] as String, // Uses 'token' from JSON
      abilities: List<String>.from(json['abilities'] as List),
    );
  }

  String get type => _type;
  String get accessToken => _accessToken;
  List<String> get abilities => _abilities;
}
