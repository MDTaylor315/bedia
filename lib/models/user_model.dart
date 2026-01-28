// lib/models/usuario.dart

import 'package:intruder_alert/models/person_model.dart';

class Usuario {
  final int idUsuario;
  final String usuario;
  final Persona persona;
  final List<dynamic> roles;

  Usuario({
    required this.idUsuario,
    required this.usuario,
    required this.persona,
    required this.roles,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['idUsuario'] ?? 0,
      usuario: json['usuario'] ?? '',
      persona: Persona.fromJson(json['persona'] ?? {}),
      roles: json['roles'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idUsuario': idUsuario,
      'usuario': usuario,
      'persona': persona.toJson(),
      'roles': roles,
    };
  }
}
