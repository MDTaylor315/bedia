class Home {
  final int idHogar; // ID del hogar en el servidor
  final String nombre;
  final String direccion;
  final String? imagenUrl; // URL o base64 de la imagen (puede ser null)
  final String? coordenadas; // Coordenadas GPS (puede ser null)
  final List<Space> espacios;
  final List<Guest> invitados; // Lista de invitados/familiares del hogar
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Home({
    required this.idHogar,
    required this.nombre,
    required this.direccion,
    this.imagenUrl,
    this.coordenadas,
    this.espacios = const [],
    this.invitados = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// Copia el objeto con campos opcionales
  Home copyWith({
    int? idHogar,
    String? nombre,
    String? direccion,
    String? imagenUrl,
    String? coordenadas,
    List<Space>? espacios,
    List<Guest>? invitados,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Home(
      idHogar: idHogar ?? this.idHogar,
      nombre: nombre ?? this.nombre,
      direccion: direccion ?? this.direccion,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      coordenadas: coordenadas ?? this.coordenadas,
      espacios: espacios ?? this.espacios,
      invitados: invitados ?? this.invitados,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convierte a JSON
  Map<String, dynamic> toJson() {
    return {
      'idHogar': idHogar,
      'nombre': nombre,
      'direccion': direccion,
      'imagenUrl': imagenUrl,
      'coordenadas': coordenadas,
      'espacios': espacios.map((space) => space.toJson()).toList(),
      'invitados': invitados.map((guest) => guest.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Crea desde JSON - maneja tanto el formato antiguo como el nuevo del servidor
  factory Home.fromJson(Map<String, dynamic> json) {
    // Intentar obtener imagenUrl de múltiples posibles campos
    String? imagenUrl;
    if (json['imagen'] != null) {
      imagenUrl = json['imagen'] as String?;
    } else if (json['imagenUrl'] != null) {
      imagenUrl = json['imagenUrl'] as String?;
    } else if (json['image'] != null) {
      imagenUrl = json['image'] as String?;
    } else if (json['photo'] != null) {
      imagenUrl = json['photo'] as String?;
    }

    return Home(
      idHogar: json['idHogar'] as int? ?? (json['id'] as int?) ?? 0,
      nombre: json['nombre'] as String? ?? json['name'] as String? ?? '',
      direccion:
          json['direccion'] as String? ?? json['address'] as String? ?? '',
      imagenUrl: imagenUrl,
      coordenadas: json['coordenadas'] as String?,
      espacios: (json['espacios'] as List<dynamic>?)
              ?.map((space) => Space.fromJson(space as Map<String, dynamic>))
              .toList() ??
          (json['spaces'] as List<dynamic>?)
              ?.map((space) => Space.fromJson(space as Map<String, dynamic>))
              .toList() ??
          [],
      invitados: (json['invitados'] as List<dynamic>?)
              ?.map((guest) => Guest.fromJson(guest as Map<String, dynamic>))
              .toList() ??
          (json['guests'] as List<dynamic>?)
              ?.map((guest) => Guest.fromJson(guest as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'Home(idHogar: $idHogar, nombre: $nombre, direccion: $direccion, espacios: ${espacios.length})';
  }
}

class Space {
  final int idHogar; // ID del hogar en el servidor
  final String nombre;
  final List<Camera> camaras;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Space({
    required this.idHogar,
    required this.nombre,
    this.camaras = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// Copia el objeto con campos opcionales
  Space copyWith({
    int? idHogar,
    String? nombre,
    List<Camera>? camaras,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Space(
      idHogar: idHogar ?? this.idHogar,
      nombre: nombre ?? this.nombre,
      camaras: camaras ?? this.camaras,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convierte a JSON
  Map<String, dynamic> toJson() {
    return {
      'idHogar': idHogar,
      'nombre': nombre,
      'camaras': camaras.map((camera) => camera.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Crea desde JSON - maneja tanto el formato antiguo como el nuevo del servidor
  factory Space.fromJson(Map<String, dynamic> json) {
    return Space(
      idHogar: json['idHogar'] as int? ?? (json['homeId'] as int?) ?? 0,
      nombre: json['nombre'] as String? ?? json['name'] as String? ?? '',
      camaras: (json['camaras'] as List<dynamic>?)
              ?.map((camera) => Camera.fromJson(camera as Map<String, dynamic>))
              .toList() ??
          (json['cameras'] as List<dynamic>?)
              ?.map((camera) => Camera.fromJson(camera as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'Space(idHogar: $idHogar, nombre: $nombre, camaras: ${camaras.length})';
  }
}

class Camera {
  final int idCamara; // ID de la cámara en el servidor
  final String nombre; // Nombre de la cámara
  final String urlStream; // URL del stream RTSP/HTTP
  final String estado; // ACTIVO, INACTIVO, etc.
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Camera({
    required this.idCamara,
    required this.nombre,
    required this.urlStream,
    this.estado = 'ACTIVO',
    this.createdAt,
    this.updatedAt,
  });

  /// Copia el objeto con campos opcionales
  Camera copyWith({
    int? idCamara,
    String? nombre,
    String? urlStream,
    String? estado,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Camera(
      idCamara: idCamara ?? this.idCamara,
      nombre: nombre ?? this.nombre,
      urlStream: urlStream ?? this.urlStream,
      estado: estado ?? this.estado,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convierte a JSON
  Map<String, dynamic> toJson() {
    return {
      'idCamara': idCamara,
      'nombre': nombre,
      'urlStream': urlStream,
      'estado': estado,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Crea desde JSON - maneja tanto el formato antiguo como el nuevo del servidor
  factory Camera.fromJson(Map<String, dynamic> json) {
    // Si el JSON viene anidado en un objeto "camara", extraerlo
    final data =
        json['camara'] != null ? json['camara'] as Map<String, dynamic> : json;

    return Camera(
      idCamara: data['idCamara'] as int? ?? (data['id'] as int?) ?? 0,
      nombre: data['nombre'] as String? ??
          (data['name'] as String?) ??
          'Cámara sin nombre',
      urlStream: data['urlStream'] as String? ?? (data['url'] as String?) ?? '',
      estado:
          data['estado'] as String? ?? data['status'] as String? ?? 'ACTIVO',
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'] as String)
          : null,
      updatedAt: data['updatedAt'] != null
          ? DateTime.tryParse(data['updatedAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'Camera(idCamara: $idCamara, nombre: $nombre, estado: $estado)';
  }
}

/// Modelo para Invitados/Familiares del hogar
class Guest {
  final int idInvitado;
  final int idHogar;
  final int idUsuario;
  final String nombre;
  final String apellido;
  final String dni;
  final String tipoInvitado; // 'FAMILIAR' o 'INVITADO'
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Guest({
    required this.idInvitado,
    required this.idHogar,
    required this.idUsuario,
    required this.nombre,
    required this.apellido,
    required this.dni,
    required this.tipoInvitado,
    this.createdAt,
    this.updatedAt,
  });

  /// Convierte a JSON
  Map<String, dynamic> toJson() {
    return {
      'idInvitado': idInvitado,
      'idHogar': idHogar,
      'idUsuario': idUsuario,
      'nombre': nombre,
      'apellido': apellido,
      'dni': dni,
      'tipoInvitado': tipoInvitado,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Crea desde JSON
  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      idInvitado: json['idInvitado'] as int? ?? 0,
      idHogar: json['idHogar'] as int? ?? 0,
      idUsuario: json['idUsuario'] as int? ?? 0,
      nombre: json['nombre'] as String? ?? '',
      apellido: json['apellido'] as String? ?? '',
      dni: json['dni'] as String? ?? '',
      tipoInvitado: json['tipoInvitado'] as String? ?? 'FAMILIAR',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'Guest(idInvitado: $idInvitado, nombre: $nombre $apellido, tipo: $tipoInvitado)';
  }
}

/// Modelo para las incidencias detectadas en cámaras
class Incident {
  final int idIncidencia;
  final String? descripcion;
  final String? urlEvidencia; // Base64 de la imagen
  final String estado;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Incident({
    required this.idIncidencia,
    this.descripcion,
    this.urlEvidencia,
    required this.estado,
    this.createdAt,
    this.updatedAt,
  });

  /// Convierte a JSON
  Map<String, dynamic> toJson() {
    return {
      'idIncidencia': idIncidencia,
      'descripcion': descripcion,
      'urlEvidencia': urlEvidencia,
      'estado': estado,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Crea desde JSON
  factory Incident.fromJson(Map<String, dynamic> json) {
    return Incident(
      idIncidencia: json['idIncidencia'] as int? ?? 0,
      descripcion: json['descripcion'] as String?,
      urlEvidencia: json['urlEvidencia'] as String?,
      estado: json['estado'] as String? ?? 'ACTIVO',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'Incident(idIncidencia: $idIncidencia, estado: $estado, createdAt: $createdAt)';
  }
}
