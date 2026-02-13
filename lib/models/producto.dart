class Producto {
  final int? id;
  /// ID del producto cuando viene de la API (UUID string).
  final String? apiId;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;
  final String categoria; // 'calzado', 'accesorios', 'bolsos'
  final String? imagenUrl;
  final DateTime fechaCreacion;
  final bool activo;

  Producto({
    this.id,
    this.apiId,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
    required this.categoria,
    this.imagenUrl,
    required this.fechaCreacion,
    this.activo = true,
  });

  /// Identificador único (local o API) para keys y comparaciones.
  String get effectiveId => apiId ?? id.toString();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'imagenUrl': imagenUrl,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'activo': activo ? 1 : 0,
    };
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      descripcion: map['descripcion'] as String,
      precio: (map['precio'] as num).toDouble(),
      stock: map['stock'] as int,
      categoria: map['categoria'] as String,
      imagenUrl: map['imagenUrl'] as String?,
      fechaCreacion: DateTime.parse(map['fechaCreacion'] as String),
      activo: (map['activo'] as int) == 1,
    );
  }

  /// Desde respuesta de la API (id es string UUID, categoria viene como string).
  factory Producto.fromApiMap(Map<String, dynamic> map) {
    final fc = map['fechaCreacion'];
    return Producto(
      id: null,
      apiId: map['id']?.toString(),
      nombre: (map['nombre'] as String?) ?? '',
      descripcion: (map['descripcion'] as String?) ?? '',
      precio: ((map['precio'] as num?) ?? 0).toDouble(),
      stock: (map['stock'] as int?) ?? 0,
      categoria: ((map['categoria'] as String?) ?? '').toLowerCase(),
      imagenUrl: map['imagenUrl'] as String?,
      fechaCreacion: fc != null ? DateTime.tryParse(fc.toString()) ?? DateTime.now() : DateTime.now(),
      activo: map['activo'] != false,
    );
  }

  Producto copyWith({
    int? id,
    String? apiId,
    String? nombre,
    String? descripcion,
    double? precio,
    int? stock,
    String? categoria,
    String? imagenUrl,
    DateTime? fechaCreacion,
    bool? activo,
  }) {
    return Producto(
      id: id ?? this.id,
      apiId: apiId ?? this.apiId,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      categoria: categoria ?? this.categoria,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      activo: activo ?? this.activo,
    );
  }
}






