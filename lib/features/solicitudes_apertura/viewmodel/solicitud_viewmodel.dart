/// =============================================================================
/// solicitud_viewmodel.dart
/// -----------------------------------------------------------------------------
/// ViewModel del módulo solicitudes de apertura.
/// =============================================================================
library;

import 'package:flutter/material.dart';

import '../../../core/routes/route_names.dart';
import '../model/solicitud_model.dart';

enum EstadoEnvio { idle, enviando, exito, error }

class SolicitudViewModel extends ChangeNotifier {
  TipoSolicitud _tipo = TipoSolicitud.apertura;
  EstadoEnvio _estado = EstadoEnvio.idle;
  String? _error;

  TipoSolicitud get tipo => _tipo;
  EstadoEnvio get estado => _estado;
  String? get error => _error;

  void cambiarTipo(TipoSolicitud t) {
    _tipo = t;
    notifyListeners();
  }

  Future<void> enviarSolicitud({
    required BuildContext context,
    required String codigoLab,
    required String docente,
    required String grupo,
    required String materia,
  }) async {
    _estado = EstadoEnvio.enviando;
    _error = null;
    notifyListeners();

    try {
      // TODO: conectar con API cuando esté lista
      // Por ahora simulamos un delay de red
      await Future.delayed(const Duration(seconds: 1));

      _estado = EstadoEnvio.exito;
      notifyListeners();

      if (context.mounted) {
        Navigator.of(context).pushReplacementNamed(
          RouteNames.confirmacionSolicitud,
        );
      }
    } catch (e) {
      _estado = EstadoEnvio.error;
      _error = 'No se pudo enviar la solicitud. Intenta de nuevo.';
      notifyListeners();
    }
  }
}