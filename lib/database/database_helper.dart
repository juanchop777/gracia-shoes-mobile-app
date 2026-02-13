import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/usuario.dart';
import '../models/producto.dart';
import '../models/pedido.dart';
import '../models/contabilidad.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static DatabaseFactory? _databaseFactory;

  DatabaseHelper._init();

  static Future<void> initialize() async {
    if (_databaseFactory != null) return; // Ya inicializado
    
    // Para Windows, Linux y macOS usar sqflite_common_ffi
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqflite_ffi.sqfliteFfiInit();
      _databaseFactory = sqflite_ffi.databaseFactoryFfi;
      // Configurar el factory global
      databaseFactory = _databaseFactory!;
    } else {
      // Para móviles usar el factory por defecto
      _databaseFactory = databaseFactory;
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gracia.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Verificar si es web y lanzar error claro
    if (kIsWeb) {
      throw UnsupportedError(
        'SQLite no está soportado en web. Por favor ejecuta la aplicación en Windows, Android o iOS usando: flutter run -d windows'
      );
    }
    
    // Asegurarse de que está inicializado
    if (_databaseFactory == null) {
      await initialize();
    }
    
    String dbPath;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // Para desktop usar path_provider
      final appDocumentsDir = await getApplicationDocumentsDirectory();
      dbPath = join(appDocumentsDir.path, filePath);
    } else {
      // Para móviles usar getDatabasesPath
      final path = await getDatabasesPath();
      dbPath = join(path, filePath);
    }

    // Usar el factory global que ya está configurado
    // Si estamos en Windows/Linux/macOS, databaseFactory ya está configurado
    // Si estamos en móvil, usa el factory por defecto
    return await openDatabase(
      dbPath,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabla de usuarios
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        rol TEXT NOT NULL,
        fechaCreacion TEXT NOT NULL
      )
    ''');

    // Tabla de productos
    await db.execute('''
      CREATE TABLE productos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        precio REAL NOT NULL,
        stock INTEGER NOT NULL,
        categoria TEXT NOT NULL,
        imagenUrl TEXT,
        fechaCreacion TEXT NOT NULL,
        activo INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Tabla de pedidos
    await db.execute('''
      CREATE TABLE pedidos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuarioId INTEGER NOT NULL,
        estado TEXT NOT NULL,
        total REAL NOT NULL,
        direccionEntrega TEXT,
        metodoPago TEXT NOT NULL DEFAULT 'efectivo_contra_entrega',
        tipoEntrega TEXT NOT NULL DEFAULT 'domicilio',
        telefonoContacto TEXT,
        fechaCreacion TEXT NOT NULL,
        fechaActualizacion TEXT,
        FOREIGN KEY (usuarioId) REFERENCES usuarios(id)
      )
    ''');

    // Tabla de detalles de pedido
    await db.execute('''
      CREATE TABLE detalle_pedidos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pedidoId INTEGER NOT NULL,
        productoId INTEGER NOT NULL,
        cantidad INTEGER NOT NULL,
        precioUnitario REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (pedidoId) REFERENCES pedidos(id),
        FOREIGN KEY (productoId) REFERENCES productos(id)
      )
    ''');

    // Crear usuario administrador por defecto
    await db.insert('usuarios', {
      'nombre': 'Administrador',
      'email': 'admin@gracia.com',
      'password': 'admin123', // En producción, debe estar hasheado
      'rol': 'admin',
      'fechaCreacion': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Agregar nuevas columnas a la tabla pedidos
      try {
        await db.execute('ALTER TABLE pedidos ADD COLUMN metodoPago TEXT DEFAULT "efectivo_contra_entrega"');
      } catch (e) {
        // La columna ya existe, continuar
      }
      
      try {
        await db.execute('ALTER TABLE pedidos ADD COLUMN tipoEntrega TEXT DEFAULT "domicilio"');
      } catch (e) {
        // La columna ya existe, continuar
      }
      
      try {
        await db.execute('ALTER TABLE pedidos ADD COLUMN telefonoContacto TEXT');
      } catch (e) {
        // La columna ya existe, continuar
      }
    }
  }

  // Usuarios
  Future<int> insertUsuario(Usuario usuario) async {
    final db = await database;
    return await db.insert('usuarios', usuario.toMap());
  }

  Future<Usuario?> getUsuarioByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isEmpty) return null;
    return Usuario.fromMap(maps.first);
  }

  Future<Usuario?> getUsuarioById(int id) async {
    final db = await database;
    final maps = await db.query(
      'usuarios',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Usuario.fromMap(maps.first);
  }

  // Productos
  Future<int> insertProducto(Producto producto) async {
    final db = await database;
    return await db.insert('productos', producto.toMap());
  }

  Future<List<Producto>> getAllProductos({String? categoria, bool? activos}) async {
    final db = await database;
    String where = '';
    List<dynamic> whereArgs = [];

    if (categoria != null) {
      where += 'categoria = ?';
      whereArgs.add(categoria);
    }

    if (activos != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'activo = ?';
      whereArgs.add(activos ? 1 : 0);
    }

    final maps = await db.query(
      'productos',
      where: where.isEmpty ? null : where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'fechaCreacion DESC',
    );

    return maps.map((map) => Producto.fromMap(map)).toList();
  }

  Future<Producto?> getProductoById(int id) async {
    final db = await database;
    final maps = await db.query(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Producto.fromMap(maps.first);
  }

  Future<int> updateProducto(Producto producto) async {
    final db = await database;
    return await db.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> deleteProducto(int id) async {
    final db = await database;
    return await db.delete(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Pedidos
  Future<int> insertPedido(Pedido pedido) async {
    final db = await database;
    final pedidoId = await db.insert('pedidos', pedido.toMap());
    
    // Insertar detalles
    for (final detalle in pedido.detalles) {
      await db.insert('detalle_pedidos', {
        ...detalle.toMap(),
        'pedidoId': pedidoId,
      });
    }
    
    return pedidoId;
  }

  Future<List<Pedido>> getPedidosByUsuarioId(int usuarioId) async {
    final db = await database;
    final maps = await db.query(
      'pedidos',
      where: 'usuarioId = ?',
      whereArgs: [usuarioId],
      orderBy: 'fechaCreacion DESC',
    );

    final pedidos = <Pedido>[];
    for (final map in maps) {
      final pedido = Pedido.fromMap(map);
      final detalles = await getDetallesByPedidoId(pedido.id!);
      pedidos.add(pedido.copyWith(detalles: detalles));
    }

    return pedidos;
  }

  Future<List<Pedido>> getAllPedidos({String? estado}) async {
    final db = await database;
    final maps = await db.query(
      'pedidos',
      where: estado != null ? 'estado = ?' : null,
      whereArgs: estado != null ? [estado] : null,
      orderBy: 'fechaCreacion DESC',
    );

    final pedidos = <Pedido>[];
    for (final map in maps) {
      final pedido = Pedido.fromMap(map);
      final detalles = await getDetallesByPedidoId(pedido.id!);
      pedidos.add(pedido.copyWith(detalles: detalles));
    }

    return pedidos;
  }

  Future<List<DetallePedido>> getDetallesByPedidoId(int pedidoId) async {
    final db = await database;
    final maps = await db.query(
      'detalle_pedidos',
      where: 'pedidoId = ?',
      whereArgs: [pedidoId],
    );

    return maps.map((map) => DetallePedido.fromMap(map)).toList();
  }

  Future<int> updatePedidoEstado(int id, String estado) async {
    final db = await database;
    return await db.update(
      'pedidos',
      {
        'estado': estado,
        'fechaActualizacion': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Contabilidad
  Future<Contabilidad> getContabilidad() async {
    final db = await database;
    
    // Ingresos (pedidos entregados)
    final ingresosMaps = await db.rawQuery(
      'SELECT SUM(total) as total FROM pedidos WHERE estado = ?',
      ['entregado'],
    );
    final ingresos = (ingresosMaps.first['total'] as num?)?.toDouble() ?? 0.0;

    // Gastos (por ahora 0, se puede agregar tabla de gastos)
    final gastos = 0.0;

    // Total productos
    final productosCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM productos WHERE activo = 1'),
    ) ?? 0;

    // Total pedidos
    final pedidosCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM pedidos'),
    ) ?? 0;

    // Pedidos pendientes
    final pendientesCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM pedidos WHERE estado = ?', ['pendiente']),
    ) ?? 0;

    // Pedidos entregados
    final entregadosCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM pedidos WHERE estado = ?', ['entregado']),
    ) ?? 0;

    // Pedidos cancelados
    final canceladosCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM pedidos WHERE estado = ?', ['cancelado']),
    ) ?? 0;

    return Contabilidad(
      ingresos: ingresos,
      gastos: gastos,
      balance: ingresos - gastos,
      totalProductos: productosCount,
      totalPedidos: pedidosCount,
      pedidosPendientes: pendientesCount,
      pedidosEntregados: entregadosCount,
      pedidosCancelados: canceladosCount,
    );
  }
}

