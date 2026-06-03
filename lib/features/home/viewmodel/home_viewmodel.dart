/// =============================================================================
/// home_viewmodel.dart
/// -----------------------------------------------------------------------------
/// ViewModel del shell principal. Apartado 4.3 del MPF.
/// =============================================================================
library;

import 'package:flutter/foundation.dart';
import '../data/home_service.dart';

class HomeViewModel extends ChangeNotifier {
  final HomeService _service = HomeService();

  int _indiceActual = 0;
  int get indiceActual => _indiceActual;

  // Clase actual
  Map<String, dynamic>? _claseActual;
  bool _cargandoClase = false;

  Map<String, dynamic>? get claseActual => _claseActual;
  bool get cargandoClase => _cargandoClase;

  void cambiarIndice(int i) {
    if (i == _indiceActual) return;
    _indiceActual = i;
    notifyListeners();
  }

  Future<void> cargarClaseActual() async {
    _cargandoClase = true;
    notifyListeners();

    _claseActual = await _service.obtenerClaseActual();

    _cargandoClase = false;
    notifyListeners();
  }
}