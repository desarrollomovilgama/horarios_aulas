/// =============================================================================
/// perfil_view.dart
/// -----------------------------------------------------------------------------
/// Pestaña de Perfil. Punto de entrada a estatus, historial, cierre de sesión.
///
/// Las opciones visibles dependen del rol del usuario autenticado:
///   - Estudiante: solo "Consulta de aulas" + cierre de sesión.
///   - Docente / Laboratorista: además registro e historial de estatus.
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
import '../viewmodel/perfil_viewmodel.dart';
import '../widgets/menu_opcion.dart';
import '../widgets/perfil_header.dart';

class PerfilView extends StatelessWidget {
  const PerfilView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => PerfilViewModel(ctx.read<SessionService>()),
      child: const _Scaffold(),
    );
  }
}

class _Scaffold extends StatelessWidget {
  const _Scaffold();

  void _logout(BuildContext context) {
    context.read<PerfilViewModel>().cerrarSesion();
    Navigator.of(context).pushNamedAndRemoveUntil(
      RouteNames.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PerfilViewModel>();
    return ListView(
      padding: AppSpacing.paddingScreen,
      children: [
        PerfilHeader(nombre: vm.nombre, rol: vm.rol, correo: vm.correo),
        if (vm.esAlumno && (vm.carrera != null || vm.grupo != null)) ...[
          AppSpacing.vGapSm,
          _DatosAcademicos(carrera: vm.carrera, grupo: vm.grupo),
        ],
        AppSpacing.vGapXl,
        // Opciones disponibles para todos los roles.
        MenuOpcion(
          icon: AppIcons.classroom,
          label: 'Consulta de aulas',
          onTap: () =>
              Navigator.of(context).pushNamed(RouteNames.consultaAulas),
        ),
        AppSpacing.vGapSm,
        MenuOpcion(
          icon: AppIcons.qrScan,
          label: 'Escanear código del aula',
          onTap: () => Navigator.of(context).pushNamed(RouteNames.qrScanner),
        ),
        // Opciones exclusivas del docente / laboratorista.
        if (!vm.esAlumno) ...[
          AppSpacing.vGapSm,
          MenuOpcion(
            icon: AppIcons.clipboardList,
            label: 'Registrar mi estatus',
            onTap: () =>
                Navigator.of(context).pushNamed(RouteNames.registroEstatus),
          ),
          AppSpacing.vGapSm,
          MenuOpcion(
            icon: AppIcons.calendar,
            label: 'Historial de estatus',
            onTap: () =>
                Navigator.of(context).pushNamed(RouteNames.listaEstatus),
          ),
        ],
        AppSpacing.vGapXl,
        MenuOpcion(
          icon: AppIcons.logout,
          label: 'Cerrar sesión',
          color: AppColors.error,
          onTap: () => _logout(context),
        ),
      ],
    );
  }
}

class _DatosAcademicos extends StatelessWidget {
  const _DatosAcademicos({this.carrera, this.grupo});

  final String? carrera;
  final String? grupo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.paddingCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (carrera != null)
              Row(
                children: [
                  const Icon(AppIcons.subject,
                      size: 18, color: AppColors.textSecondary),
                  AppSpacing.hGapSm,
                  Expanded(
                    child: Text(
                      carrera!,
                      style: AppTypography.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            if (carrera != null && grupo != null) AppSpacing.vGapXs,
            if (grupo != null)
              Row(
                children: [
                  const Icon(AppIcons.student,
                      size: 18, color: AppColors.textSecondary),
                  AppSpacing.hGapSm,
                  Text(
                    'Grupo: $grupo',
                    style: AppTypography.textTheme.bodyMedium,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
