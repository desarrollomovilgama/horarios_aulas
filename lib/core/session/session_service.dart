/// =============================================================================
/// session_service.dart
/// -----------------------------------------------------------------------------
/// Servicio global de sesión. Apartado 4.3 del MPF.
/// Maneja autenticación, persistencia de token y rol del usuario.
/// =============================================================================
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/autenticacion/model/usuario_model.dart';

class SessionService extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  Usuario? _usuario;

  Usuario? get usuario => _usuario;
  bool get autenticado => _usuario != null;
  TipoUsuario get rol => _usuario?.tipo ?? TipoUsuario.desconocido;

  bool get esAlumno => _usuario?.esAlumno ?? false;
  bool get esDocente => _usuario?.esDocente ?? false;
  bool get esLaboratorista => _usuario?.esLaboratorista ?? false;

  /// Inicializa la sesión desde el almacenamiento seguro al arrancar la app
  Future<void> inicializar() async {
    final token = await _storage.read(key: 'access_token');
    final nombre = await _storage.read(key: 'usuario_nombre');
    final correo = await _storage.read(key: 'usuario_correo');
    final rol = await _storage.read(key: 'usuario_rol');
    final id = await _storage.read(key: 'usuario_id');
    final externalId = await _storage.read(key: 'usuario_external_id');

    if (token != null && correo != null) {
      _usuario = Usuario(
        id: id ?? '0',
        externalId: externalId ?? '',
        nombre: nombre ?? correo,
        correo: correo,
        tipo: _parseTipo(rol),
      );
      notifyListeners();
    }
  }

  /// Establece el usuario autenticado tras un login exitoso
  Future<void> setUsuario(Usuario u, String token) async {
    _usuario = u;

    // Guardar en almacenamiento seguro
    await _storage.write(key: 'access_token', value: token);
    await _storage.write(key: 'usuario_id', value: u.id);
    await _storage.write(key: 'usuario_nombre', value: u.nombre);
    await _storage.write(key: 'usuario_correo', value: u.correo);
    await _storage.write(key: 'usuario_rol', value: u.tipo.name);
    await _storage.write(key: 'usuario_external_id', value: u.externalId ?? '');

    notifyListeners();
  }

  /// Cierre de sesión
  Future<void> logout() async {
    _usuario = null;
    await _storage.deleteAll();
    notifyListeners();
  }

  /// Convierte el string del rol al enum TipoUsuario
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