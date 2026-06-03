/// =============================================================================
/// aula_model.dart
/// -----------------------------------------------------------------------------
/// Modelos de datos que vienen dentro del payload QR.
/// =============================================================================
library;

class AulaQr {
  const AulaQr({
    required this.id,
    required this.nombre,
    required this.edificio,
    required this.nivel,
  });

  final int id;
  final String nombre;
  final String edificio;
  final String nivel;

  factory AulaQr.fromJson(Map<String, dynamic> json) {
    return AulaQr(
      id: json['id'] as int,
      nombre: json['name'] as String,
      edificio: json['building'] as String,
      nivel: json['level'] as String,
    );
  }
}

class SemestreQr {
  const SemestreQr({
    required this.id,
    required this.nombre,
    required this.inicio,
    required this.fin,
  });

  final int id;
  final String nombre;
  final String inicio;
  final String fin;

  factory SemestreQr.fromJson(Map<String, dynamic> json) {
    return SemestreQr(
      id: json['id'] as int,
      nombre: json['name'] as String,
      inicio: json['start'] as String,
      fin: json['end'] as String,
    );
  }
}

class HorarioQr {
  const HorarioQr({
    required this.materia,
    required this.grupo,
    required this.docente,
    required this.diaSemana,
    required this.horaInicio,
    required this.horaFin,
  });

  final String materia;
  final String grupo;
  final String docente;
  final String diaSemana;
  final String horaInicio;
  final String horaFin;

  String get horarioCompleto => '$horaInicio — $horaFin';

  factory HorarioQr.fromJson(Map<String, dynamic> json) {
    return HorarioQr(
      materia: json['subject'] as String,
      grupo: json['group'] as String,
      docente: json['teacher'] as String,
      diaSemana: json['weekday'] as String,
      horaInicio: json['start_time'] as String,
      horaFin: json['end_time'] as String,
    );
  }
}

class AusenciaQr {
  const AusenciaQr({
    required this.docente,
    required this.tipo,
    required this.inicio,
    required this.fin,
  });

  final String docente;
  final String tipo;
  final String inicio;
  final String fin;

  factory AusenciaQr.fromJson(Map<String, dynamic> json) {
    return AusenciaQr(
      docente: json['teacher'] as String,
      tipo: json['type'] as String,
      inicio: json['start'] as String,
      fin: json['end'] as String,
    );
  }
}

class QrPayload {
  const QrPayload({
    required this.version,
    required this.token,
    required this.aula,
    required this.semestre,
    required this.horarios,
    required this.ausencias,
    required this.generadoEn,
  });

  final int version;
  final String token;
  final AulaQr aula;
  final SemestreQr semestre;
  final List<HorarioQr> horarios;
  final List<AusenciaQr> ausencias;
  final String generadoEn;

  factory QrPayload.fromJson(Map<String, dynamic> json) {
    return QrPayload(
      version: json['v'] as int,
      token: json['token'] as String,
      aula: AulaQr.fromJson(json['classroom'] as Map<String, dynamic>),
      semestre: SemestreQr.fromJson(json['semester'] as Map<String, dynamic>),
      horarios: (json['schedules'] as List)
          .map((e) => HorarioQr.fromJson(e as Map<String, dynamic>))
          .toList(),
      ausencias: json['absences'] != null
          ? (json['absences'] as List)
          .map((e) => AusenciaQr.fromJson(e as Map<String, dynamic>))
          .toList()
          : [],
      generadoEn: json['generated_at'] as String,
    );
  }
}

// Mantenemos estos para compatibilidad con widgets existentes
class Aula {
  const Aula({
    required this.codigo,
    required this.edificio,
    required this.tipo,
  });

  final String codigo;
  final String edificio;
  final TipoAula tipo;

  bool get esLaboratorio => tipo == TipoAula.laboratorio;
}

enum TipoAula { regular, laboratorio }

class ClaseHorario {
  const ClaseHorario({
    required this.materia,
    required this.docente,
    required this.grupo,
    required this.horaInicio,
    required this.horaFin,
    this.estatus = EstatusClase.clase,
  });

  final String materia;
  final String docente;
  final String grupo;
  final String horaInicio;
  final String horaFin;
  final EstatusClase estatus;

  String get horarioCompleto => '$horaInicio — $horaFin';

  // Construye un ClaseHorario desde un HorarioQr
  factory ClaseHorario.fromHorarioQr(HorarioQr h) {
    return ClaseHorario(
      materia: h.materia,
      docente: h.docente,
      grupo: h.grupo,
      horaInicio: h.horaInicio,
      horaFin: h.horaFin,
    );
  }
}

enum EstatusClase { clase, comision, junta, incapacidad, permiso, otro }