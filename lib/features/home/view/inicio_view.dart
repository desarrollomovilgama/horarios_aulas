/// =============================================================================
/// inicio_view.dart
/// -----------------------------------------------------------------------------
/// Pestaña "Inicio" del BottomNavigationBar.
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
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../autenticacion/model/usuario_model.dart';
import '../viewmodel/home_viewmodel.dart';
import '../widgets/clase_actual_card.dart';

class InicioView extends StatefulWidget {
  const InicioView({super.key});

  @override
  State<InicioView> createState() => _InicioViewState();
}

class _InicioViewState extends State<InicioView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().cargarClaseActual();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionService>();
    final vm = context.watch<HomeViewModel>();
    final usuario = session.usuario;
    final nombre = usuario?.nombre ?? 'Invitado(a)';
    final rolLabel = (usuario?.tipo ?? TipoUsuario.desconocido).label;
    final esAlumno = session.esAlumno;

    return ListView(
      padding: AppSpacing.paddingScreen,
      children: [
        Text('Bienvenido(a)', style: AppTypography.textTheme.headlineMedium),
        Text(
          '$nombre • $rolLabel',
          style: AppTypography.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        AppSpacing.vGapXl,
        SectionHeader(
          title: esAlumno ? 'Tu próxima clase' : 'Tu próxima sesión',
        ),
        AppSpacing.vGapMd,

        // Clase actual
        if (vm.cargandoClase)
          const Center(child: CircularProgressIndicator())
        else if (vm.claseActual != null)
          ClaseActualCard(
            materia: vm.claseActual!['materia'] ?? '',
            docente: vm.claseActual!['docente'] ?? '',
            aula: vm.claseActual!['aula'] ?? '',
            horario: vm.claseActual!['horario'] ?? '',
          )
        else
          const EmptyState(
            title: 'Sin clases por ahora',
            message: 'No hay clases registradas para este momento.',
            icon: Icons.event_available_outlined,
          ),

        AppSpacing.vGapXxl,
        const SectionHeader(title: 'Accesos rápidos'),
        AppSpacing.vGapMd,
        _AccesoRapido(
          icon: AppIcons.qrScan,
          label: 'Escanear código del aula',
          onTap: () => Navigator.of(context).pushNamed(RouteNames.qrScanner),
        ),
        AppSpacing.vGapMd,
        _AccesoRapido(
          icon: AppIcons.classroom,
          label: 'Consulta de aulas',
          onTap: () =>
              Navigator.of(context).pushNamed(RouteNames.consultaAulas),
        ),
        AppSpacing.vGapMd,
        _AccesoRapido(
          icon: AppIcons.search,
          label: 'Buscar docente o materia',
          onTap: () => Navigator.of(context).pushNamed(RouteNames.busqueda),
        ),
        if (!esAlumno) ...[
          AppSpacing.vGapMd,
          _AccesoRapido(
            icon: AppIcons.clipboardList,
            label: 'Registrar mi estatus',
            onTap: () =>
                Navigator.of(context).pushNamed(RouteNames.registroEstatus),
          ),
        ],
      ],
    );
  }
}

class _AccesoRapido extends StatelessWidget {
  const _AccesoRapido({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label, style: AppTypography.textTheme.titleMedium),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}