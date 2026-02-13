import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/producto.dart';
import '../models/usuario.dart';
import '../models/pedido.dart';
import '../models/contabilidad.dart';

class ApiService {
  static final ApiService instance = ApiService._();
  ApiService._();

  String get _base => ApiConfig.baseUrl;
  String get _apiBase => '$_base/api';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('api_token');
  }

  Future<Map<String, String>> _headers({bool auth = false}) async {
    final m = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await _getToken();
      if (token != null) {
        m['Authorization'] = 'Bearer $token';
        m['X-Api-Token'] = token;
      }
    }
    return m;
  }

  /// POST api/login.php -> { token, usuario }
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final r = await http.post(
        Uri.parse('$_apiBase/login.php'),
        headers: await _headers(),
        body: jsonEncode({'correo': email, 'contrasena': password}),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['ok'] == true) {
        final token = data['token'] as String?;
        final usuario = data['usuario'] as Map<String, dynamic>?;
        if (token != null && usuario != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('api_token', token);
          await prefs.setString('userEmail', usuario['email'] as String? ?? usuario['correo'] as String? ?? '');
          await prefs.setString('userRol', usuario['rol'] as String? ?? 'cliente');
          await prefs.setString('userApiId', usuario['id'] as String? ?? '');
          await prefs.setString('userNombre', usuario['nombre'] as String? ?? '');
          return data;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// POST api/registro.php
  Future<Map<String, dynamic>?> register(String nombre, String email, String password) async {
    try {
      final r = await http.post(
        Uri.parse('$_apiBase/registro.php'),
        headers: await _headers(),
        body: jsonEncode({'nombre': nombre, 'correo': email, 'contrasena': password}),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['ok'] == true) {
        final token = data['token'] as String?;
        final usuario = data['usuario'] as Map<String, dynamic>?;
        if (token != null && usuario != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('api_token', token);
          await prefs.setString('userEmail', usuario['email'] as String? ?? usuario['correo'] as String? ?? '');
          await prefs.setString('userRol', usuario['rol'] as String? ?? 'cliente');
          await prefs.setString('userApiId', usuario['id'] as String? ?? '');
          await prefs.setString('userNombre', usuario['nombre'] as String? ?? '');
          return data;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// GET api/productos.php ? categoria_id= & limite=
  Future<List<Producto>> getProductos({String? categoriaId, int? limite}) async {
    try {
      var url = '$_apiBase/productos.php';
      final q = <String>[];
      if (categoriaId != null && categoriaId.isNotEmpty) q.add('categoria_id=$categoriaId');
      if (limite != null) q.add('limite=$limite');
      if (q.isNotEmpty) url += '?${q.join('&')}';
      final r = await http.get(Uri.parse(url), headers: await _headers());
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['productos'] != null) {
        final list = data['productos'] as List;
        return list.map((e) => Producto.fromApiMap(Map<String, dynamic>.from(e as Map))).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// GET api/productos.php?id=
  Future<Producto?> getProductoById(String id) async {
    try {
      final r = await http.get(Uri.parse('$_apiBase/productos.php?id=${Uri.encodeComponent(id)}'), headers: await _headers());
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['id'] != null) {
        return Producto.fromApiMap(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// POST api/productos.php (admin) - crear producto
  Future<String?> createProducto(Map<String, dynamic> body) async {
    try {
      final r = await http.post(
        Uri.parse('$_apiBase/productos.php'),
        headers: await _headers(auth: true),
        body: jsonEncode(body),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 201 && data != null && data['id'] != null) {
        return data['id'] as String;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// PUT api/productos.php?id= - actualizar producto. Retorna null si ok, o mensaje de error.
  Future<String?> updateProducto(String id, Map<String, dynamic> body) async {
    try {
      final url = '$_apiBase/productos.php?id=${Uri.encodeComponent(id)}';
      final r = await http.put(
        Uri.parse(url),
        headers: await _headers(auth: true),
        body: jsonEncode(body),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['ok'] == true) return null;
      final msg = data?['error'] as String?;
      if (msg != null && msg.isNotEmpty) return msg;
      return 'Error ${r.statusCode}';
    } catch (e) {
      return e.toString();
    }
  }

  /// DELETE api/productos.php?id= (admin) - eliminar producto
  Future<bool> deleteProducto(String id) async {
    try {
      final r = await http.delete(
        Uri.parse('$_apiBase/productos.php?id=${Uri.encodeComponent(id)}'),
        headers: await _headers(auth: true),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      return r.statusCode == 200 && data != null && data['ok'] == true;
    } catch (e) {
      return false;
    }
  }

  /// GET api/categorias.php
  Future<List<Map<String, dynamic>>> getCategorias() async {
    try {
      final r = await http.get(Uri.parse('$_apiBase/categorias.php'), headers: await _headers());
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['categorias'] != null) {
        return (data['categorias'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// GET api/pedidos.php (requiere token)
  Future<List<Pedido>> getPedidos() async {
    try {
      final r = await http.get(Uri.parse('$_apiBase/pedidos.php'), headers: await _headers(auth: true));
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['pedidos'] != null) {
        final list = data['pedidos'] as List;
        return list.map((e) => Pedido.fromApiMap(Map<String, dynamic>.from(e as Map))).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// PUT api/pedidos.php (solo admin) body: { id: pedidoId, estado: string }
  Future<bool> updatePedidoEstado(String pedidoId, String estado) async {
    try {
      final r = await http.put(
        Uri.parse('$_apiBase/pedidos.php'),
        headers: await _headers(auth: true),
        body: jsonEncode({'id': pedidoId, 'estado': estado}),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      return r.statusCode == 200 && data != null && data['ok'] == true;
    } catch (e) {
      return false;
    }
  }

  /// POST api/pedidos.php (requiere token) body: { items: [ { producto_id, cantidad, precio_unitario } ] }
  Future<String?> createPedido(List<Map<String, dynamic>> items) async {
    try {
      final r = await http.post(
        Uri.parse('$_apiBase/pedidos.php'),
        headers: await _headers(auth: true),
        body: jsonEncode({'items': items}),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 201 && data != null && data['pedido_id'] != null) {
        return data['pedido_id'] as String;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// GET api/stats.php (requiere token) - estadísticas para el dashboard admin
  Future<Contabilidad?> getContabilidad() async {
    try {
      final r = await http.get(
        Uri.parse('$_apiBase/stats.php'),
        headers: await _headers(auth: true),
      );
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>?;
      if (r.statusCode == 200 && data != null && data['ok'] == true) {
        return Contabilidad.fromMap(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// GET api/perfil.php (requiere token) - verificar si el token sigue válido
  Future<bool> checkAuth() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) return false;
    try {
      final r = await http.get(Uri.parse('$_apiBase/perfil.php'), headers: await _headers(auth: true));
      return r.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Cerrar sesión API (borrar token local)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('api_token');
    await prefs.remove('userApiId');
  }
}
