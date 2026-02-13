class Pedido {
  final int? id;
  /// ID del pedido cuando viene de la API (UUID string).
  final String? apiId;
  final int usuarioId;
  final String estado; // 'pendiente', 'en_proceso', 'entregado', 'cancelado'
  final double total;
  final String? direccionEntrega;
  final String metodoPago; // 'efectivo_contra_entrega', 'tarjeta', 'transferencia'
  final String tipoEntrega; // 'domicilio', 'tienda'
  final String? telefonoContacto;
  final DateTime fechaCreacion;
  final DateTime? fechaActualizacion;
  final List<DetallePedido> detalles;

  Pedido({
    this.id,
    this.apiId,
    required this.usuarioId,
    required this.estado,
    required this.total,
    this.direccionEntrega,
    this.metodoPago = 'efectivo_contra_entrega',
    this.tipoEntrega = 'domicilio',
    this.telefonoContacto,
    required this.fechaCreacion,
    this.fechaActualizacion,
    this.detalles = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'usuarioId': usuarioId,
      'estado': estado,
      'total': total,
      'direccionEntrega': direccionEntrega,
      'metodoPago': metodoPago,
      'tipoEntrega': tipoEntrega,
      'telefonoContacto': telefonoContacto,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion?.toIso8601String(),
    };
  }

  factory Pedido.fromMap(Map<String, dynamic> map) {
    return Pedido(
      id: map['id'] as int?,
      usuarioId: map['usuarioId'] as int,
      estado: map['estado'] as String,
      total: (map['total'] as num).toDouble(),
      direccionEntrega: map['direccionEntrega'] as String?,
      metodoPago: map['metodoPago'] as String? ?? 'efectivo_contra_entrega',
      tipoEntrega: map['tipoEntrega'] as String? ?? 'domicilio',
      telefonoContacto: map['telefonoContacto'] as String?,
      fechaCreacion: DateTime.parse(map['fechaCreacion'] as String),
      fechaActualizacion: map['fechaActualizacion'] != null
          ? DateTime.parse(map['fechaActualizacion'] as String)
          : null,
    );
  }

  /// Desde respuesta de la API (id y usuario_id son strings).
  factory Pedido.fromApiMap(Map<String, dynamic> map) {
    final items = map['items'] as List?;
    final detalles = items?.map((e) => DetallePedido.fromApiMap(Map<String, dynamic>.from(e as Map))).toList() ?? [];
    final fc = map['fechaCreacion'];
    final fa = map['fechaActualizacion'];
    return Pedido(
      apiId: map['id']?.toString(),
      usuarioId: 0,
      estado: (map['estado'] as String?) ?? 'pendiente',
      total: ((map['total'] as num?) ?? 0).toDouble(),
      fechaCreacion: fc != null ? DateTime.tryParse(fc.toString()) ?? DateTime.now() : DateTime.now(),
      fechaActualizacion: fa != null ? DateTime.tryParse(fa.toString()) : null,
      detalles: detalles,
    );
  }

  Pedido copyWith({
    int? id,
    String? apiId,
    int? usuarioId,
    String? estado,
    double? total,
    String? direccionEntrega,
    String? metodoPago,
    String? tipoEntrega,
    String? telefonoContacto,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
    List<DetallePedido>? detalles,
  }) {
    return Pedido(
      id: id ?? this.id,
      apiId: apiId ?? this.apiId,
      usuarioId: usuarioId ?? this.usuarioId,
      estado: estado ?? this.estado,
      total: total ?? this.total,
      direccionEntrega: direccionEntrega ?? this.direccionEntrega,
      metodoPago: metodoPago ?? this.metodoPago,
      tipoEntrega: tipoEntrega ?? this.tipoEntrega,
      telefonoContacto: telefonoContacto ?? this.telefonoContacto,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      detalles: detalles ?? this.detalles,
    );
  }

  String get metodoPagoLabel {
    switch (metodoPago) {
      case 'efectivo_contra_entrega':
        return 'Efectivo (Contra entrega)';
      case 'tarjeta':
        return 'Tarjeta de crédito/débito';
      case 'transferencia':
        return 'Transferencia bancaria';
      default:
        return metodoPago;
    }
  }

  String get tipoEntregaLabel {
    switch (tipoEntrega) {
      case 'domicilio':
        return 'A domicilio';
      case 'tienda':
        return 'Recoger en tienda';
      default:
        return tipoEntrega;
    }
  }
}

class DetallePedido {
  final int? id;
  final int pedidoId;
  final int productoId;
  /// Nombre del producto cuando viene de la API (items[].producto_nombre).
  final String? productoNombre;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  DetallePedido({
    this.id,
    required this.pedidoId,
    required this.productoId,
    this.productoNombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pedidoId': pedidoId,
      'productoId': productoId,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
      'subtotal': subtotal,
    };
  }

  factory DetallePedido.fromMap(Map<String, dynamic> map) {
    return DetallePedido(
      id: map['id'] as int?,
      pedidoId: map['pedidoId'] as int,
      productoId: map['productoId'] as int,
      cantidad: map['cantidad'] as int,
      precioUnitario: (map['precioUnitario'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }

  /// Desde respuesta de la API (producto_id, producto_nombre, etc.).
  factory DetallePedido.fromApiMap(Map<String, dynamic> map) {
    final pu = map['precio_unitario'] ?? map['precioUnitario'];
    final sub = map['subtotal'];
    final pid = map['producto_id'];
    final pIdInt = pid is int ? pid : (pid != null ? int.tryParse(pid.toString()) : null);
    return DetallePedido(
      pedidoId: 0,
      productoId: pIdInt ?? 0,
      productoNombre: map['producto_nombre']?.toString(),
      cantidad: (map['cantidad'] as int?) ?? 0,
      precioUnitario: (pu as num?)?.toDouble() ?? 0,
      subtotal: (sub as num?)?.toDouble() ?? 0,
    );
  }
}


