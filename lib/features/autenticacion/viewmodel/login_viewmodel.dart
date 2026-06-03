/// =============================================================================
/// login_viewmodel.dart
/// -----------------------------------------------------------------------------
/// ViewModel del módulo de autenticación. Apartado 4.3 del MPF.
/// =============================================================================
library;

import 'package:flutter/foundation.dart';

import '../../../core/session/session_service.dart';
import '../data/auth_service.dart';
import '../model/usuario_model.dart';

enum LoginEstado { idle, cargando, exito, error }

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._session);

  final SessionService _session;
  final AuthService _authService = AuthService();

  LoginEstado _estado = LoginEstado.idle;
  String? _error;
  Usuario? _usuario;

  LoginEstado get estado => _estado;
  String? get error => _error;
  Usuario? get usuario => _usuario;
  bool get cargando => _estado == LoginEstado.cargando;

  Future<bool> iniciarSesion({
    required String usuario,
    required String password,
  }) async {
    final correo = usuario.trim();

    if (correo.isEmpty || password.isEmpty) {
      _setError('Usuario y contraseña son obligatorios.');
      return false;
    }

    _estado = LoginEstado.cargando;
    _error = null;
    notifyListeners();

    try {
      final resultado = await _authService.login(
        email: correo,
        password: password,
      );

      final token = resultado['token'] as String;
      final usuarioAutenticado = resultado['usuario'] as Usuario;

      await _session.setUsuario(usuarioAutenticado, token);

      _usuario = usuarioAutenticado;
      _estado = LoginEstado.exito;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  void _setError(String mensaje) {
    _estado = LoginEstado.error;
    _error = mensaje;
    notifyListeners();
  }

  void reset() {
    _estado = LoginEstado.idle;
    _error = null;
    notifyListeners();
  }
}