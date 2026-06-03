/// =============================================================================
/// aula_detalle_view.dart
/// -----------------------------------------------------------------------------
/// Detalle de un aula con datos reales de la API.
/// =============================================================================
library;

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../core/services/api_service.dart';
import '../../../core/spacing/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../escaneo_qr/model/aula_model.dart';
import '../../escaneo_qr/widgets/horario_lista.dart';

class AulaDetalleView extends StatefulWidget {
  const AulaDetalleView({
    super.key,
    required this.aulaId,
    required this.codigoAula,
  });

  final int aulaId;
  final String codigoAula;

  @override
  State<AulaDetalleView> createState() => _AulaDetalleViewState();
}

class _AulaDetalleViewState extends State<AulaDetalleView> {
  final Dio _dio = ApiService.dio;
  List<ClaseHorario> _clases = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarHorarios();
  }

  Future<void> _cargarHorarios() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final response = await _dio.get('/api/horarios', queryParameters: {
        'classroom_id': widget.aulaId,
      });

      final data = response.data as List;
      setState(() {
        _clases = data.map((h) => ClaseHorario(
          materia: h['materia'] ?? '',
          docente: h['docente'] ?? '',
          grupo: h['grupo'] ?? '',
          horaInicio: h['hora_inicio'] ?? '',
          horaFin: h['hora_fin'] ?? '',
        )).toList();
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar horarios.';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Aula ${widget.codigoAula}')),
      body: Builder(
        builder: (_) {
          if (_cargando) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_error != null) {
            return ErrorState(
              title: 'Error',
              message: _error,
              onRetry: _cargarHorarios,
            );
          }

          return ListView(
            padding: AppSpacing.paddingScreen,
            children: [
              Text(
                'Horarios registrados',
                style: AppTypography.textTheme.titleLarge,
              ),
              AppSpacing.vGapMd,
              if (_clases.isEmpty)
                const EmptyState(
                  title: 'Sin horarios',
                  message: 'No hay horarios registrados para esta aula.',
                )
              else
                HorarioLista(clases: _clases),
            ],
          );
        },
      ),
    );
  }
}