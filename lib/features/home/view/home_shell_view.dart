/// =============================================================================
/// home_shell_view.dart
/// -----------------------------------------------------------------------------
/// Shell principal con BottomNavigationBar.
/// =============================================================================
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icons.dart';
import '../../busqueda/view/busqueda_view.dart';
import '../../escaneo_qr/view/qr_scanner_view.dart';
import '../../perfil/view/perfil_view.dart';
import '../viewmodel/home_viewmodel.dart';
import 'inicio_view.dart';

class HomeShellView extends StatelessWidget {
  const HomeShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
      child: const _HomeShellScaffold(),
    );
  }
}

class _HomeShellScaffold extends StatelessWidget {
  const _HomeShellScaffold();

  static const _titulos = ['Inicio', 'Escanear QR', 'Búsqueda', 'Perfil'];

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final indice = vm.indiceActual;

    return Scaffold(
      appBar: AppBar(title: Text(_titulos[indice])),
      // Usamos esto en lugar de IndexedStack para que el scanner
      // solo exista cuando la pestaña está activa
      body: _buildBody(indice),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indice,
        onTap: vm.cambiarIndice,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(AppIcons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.qrScan),
            label: 'Escanear',
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.search),
            label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.profile),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _buildBody(int indice) {
    switch (indice) {
      case 0:
        return const InicioView();
      case 1:
        return const QrScannerView();
      case 2:
        return const BusquedaView();
      case 3:
        return const PerfilView();
      default:
        return const InicioView();
    }
  }
}