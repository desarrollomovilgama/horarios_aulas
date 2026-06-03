// =============================================================================
// widget_test.dart
// -----------------------------------------------------------------------------
// Test mínimo de smoke. Solo verifica que la app arranca sin excepciones.
// =============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:control_aulas/core/session/session_service.dart';
import 'package:control_aulas/main.dart';

void main() {
  testWidgets('La app arranca sin excepciones', (WidgetTester tester) async {
    final session = SessionService();
    await tester.pumpWidget(ControlAulasApp(sessionService: session));
    await tester.pump();
  });
}