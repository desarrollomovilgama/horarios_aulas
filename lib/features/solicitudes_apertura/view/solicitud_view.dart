/// =============================================================================
/// solicitud_view.dart
/// -----------------------------------------------------------------------------
/// Vista de solicitud de apertura/cierre de un laboratorio.
/// =============================================================================
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icons.dart';
import '../../../core/routes/route_names.dart';
import '../../../core/spacing/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/primary_button.dart';
import '../model/solicitud_model.dart';
import '../viewmodel/solicitud_viewmodel.dart';
import '../widgets/solicitud_card.dart';

class SolicitudView extends StatelessWidget {
  const SolicitudView({
    super.key,
    required this.codigoLab,
    required this.docente,
    required this.grupo,
    required this.materia,
  });

  final String codigoLab;
  final String docente;
  final String grupo;
  final String materia;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SolicitudViewModel(),
      child: _Scaffold(
        codigoLab: codigoLab,
        docente: docente,
        grupo: grupo,
        materia: materia,
      ),
    );
  }
}

class _Scaffold extends StatelessWidget {
  const _Scaffold({
    required this.codigoLab,
    required this.docente,
    required this.grupo,
    required this.materia,
  });

  final String codigoLab;
  final String docente;
  final String grupo;
  final String materia;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SolicitudViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitud de apertura')),
      body: ListView(
        padding: AppSpacing.paddingScreen,
        children: [
          Text('Tipo de solicitud',
              style: AppTypography.textTheme.titleMedium),
          AppSpacing.vGapSm,
          SegmentedButton<TipoSolicitud>(
            segments: const [
              ButtonSegment(
                value: TipoSolicitud.apertura,
                label: Text('Apertura'),
                icon: Icon(AppIcons.doorOpen),
              ),
              ButtonSegment(
                value: TipoSolicitud.cierre,
                label: Text('Cierre'),
                icon: Icon(AppIcons.doorClosed),
              ),
            ],
            selected: {vm.tipo},
            onSelectionChanged: (s) => vm.cambiarTipo(s.first),
          ),
          AppSpacing.vGapXl,
          SolicitudCard(
            codigoLab: codigoLab,
            docente: docente,
            grupo: grupo,
            materia: materia,
          ),
          AppSpacing.vGapXxl,
          if (vm.estado == EstadoEnvio.enviando)
            const Center(child: CircularProgressIndicator())
          else
            PrimaryButton(
              label: 'Confirmar solicitud',
              icon: AppIcons.success,
              onPressed: () => vm.enviarSolicitud(
                context: context,
                codigoLab: codigoLab,
                docente: docente,
                grupo: grupo,
                materia: materia,
              ),
            ),
          if (vm.estado == EstadoEnvio.error) ...[
            AppSpacing.vGapMd,
            Text(
              vm.error ?? 'Error al enviar la solicitud',
              style: AppTypography.textTheme.bodySmall?.copyWith(
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}