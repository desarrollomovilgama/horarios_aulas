/// =============================================================================
/// busqueda_service.dart
/// -----------------------------------------------------------------------------
/// Servicio de búsqueda contra la API. Apartado 5.2 del MPF.
/// =============================================================================
library;

import 'package:dio/dio.dart';

import '../../../core/services/api_service.dart';
import '../model/resultado_busqueda.dart';

class BusquedaService {
  final Dio _dio = ApiService.dio;

  /// Buscar aulas
  Future<List<ResultadoAula>> buscarAulas(String query) async {
    try {
      final response = await _dio.get('/api/aulas', queryParameters: {
        if (query.isNotEmpty) 'q': query,
      });

      final data = response.data as List;
      return data.map((a) => ResultadoAula(
        codigo: a['codigo'] ?? '',
        edificio: a['edificio'] ?? '',
        disponible: a['disponible'] == 1 || a['disponible'] == true,
      )).toList();
    } on DioException catch (e) {
      print('ERROR AULAS: ${e.message}');
      throw Exception('Error al buscar aulas.');
    }
  }

  /// Buscar horarios (materias y docentes)
  Future<List<ResultadoMateria>> buscarMaterias(String query) async {
    try {
      final response = await _dio.get('/api/horarios', queryParameters: {
        if (query.isNotEmpty) 'q': query,
      });

      final data = response.data as List;
      return data.map((h) => ResultadoMateria(
        nombre: h['materia'] ?? '',
        grupo: h['grupo'] ?? '',
        aula: h['aula'] ?? '',
        horario: '${h['hora_inicio']} — ${h['hora_fin']}',
      )).toList();
    } on DioException {
      throw Exception('Error al buscar materias.');
    }
  }

  /// Buscar docentes
  Future<List<ResultadoDocente>> buscarDocentes(String query) async {
    try {
      final response = await _dio.get('/api/horarios', queryParameters: {
        if (query.isNotEmpty) 'q': query,
      });

      final data = response.data as List;

      // Agrupar por docente
      final Map<String, ResultadoDocente> docentesMap = {};
      for (final h in data) {
        final nombre = h['docente'] ?? '';
        if (nombre.isNotEmpty && !docentesMap.containsKey(nombre)) {
          docentesMap[nombre] = ResultadoDocente(
            nombre: nombre,
            tieneClase: true,
            aula: h['aula'],
            materia: h['materia'],
          );
        }
      }

      return docentesMap.values.toList();
    } on DioException {
      throw Exception('Error al buscar docentes.');
    }
  }
}