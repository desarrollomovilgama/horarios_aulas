/// =============================================================================
/// estatus_service.dart
/// -----------------------------------------------------------------------------
/// Servicio de estatus del docente contra la API.
/// =============================================================================
library;

import 'package:dio/dio.dart';
import '../../../core/services/api_service.dart';
import '../../../core/session/session_service.dart';
import '../model/estatus_model.dart';

class EstatusService {
  final Dio _dio = ApiService.dio;

  /// Obtiene el historial de ausencias del docente
  Future<List<EstatusDocente>> obtenerHistorial(String externalId) async {
    try {
      final response = await _dio.get('/api/ausencias', queryParameters: {
        'docente': externalId,
      });

      final data = response.data as List;
      return data.map((a) => EstatusDocente(
        id: a['id'],
        tipo: _parseTipo(a['tipo']),
        fechaInicio: DateTime.parse(a['inicio']),
        fechaFin: DateTime.parse(a['fin']),
        observaciones: a['observaciones'],
      )).toList();
    } on DioException {
      throw Exception('Error al cargar el historial.');
    }
  }

  /// Registra una nueva ausencia
  Future<void> registrar({
    required String externalId,
    required TipoEstatus tipo,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    String? observaciones,
  }) async {
    try {
      await _dio.post('/api/ausencias', data: {
        'teacher_external_id': externalId,
        'absence_type_id': _parseId(tipo),
        'start_date': fechaInicio.toIso8601String().split('T')[0],
        'end_date': fechaFin.toIso8601String().split('T')[0],
        'observations': observaciones,
      });
    } on DioException catch (e) {
      print('ERROR REGISTRO: ${e.response?.data}');
      if (e.response?.statusCode == 422) {
        final message = e.response?.data['message'] ?? 'Error de validación.';
        throw Exception(message);
      }
      throw Exception('Error al registrar el estatus.');
    }
  }

  TipoEstatus _parseTipo(String? tipo) {
    switch (tipo) {
      case 'Comisión':
        return TipoEstatus.comision;
      case 'Junta':
        return TipoEstatus.junta;
      case 'Incapacidad':
        return TipoEstatus.incapacidad;
      case 'Permiso Económico':
        return TipoEstatus.permiso;
      case 'Otro':
        return TipoEstatus.otro;
      default:
        return TipoEstatus.otro;
    }
  }

  int _parseId(TipoEstatus tipo) {
    switch (tipo) {
      case TipoEstatus.comision:
        return 1;
      case TipoEstatus.junta:
        return 2;
      case TipoEstatus.incapacidad:
        return 3;
      case TipoEstatus.permiso:
        return 4;
      case TipoEstatus.otro:
        return 5;
      default:
        return 5;
    }
  }
}