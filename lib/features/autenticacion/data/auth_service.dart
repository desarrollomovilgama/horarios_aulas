/// =============================================================================
/// auth_service.dart
/// -----------------------------------------------------------------------------
/// Servicio de autenticación contra la API. Apartado 5.2 del MPF.
/// =============================================================================
library;

import 'package:dio/dio.dart';

import '../../../core/services/api_service.dart';
import '../model/usuario_model.dart';

class AuthService {
  final Dio _dio = ApiService.dio;

  /// Login contra la API
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/api/login', data: {
        'email': email,
        'password': password,
      });

      final data = response.data as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      final usuario = Usuario(
        id: user['id'].toString(),
        externalId: user['external_id']?.toString() ?? '',
        nombre: user['nombre'] ?? user['email'],
        correo: user['email'],
        tipo: _parseTipo(user['rol']),
      );

      return {
        'token': token,
        'usuario': usuario,
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Credenciales incorrectas.');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Correo no institucional.');
      } else if (e.response?.statusCode == 422) {
        throw Exception('Datos inválidos.');
      }
      throw Exception('Error de conexión. Intenta de nuevo.');
    }
  }

  /// Logout contra la API
  Future<void> logout() async {
    try {
      await _dio.post('/api/logout');
    } catch (_) {
      // Si falla el logout en la API, igual limpiamos la sesión local
    }
  }

  TipoUsuario _parseTipo(String? rol) {
    switch (rol) {
      case 'alumno':
        return TipoUsuario.alumno;
      case 'teacher':
      case 'docente':
        return TipoUsuario.docente;
      case 'laboratorista':
        return TipoUsuario.laboratorista;
      default:
        return TipoUsuario.desconocido;
    }
  }
}