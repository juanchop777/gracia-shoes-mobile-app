class Usuario {
  final int? id;
  final String nombre;
  final String email;
  final String password;
  final String rol; // 'admin' o 'cliente'
  final DateTime fechaCreacion;

  Usuario({
    this.id,
    required this.nombre,
    required this.email,
    required this.password,
    required this.rol,
    required this.fechaCreacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'password': password,
      'rol': rol,
      'fechaCreacion': fechaCreacion.toIso8601String(),
    };
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      rol: map['rol'] as String,
      fechaCreacion: DateTime.parse(map['fechaCreacion'] as String),
    );
  }

  Usuario copyWith({
    int? id,
    String? nombre,
    String? email,
    String? password,
    String? rol,
    DateTime? fechaCreacion,
  }) {
    return Usuario(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      password: password ?? this.password,
      rol: rol ?? this.rol,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}






