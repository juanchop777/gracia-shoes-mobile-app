class Contabilidad {
  final double ingresos;
  final double gastos;
  final double balance;
  final int totalProductos;
  final int totalPedidos;
  final int pedidosPendientes;
  final int pedidosEntregados;
  final int pedidosCancelados;

  Contabilidad({
    required this.ingresos,
    required this.gastos,
    required this.balance,
    required this.totalProductos,
    required this.totalPedidos,
    required this.pedidosPendientes,
    required this.pedidosEntregados,
    required this.pedidosCancelados,
  });

  Map<String, dynamic> toMap() {
    return {
      'ingresos': ingresos,
      'gastos': gastos,
      'balance': balance,
      'totalProductos': totalProductos,
      'totalPedidos': totalPedidos,
      'pedidosPendientes': pedidosPendientes,
      'pedidosEntregados': pedidosEntregados,
      'pedidosCancelados': pedidosCancelados,
    };
  }

  factory Contabilidad.fromMap(Map<String, dynamic> map) {
    return Contabilidad(
      ingresos: ((map['ingresos'] as num?) ?? 0).toDouble(),
      gastos: ((map['gastos'] as num?) ?? 0).toDouble(),
      balance: ((map['balance'] as num?) ?? 0).toDouble(),
      totalProductos: (map['totalProductos'] as int?) ?? 0,
      totalPedidos: (map['totalPedidos'] as int?) ?? 0,
      pedidosPendientes: (map['pedidosPendientes'] as int?) ?? 0,
      pedidosEntregados: (map['pedidosEntregados'] as int?) ?? 0,
      pedidosCancelados: (map['pedidosCancelados'] as int?) ?? 0,
    );
  }
}






