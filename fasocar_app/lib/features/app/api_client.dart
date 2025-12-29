part of fasocar_app;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class LoginResult {
  final String accessToken;
  final Map<String, dynamic> user;

  LoginResult({
    required this.accessToken,
    required this.user,
  });
}

class FasoCarApi {
  // ⚠️ Si ton backend n'est pas sur ce port/URL, modifie ici.
  static const String _baseUrl = 'http://localhost:3000';

  final http.Client _client;

  FasoCarApi({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  /// Appel à l’API pour créer un utilisateur
  Future<void> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required int age,
    required String password,
    required AppMode mode,
  }) async {
    final body = {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'age': age,
      'password': password,
      // Adapte la valeur en fonction de ce que ton backend attend
      'role': mode == AppMode.passenger ? 'PASSENGER' : 'DRIVER',
    };

    final response = await _client.post(
      _uri('/user'), // IMPORTANT : route existante dans tes logs
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response.body),
        response.statusCode,
      );
    }
  }

  /// Appel à l’API pour se connecter
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response.body),
        response.statusCode,
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    // On essaie de récupérer le token sous plusieurs clés possibles
    final token = (data['access_token'] ??
            data['accessToken'] ??
            data['token'] ??
            '') as String;

    if (token.isEmpty) {
      throw ApiException(
        'Réponse invalide du serveur (token manquant).',
        response.statusCode,
      );
    }

    final user = data['user'];
    return LoginResult(
      accessToken: token,
      user: user is Map<String, dynamic>
          ? Map<String, dynamic>.from(user)
          : <String, dynamic>{},
    );
  }

  String _extractErrorMessage(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map<String, dynamic>) {
        if (data['message'] is String) return data['message'] as String;
        if (data['error'] is String) return data['error'] as String;
        if (data['message'] is List && data['message'].isNotEmpty) {
          final first = data['message'].first;
          if (first is String) return first;
        }
      }
    } catch (_) {
      // ignore
    }
    return 'Erreur réseau, réessaie plus tard.';
  }

  void close() {
    _client.close();
  }
}
