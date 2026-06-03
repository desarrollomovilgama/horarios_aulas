/// =============================================================================
/// estatus_viewmodel.dart
/// -----------------------------------------------------------------------------
/// ViewModel para registro y listado de estatus del docente.
/// =============================================================================
library;

import 'package:flutter/foundation.dart';

import '../../../core/session/session_service.dart';
import '../data/estatus_service.dart';
import '../model/estatus_model.dart';

enum EstatusEstado { idle, cargando, exito, error }

class EstatusViewModel extends ChangeNotifier {
  EstatusViewModel(this._session);

  final SessionService _session;
  final EstatusService _service = EstatusService();

  TipoEstatus _tipoSeleccionado = TipoEstatus.comision;
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  List<EstatusDocente> _historial = [];
  EstatusEstado _estado = EstatusEstado.idle;
  String? _error;

  TipoEstatus get tipoSeleccionado => _tipoSeleccionado;
  DateTime? get fechaInicio => _fechaInicio;
  DateTime? get fechaFin => _fechaFin;
  List<EstatusDocente> get historial => List.unmodifiable(_historial);
  EstatusEstado get estado => _estado;
  String? get error => _error;
  bool get cargando => _estado == EstatusEstado.cargando;

  bool get esValido {
    print('esValido: fechaInicio=$_fechaInicio, fechaFin=$_fechaFin');
    return _fechaInicio != null &&
        _fechaFin != null &&
        !_fechaFin!.isBefore(_fechaInicio!);
  }

  void seleccionarTipo(TipoEstatus t) {
    _tipoSeleccionado = t;
    notifyListeners();
  }

  void cambiarFechaInicio(DateTime d) {
    _fechaInicio = d;
    notifyListeners();
  }

  void cambiarFechaFin(DateTime d) {
    _fechaFin = d;
    notifyListeners();
  }

  Future<void> cargarHistorial() async {
    final externalId = _session.usuario?.externalId?.isNotEmpty == true
        ? _session.usuario!.externalId!
        : _session.usuario?.correo?.split('@')[0] ?? '';
    if (externalId.isEmpty) return;

    _estado = EstatusEstado.cargando;
    notifyListeners();

    try {
      _historial = await _service.obtenerHistorial(externalId);
      _estado = EstatusEstado.exito;
    } catch (e) {
      _estado = EstatusEstado.error;
      _error = e.toString().replaceAll('Exception: ', '');
    }

    notifyListeners();
  }

  Future<bool> registrar() async {
    if (!esValido) return false;

    final externalId = _session.usuario?.externalId?.isNotEmpty == true
        ? _session.usuario!.externalId!
        : _session.usuario?.correo?.split('@')[0] ?? '';
    print('REGISTRAR - externalId: $externalId, usuario: ${_session.usuario?.correo}');
    if (externalId.isEmpty) return false;

    _estado = EstatusEstado.cargando;
    notifyListeners();

    try {
      await _service.registrar(
        externalId: externalId,
        tipo: _tipoSeleccionado,
        fechaInicio: _fechaInicio!,
        fechaFin: _fechaFin!,
      );

      _fechaInicio = null;
      _fechaFin = null;
      _tipoSeleccionado = TipoEstatus.comision;
      _estado = EstatusEstado.exito;
      notifyListeners();
      return true;
    } catch (e) {
      _estado = EstatusEstado.error;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}