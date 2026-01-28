// lib/models/persona.dart
class Persona {
  final int idPersona;
  final String nombres;
  final String apellidos;
  final int edad;
  final String sexo;

  Persona({
    required this.idPersona,
    required this.nombres,
    required this.apellidos,
    required this.edad,
    required this.sexo,
  });

  factory Persona.fromJson(Map<String, dynamic> json) {
    return Persona(
      idPersona: json['idPersona'] ?? 0,
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      edad: json['edad'] ?? 0,
      sexo: json['sexo'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idPersona': idPersona,
      'nombres': nombres,
      'apellidos': apellidos,
      'edad': edad,
      'sexo': sexo,
    };
  }

  String get nombreCompleto => '$nombres $apellidos';
}
