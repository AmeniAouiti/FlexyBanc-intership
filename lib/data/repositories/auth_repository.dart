import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class AuthRepository {
  // ⚠️ CHANGEZ CETTE IP PAR VOTRE IP LOCALE RÉELLE
  // Pour trouver votre IP:
  // - Windows: ipconfig
  // - Mac/Linux: ifconfig
  static const String _baseUrl = 'http://192.168.1.18:3000';

  static const Duration _timeout = Duration(seconds: 30);

  // Headers communs
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Logger
  void _log(String message) {
    print('🔷 AuthRepository: $message');
  }

  void _logError(String message, dynamic error) {
    print('❌ AuthRepository Error: $message');
    print('   Details: $error');
  }

  // Helper pour parser les erreurs
  String _parseError(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      return body['message'] ?? 'Erreur inconnue';
    } catch (e) {
      return 'Erreur: ${response.statusCode}';
    }
  }

  /// 1️⃣ Démarrer la vérification email
  Future<Map<String, dynamic>> startEmailVerification(String email) async {
    _log('startEmailVerification: $email');

    try {
      final url = Uri.parse('$_baseUrl/auth/start-email');
      _log('POST $url');

      final response = await http
          .post(url, headers: _headers, body: jsonEncode({'email': email}))
          .timeout(_timeout);

      _log('Response status: ${response.statusCode}');
      _log('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(_parseError(response));
      }
    } on SocketException catch (e) {
      _logError('SocketException', e);
      throw Exception(
        'Impossible de se connecter au serveur. Vérifiez votre connexion internet et que le serveur est accessible.',
      );
    } on TimeoutException catch (e) {
      _logError('TimeoutException', e);
      throw Exception('La requête a expiré. Le serveur ne répond pas.');
    } catch (e) {
      _logError('Erreur inattendue', e);
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  /// 2️⃣ Vérifier l'email avec OTP
  Future<Map<String, dynamic>> verifyEmail(String email, String otp) async {
    _log('verifyEmail: $email, OTP: $otp');

    try {
      final url = Uri.parse('$_baseUrl/auth/verify-email');
      _log('POST $url');

      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({'email': email, 'otp': otp}),
          )
          .timeout(_timeout);

      _log('Response status: ${response.statusCode}');
      _log('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(_parseError(response));
      }
    } catch (e) {
      if (e is SocketException || e is TimeoutException) {
        throw Exception('Erreur de connexion au serveur');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  /// 3️⃣ Démarrer la vérification téléphone
  Future<Map<String, dynamic>> startPhoneVerification(
    String email,
    String phone,
  ) async {
    _log('startPhoneVerification: email=$email, phone=$phone');

    try {
      final url = Uri.parse('$_baseUrl/auth/start-phone');
      _log('POST $url');

      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({'email': email, 'phone': phone}),
          )
          .timeout(_timeout);

      _log('Response status: ${response.statusCode}');
      _log('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(_parseError(response));
      }
    } catch (e) {
      if (e is SocketException || e is TimeoutException) {
        throw Exception('Erreur de connexion au serveur');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  /// 4️⃣ Vérifier le téléphone avec OTP
  Future<Map<String, dynamic>> verifyPhone(String phone, String otp) async {
    _log('verifyPhone: phone=$phone, OTP=$otp');

    try {
      final url = Uri.parse('$_baseUrl/auth/verify-phone');
      _log('POST $url');

      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({'phone': phone, 'otp': otp}),
          )
          .timeout(_timeout);

      _log('Response status: ${response.statusCode}');
      _log('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(_parseError(response));
      }
    } catch (e) {
      if (e is SocketException || e is TimeoutException) {
        throw Exception('Erreur de connexion au serveur');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  /// 5️⃣ Soumettre les informations complètes
  Future<Map<String, dynamic>> signup({
    required String email,
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required String password,
    required String cinNumber,
    required File cinImage,
    File? profileImage,
    required String role,
    String? domainActivity,
  }) async {
    _log('signup: email=$email, role=$role');

    try {
      final url = Uri.parse('$_baseUrl/auth/submit-about');
      _log('POST (multipart) $url');

      var request = http.MultipartRequest('POST', url);

      // Ajouter tous les champs
      request.fields.addAll({
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'birthDate': birthDate.toIso8601String(),
        'password': password,
        'cinNumber': cinNumber,
        'role': role.toUpperCase(),
      });

      if (domainActivity != null && role.toUpperCase() == 'ENTERPRISE') {
        request.fields['domainActivity'] = domainActivity;
      }

      _log('Fields: ${request.fields}');

      // Vérifier et ajouter l'image CIN (obligatoire)
      if (!await cinImage.exists()) {
        throw Exception('Le fichier image CIN n\'existe pas');
      }

      final cinFile = await http.MultipartFile.fromPath(
        'cinImage',
        cinImage.path,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(cinFile);
      _log('CIN Image ajoutée: ${cinFile.length} bytes');

      // Ajouter l'image de profil (optionnelle)
      if (profileImage != null && await profileImage.exists()) {
        final profileFile = await http.MultipartFile.fromPath(
          'profileImage',
          profileImage.path,
          contentType: MediaType('image', 'jpeg'),
        );
        request.files.add(profileFile);
        _log('Profile Image ajoutée: ${profileFile.length} bytes');
      }

      // Envoyer la requête
      _log('Envoi de la requête multipart...');
      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      _log('Response status: ${streamedResponse.statusCode}');
      _log('Response body: ${response.body}');

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception(_parseError(response));
      }
    } on FileSystemException catch (e) {
      _logError('FileSystemException', e);
      throw Exception('Erreur lors de la lecture du fichier image');
    } catch (e) {
      if (e is SocketException || e is TimeoutException) {
        throw Exception('Erreur de connexion au serveur');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  /// Test de connexion au serveur
  Future<bool> testConnection() async {
    try {
      _log('Test de connexion à $_baseUrl');

      final response = await http
          .get(Uri.parse(_baseUrl))
          .timeout(const Duration(seconds: 5));

      _log('Connexion OK: ${response.statusCode}');
      return true;
    } catch (e) {
      _logError('Test de connexion échoué', e);
      return false;
    }
  }

  void dispose() {
    _log('Repository disposed');
  }
}
