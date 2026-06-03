/// =============================================================================
/// usuario_model.dart
/// -----------------------------------------------------------------------------
/// Modelo del usuario autenticado. Apartado 4.1 (Model) del MPF.
/// =============================================================================
library;

enum TipoUsuario { alumno, docente, laboratorista, desconocido }

extension TipoUsuarioLabel on TipoUsuario {
  String get label {
    switch (this) {
      case TipoUsuario.alumno:
        return 'Estudiante';
      case TipoUsuario.docente:
        return 'Docente';
      case TipoUsuario.laboratorista:
        return 'Laboratorista';
      case TipoUsuario.desconocido:
        return 'Sin rol';
    }
  }
}

class Usuario {
  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.tipo,
    this.externalId,
    this.carrera,
    this.grupo,
  });

  final String id;
  final String? externalId;
  final String nombre;
  final String correo;
  final TipoUsuario tipo;
  final String? carrera;
  final String? grupo;

  bool get esAlumno => tipo == TipoUsuario.alumno;
  bool get esDocente => tipo == TipoUsuario.docente;
  bool get esLaboratorista => tipo == TipoUsuario.laboratorista;

  factory Usuario.demo() => const Usuario(
    id: '0',
    nombre: 'Usuario Demo',
    correo: 'demo@toluca.tecnm.mx',
    tipo: TipoUsuario.alumno,
  );
}