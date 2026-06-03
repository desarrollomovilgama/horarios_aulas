/// =============================================================================
/// qr_decoder_service.dart
/// -----------------------------------------------------------------------------
/// Servicio que decodifica el payload QR de GAMA.
/// Formato: gamaqr://<base64(zlib(JSON))>
/// =============================================================================
library;

import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import '../model/aula_model.dart';

class QrDecoderService {
  static const String _scheme = 'gamaqr://';

  /// Recibe el texto crudo del QR.
  /// Retorna QrPayload si es un QR de GAMA válido.
  /// Retorna null si no es un QR de GAMA.
  /// Lanza Exception si el formato es inválido.
  static QrPayload? decodificar(String rawQr) {
    // 1. Verificar que empiece con gamaqr://
    if (!rawQr.startsWith(_scheme)) {
      return null; // No es un QR de GAMA, ignorar
    }

    try {
      // 2. Extraer la parte base64
      final base64Str = rawQr.substring(_scheme.length);

      // 3. Decodificar base64 → bytes comprimidos
      final comprimido = base64Decode(base64Str);

      // 4. Descomprimir zlib → bytes JSON
      final descomprimido = ZLibDecoder().decodeBytes(
        Uint8List.fromList(comprimido),
      );

      // 5. Convertir bytes → String JSON
      final jsonStr = utf8.decode(descomprimido);

      // 6. Parsear JSON → Map
      final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;

      // 7. Construir QrPayload
      return QrPayload.fromJson(jsonMap);
    } catch (e) {
      throw Exception('QR de GAMA inválido o corrupto: $e');
    }
  }
}