import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../demo_data.dart';
import 'api_client.dart';

class AuthService {
  AuthService(
    this._api, {
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final ApiClient _api;
  final FlutterSecureStorage _storage;
  String? _token;

  String get token =>
      _token ??
      (throw const ApiException(
        'Sesi berakhir. Silakan masuk kembali.',
        statusCode: 401,
      ));

  String get _tokenKey => 'sip_ukm_token_${_api.baseUrl}';

  Future<Student> login(String email, String password) async {
    final data = apiObject(
      await _api.post(
        'auth/login',
        body: {'email': email.trim(), 'password': password},
      ),
    );
    final student = _student(apiObject(data['user']));
    final token = data['token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('Token login tidak ditemukan pada respons API.');
    }

    await _withStorage(() => _storage.write(key: _tokenKey, value: token));
    _token = token;
    return student;
  }

  Future<Student?> restore() async {
    final token = await _withStorage(() => _storage.read(key: _tokenKey));
    if (token == null || token.isEmpty) return null;

    try {
      final data = apiObject(await _api.get('auth/me', token: token));
      final student = _student(apiObject(data['user']));
      _token = token;
      return student;
    } on ApiException catch (error) {
      if (error.statusCode != 401 && error.statusCode != 403) rethrow;
      await logout();
      return null;
    }
  }

  // JWT dari Express bersifat stateless. Logout cukup menghapus token lokal.
  Future<void> logout() async {
    await _withStorage(() => _storage.delete(key: _tokenKey));
    _token = null;
  }

  Student _student(Map<String, dynamic> user) {
    if (user['role'] != 'mahasiswa' || user['jabatan_ukm'] != null) {
      throw const ApiException(
        'Gunakan akun mahasiswa untuk masuk.',
        statusCode: 403,
      );
    }
    final name = user['name'];
    final email = user['email'];
    if (name is! String || email is! String) {
      throw const ApiException('Data profil mahasiswa belum lengkap.');
    }
    return Student(
      name: name,
      nim: user['nim']?.toString() ?? '—',
      email: email,
    );
  }

  Future<T> _withStorage<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException {
      throw const ApiException('Penyimpanan sesi tidak dapat diakses.');
    } on MissingPluginException {
      throw const ApiException(
        'Penyimpanan sesi belum tersedia. Jalankan ulang aplikasi.',
      );
    }
  }
}
