class Member {
  final String id;
  final String name;
  final String accessType; // 'Miembro' o 'Invitado'
  final String photoPath; // Ruta local de la foto capturada
  final String? photoUrl; // URL en el servidor después de subir
  final DateTime createdAt;

  Member({
    required this.id,
    required this.name,
    required this.accessType,
    required this.photoPath,
    this.photoUrl,
    required this.createdAt,
  });

  /// Convierte el objeto Member a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'accessType': accessType,
      'photoPath': photoPath,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Crea un objeto Member desde JSON del backend
  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'] as String,
      name: json['name'] as String,
      accessType: json['accessType'] as String,
      photoPath: json['photoPath'] as String,
      photoUrl: json['photoUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  /// Copia el objeto con valores opcionalmente reemplazados
  Member copyWith({
    String? id,
    String? name,
    String? accessType,
    String? photoPath,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      accessType: accessType ?? this.accessType,
      photoPath: photoPath ?? this.photoPath,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
