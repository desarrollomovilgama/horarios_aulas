/// =============================================================================
/// aula_info_view.dart
/// -----------------------------------------------------------------------------
/// Vista mostrada tras escanear un QR exitoso.
/// Muestra info del aula, horarios y ausencias del payload QR.
/// =============================================================================
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icons.dart';
import '../../../core/routes/route_names.dart';
import '../../../core/session/session_service.dart';
import '../../../core/spacing/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/primary_button.dart';
import '../model/aula_model.dart';
import '../viewmodel/escaneo_viewmodel.dart';
import '../widgets/docente_actual_card.dart';
import '../widgets/horario_lista.dart';

class AulaInfoView extends StatelessWidget {
  const AulaInfoView({super.key, required this.payload});

  final QrPayload payload;


  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionService>();
    final esAlumno = session.esAlumno;
    final puedeSolicitarApertura = !esAlumno;
    final vm = context.read<EscaneoViewModel>();
    final clases = vm.clasesHoy;
    final claseActual = vm.claseActual;

    return Scaffold(
      appBar: AppBar(title: Text('Aula ${payload.aula.nombre}')),
      body: ListView(
        padding: AppSpacing.paddingScreen,
        children: [
          // Header del aula
          _Encabezado(payload: payload),
          AppSpacing.vGapLg,

          // Docente actual (solo alumnos)
          if (esAlumno && claseActual != null) ...[
            Text(
              'Docente en este momento',
              style: AppTypography.textTheme.titleLarge,
            ),
            AppSpacing.vGapMd,
            DocenteActualCard(clase: claseActual),
            AppSpacing.vGapXl,
          ],

          // Horarios del día
          Text(
            'Horario — ${payload.semestre.nombre}',
            style: AppTypography.textTheme.titleLarge,
          ),
          AppSpacing.vGapMd,
          HorarioLista(clases: clases),

          // Ausencias
          if (payload.ausencias.isNotEmpty) ...[
            AppSpacing.vGapXl,
            Text(
              'Ausencias de docentes',
              style: AppTypography.textTheme.titleLarge,
            ),
            AppSpacing.vGapMd,
            ...payload.ausencias.map(
                  (a) => _AusenciaCard(ausencia: a),
            ),
          ],
          AppSpacing.vGapLg,
          Text(
            'QR generado el: ${payload.generadoEn}',
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.payload});

  final QrPayload payload;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.paddingCard,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                AppIcons.classroom,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    payload.aula.nombre,
                    style: AppTypography.textTheme.headlineSmall,
                  ),
                  Text(
                    '${payload.aula.edificio} • ${payload.aula.nivel}',
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    'Semestre: ${payload.semestre.nombre}',
                    style: AppTypography.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AusenciaCard extends StatelessWidget {
  const _AusenciaCard({required this.ausencia});

  final AusenciaQr ausencia;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.warning.withValues(alpha: 0.12),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.warning,
          child: Icon(AppIcons.warning, color: Colors.white),
        ),
        title: Text(
          ausencia.docente,
          style: AppTypography.textTheme.titleMedium,
        ),
        subtitle: Text(
          '${ausencia.tipo}\nDel ${ausencia.inicio} al ${ausencia.fin}',
          style: AppTypography.textTheme.bodySmall,
        ),
        isThreeLine: true,
      ),
    );
  }
}