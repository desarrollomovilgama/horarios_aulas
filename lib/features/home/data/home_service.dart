/// =============================================================================
/// home_service.dart
/// -----------------------------------------------------------------------------
/// Servicio del home contra la API.
/// =============================================================================
library;

import 'package:dio/dio.dart';
import '../../../core/services/api_service.dart';

class HomeService {
  final Dio _dio = ApiService.dio;

  /// Obtiene la clase actual basándose en el día y hora actuales
  Future<Map<String, dynamic>?> obtenerClaseActual() async {
    try {
      const dias = [
        'monday', 'tuesday', 'wednesday', 'thursday',
        'friday', 'saturday', 'sunday',
      ];
      final ahora = DateTime.now();
      final diaHoy = dias[ahora.weekday - 1];
      final horaActual =
          '${ahora.hour.toString().padLeft(2, '0')}:${ahora.minute.toString().padLeft(2, '0')}:00';

      final response = await _dio.get('/api/horarios', queryParameters: {
        'dia': diaHoy,
      });

      final data = response.data as List;
      if (data.isEmpty) return null;

      // Buscar clase activa en este momento
      for (final h in data) {
        final inicio = h['hora_inicio'] as String;
        final fin = h['hora_fin'] as String;

        if (horaActual.compareTo(inicio) >= 0 &&
            horaActual.compareTo(fin) < 0) {
          return {
            'materia': h['materia'] ?? '',
            'docente': h['docente'] ?? '',
            'aula': h['aula'] ?? '',
            'horario': '${h['hora_inicio']} — ${h['hora_fin']}',
          };
        }
      }

      // Si no hay clase activa, retornar la próxima
      for (final h in data) {
        final inicio = h['hora_inicio'] as String;
        if (horaActual.compareTo(inicio) < 0) {
          return {
            'materia': h['materia'] ?? '',
            'docente': h['docente'] ?? '',
            'aula': h['aula'] ?? '',
            'horario': '${h['hora_inicio']} — ${h['hora_fin']}',
          };
        }
      }

      return null;
    } on DioException {
      return null;
    }
  }
}