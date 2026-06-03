/// =============================================================================
/// escaneo_viewmodel.dart
/// -----------------------------------------------------------------------------
/// ViewModel del módulo de escaneo QR. Apartado 4.3 del MPF.
/// =============================================================================
library;

import 'package:flutter/material.dart';
import '../data/qr_decoder_service.dart';
import '../model/aula_model.dart';

enum EscaneoEstado { idle, escaneando, exito, error, qrAjeno }

class EscaneoViewModel extends ChangeNotifier {
  EscaneoEstado _estado = EscaneoEstado.idle;
  QrPayload? _payload;
  String? _error;
  bool _procesando = false;

  EscaneoEstado get estado => _estado;
  QrPayload? get payload => _payload;
  String? get error => _error;
  bool get procesando => _procesando;

  void procesarQr(String rawQr) {
    if (_procesando) return;
    _procesando = true;

    try {
      final resultado = QrDecoderService.decodificar(rawQr);

      if (resultado == null) {
        _estado = EscaneoEstado.qrAjeno;
        _procesando = false;
        notifyListeners();
        return;
      }

      _payload = resultado;
      _estado = EscaneoEstado.exito;
      _error = null;
    } catch (e) {
      _estado = EscaneoEstado.error;
      _error = 'No se pudo leer el código QR. Intenta de nuevo.';
    } finally {
      _procesando = false;
      notifyListeners();
    }
  }

  /// Convierte los horarios del payload a ClaseHorario para los widgets
  List<ClaseHorario> get clases {
    if (_payload == null) return [];
    return _payload!.horarios
        .map((h) => ClaseHorario.fromHorarioQr(h))
        .toList();
  }
  /// Filtra los horarios por el día actual
  List<ClaseHorario> get clasesHoy {
    if (_payload == null) return [];

    const dias = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];

    // DateTime.now().weekday: 1=Lunes, 7=Domingo
    final diaHoy = dias[DateTime.now().weekday - 1];

    return _payload!.horarios
        .where((h) => h.diaSemana == diaHoy)
        .map((h) => ClaseHorario.fromHorarioQr(h))
        .toList();
  }

  /// Retorna la clase actual basándose en la hora actual
  ClaseHorario? get claseActual {
    if (_payload == null) return null;
    final ahora = TimeOfDay.now();
    for (final clase in clases) {
      final partsInicio = clase.horaInicio.split(':');
      final partsFin = clase.horaFin.split(':');
      final inicio = TimeOfDay(
        hour: int.parse(partsInicio[0]),
        minute: int.parse(partsInicio[1]),
      );
      final fin = TimeOfDay(
        hour: int.parse(partsFin[0]),
        minute: int.parse(partsFin[1]),
      );
      final ahoraMinutos = ahora.hour * 60 + ahora.minute;
      final inicioMinutos = inicio.hour * 60 + inicio.minute;
      final finMinutos = fin.hour * 60 + fin.minute;
      if (ahoraMinutos >= inicioMinutos && ahoraMinutos < finMinutos) {
        return clase;
      }
    }
    return null;
  }

  void reset() {
    _estado = EscaneoEstado.idle;
    _payload = null;
    _error = null;
    _procesando = false;
    notifyListeners();
  }
}