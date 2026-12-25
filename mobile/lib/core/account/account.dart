// Who is logged in on this phone.
class Account {
  Account.fromJson(Map<String, Object?> json)
    : userId = json['id'] as String,
      name = json['name'] as String,
      email = json['email'] as String,
      token = json['token'] as String;

  final String userId;
  final String name;
  final String email;
  // Proves the login to the server. Never log or show it.
  final String token;

  Account copyWith({String? name, String? email, String? token}) =>
      Account.fromJson({
        ...toJson(),
        'name': ?name,
        'email': ?email,
        'token': ?token,
      });

  Map<String, String> get headers => {'authorization': 'Bearer $token'};

  Map<String, Object?> toJson() => {
    'id': userId,
    'name': name,
    'email': email,
    'token': token,
  };
}
