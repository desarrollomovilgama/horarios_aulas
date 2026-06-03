library;

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../core/icons/app_icons.dart';
import '../../../core/routes/route_names.dart';
import '../../../core/spacing/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../viewmodel/escaneo_viewmodel.dart';
import '../widgets/qr_overlay.dart';

class QrScannerView extends StatefulWidget {
  const QrScannerView({super.key});

  @override
  State<QrScannerView> createState() => _QrScannerViewState();
}

class _QrScannerViewState extends State<QrScannerView> {
  late final MobileScannerController _controller;
  bool _navegando = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_navegando) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final vm = context.read<EscaneoViewModel>();
    vm.procesarQr(barcode!.rawValue!);

    if (vm.estado == EscaneoEstado.exito && vm.payload != null) {
      _navegando = true;
      await _controller.stop();
      if (!mounted) return;

      await Navigator.of(context).pushNamed(
        RouteNames.aulaInfo,
        arguments: <String, dynamic>{'payload': vm.payload},
      );

      if (!mounted) return;
      vm.reset();
      _navegando = false;
      await _controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EscaneoViewModel>();

    return Padding(
      padding: AppSpacing.paddingScreen,
      child: Column(
        children: [
          Text(
            'Coloca el código QR de la puerta del aula dentro del recuadro.',
            style: AppTypography.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGapLg,
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  // Cámara real en lugar del placeholder negro
                  MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                    errorBuilder: (context, error, child) {
                      return Container(
                        color: AppColors.textPrimary,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                AppIcons.error,
                                color: Colors.white,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No se pudo acceder a la cámara',
                                style: AppTypography.textTheme.bodyMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => _controller.start(),
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  // Marco visual
                  const QrOverlay(),
                  // Mensaje QR ajeno
                  if (vm.estado == EscaneoEstado.qrAjeno)
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Este QR no pertenece al sistema GAMA',
                          style: AppTypography.textTheme.bodyMedium
                              ?.copyWith(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  // Mensaje error
                  if (vm.estado == EscaneoEstado.error)
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          vm.error ?? 'Error al leer el QR',
                          style: AppTypography.textTheme.bodyMedium
                              ?.copyWith(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          AppSpacing.vGapLg,
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.busqueda),
            icon: const Icon(AppIcons.search),
            label: const Text('Búsqueda manual'),
          ),
          AppSpacing.vGapSm,
        ],
      ),
    );
  }
}