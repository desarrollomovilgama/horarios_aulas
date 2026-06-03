/// =============================================================================
/// busqueda_viewmodel.dart
/// -----------------------------------------------------------------------------
/// ViewModel del módulo de búsqueda. Apartado 4.3 del MPF.
/// =============================================================================
library;

import 'package:flutter/foundation.dart';
import '../data/busqueda_service.dart';
import '../model/resultado_busqueda.dart';

enum BusquedaEstado { idle, cargando, exito, error }

class BusquedaViewModel extends ChangeNotifier {
  final BusquedaService _service = BusquedaService();

  String _query = '';
  BusquedaEstado _estado = BusquedaEstado.idle;
  String? _error;

  // Datos completos de la API
  List<ResultadoAula> _todasAulas = [];
  List<ResultadoDocente> _todosDocentes = [];
  List<ResultadoMateria> _todasMaterias = [];

  String get query => _query;
  BusquedaEstado get estado => _estado;
  String? get error => _error;
  bool get cargando => _estado == BusquedaEstado.cargando;

  // Getters filtrados localmente
  List<ResultadoAula> get aulas {
    if (_query.isEmpty) return _todasAulas;
    final q = _query.toLowerCase();
    return _todasAulas.where((a) =>
    a.codigo.toLowerCase().contains(q) ||
        a.edificio.toLowerCase().contains(q)
    ).toList();
  }

  List<ResultadoDocente> get docentes {
    if (_query.isEmpty) return _todosDocentes;
    final q = _query.toLowerCase();
    return _todosDocentes.where((d) =>
    d.nombre.toLowerCase().contains(q) ||
        (d.materia?.toLowerCase().contains(q) ?? false)
    ).toList();
  }

  List<ResultadoMateria> get materias {
    if (_query.isEmpty) return _todasMaterias;
    final q = _query.toLowerCase();
    return _todasMaterias.where((m) =>
    m.nombre.toLowerCase().contains(q) ||
        m.grupo.toLowerCase().contains(q) ||
        m.aula.toLowerCase().contains(q)
    ).toList();
  }

  void actualizarQuery(String q) {
    _query = q.trim();
    notifyListeners();
  }

  Future<void> cargarInicial() async {
    _estado = BusquedaEstado.cargando;
    _error = null;
    notifyListeners();

    try {
      final resultados = await Future.wait([
        _service.buscarAulas(''),
        _service.buscarDocentes(''),
        _service.buscarMaterias(''),
      ]);

      _todasAulas = resultados[0] as List<ResultadoAula>;
      _todosDocentes = resultados[1] as List<ResultadoDocente>;
      _todasMaterias = resultados[2] as List<ResultadoMateria>;
      _estado = BusquedaEstado.exito;
    } catch (e) {
      _estado = BusquedaEstado.error;
      _error = e.toString().replaceAll('Exception: ', '');
    }

    notifyListeners();
  }
}