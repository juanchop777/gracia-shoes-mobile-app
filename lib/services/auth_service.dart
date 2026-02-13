import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../database/database_helper.dart';
import '../models/usuario.dart';
import 'api_service.dart';

class AuthService {
  static final AuthService instance = AuthService._init();
  AuthService._init();

  Usuario? _currentUser;

  Usuario? get currentUser => _currentUser;

  Future<bool> login(String email, String password) async {
    if (ApiConfig.useApi) {
      final data = await ApiService.instance.login(email, password);
      if (data != null && data['usuario'] != null) {
        final u = data['usuario'] as Map<String, dynamic>;
        _currentUser = Usuario(
          id: 0,
          nombre: u['nombre'] as String? ?? '',
          email: u['email'] as String? ?? u['correo'] as String? ?? email,
          password: '',
          rol: u['rol'] as String? ?? 'cliente',
          fechaCreacion: DateTime.now(),
        );
        return true;
      }
      return false;
    }

    final dbHelper = DatabaseHelper.instance;
    final usuario = await dbHelper.getUsuarioByEmail(email);

    if (usuario != null && usuario.password == password) {
      _currentUser = usuario;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', usuario.id!);
      await prefs.setString('userEmail', usuario.email);
      await prefs.setString('userRol', usuario.rol);
      return true;
    }
    return false;
  }

  Future<bool> register(String nombre, String email, String password) async {
    if (ApiConfig.useApi) {
      final data = await ApiService.instance.register(nombre, email, password);
      if (data != null && data['usuario'] != null) {
        final u = data['usuario'] as Map<String, dynamic>;
        _currentUser = Usuario(
          id: 0,
          nombre: u['nombre'] as String? ?? nombre,
          email: u['email'] as String? ?? u['correo'] as String? ?? email,
          password: '',
          rol: u['rol'] as String? ?? 'cliente',
          fechaCreacion: DateTime.now(),
        );
        return true;
      }
      return false;
    }

    final dbHelper = DatabaseHelper.instance;
    final existingUser = await dbHelper.getUsuarioByEmail(email);
    if (existingUser != null) return false;

    final usuario = Usuario(
      nombre: nombre,
      email: email,
      password: password,
      rol: 'cliente',
      fechaCreacion: DateTime.now(),
    );

    final id = await dbHelper.insertUsuario(usuario);
    if (id > 0) {
      _currentUser = usuario.copyWith(id: id);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', id);
      await prefs.setString('userEmail', usuario.email);
      await prefs.setString('userRol', usuario.rol);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    if (ApiConfig.useApi) await ApiService.instance.logout();
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userEmail');
    await prefs.remove('userRol');
    await prefs.remove('userApiId');
    await prefs.remove('userNombre');
  }

  Future<bool> checkAuth() async {
    if (ApiConfig.useApi) {
      final ok = await ApiService.instance.checkAuth();
      if (ok) {
        final prefs = await SharedPreferences.getInstance();
        final email = prefs.getString('userEmail');
        final rol = prefs.getString('userRol');
        final nombre = prefs.getString('userNombre');
        if (email != null) {
          _currentUser = Usuario(
            id: 0,
            nombre: nombre ?? '',
            email: email,
            password: '',
            rol: rol ?? 'cliente',
            fechaCreacion: DateTime.now(),
          );
          return true;
        }
      }
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId != null) {
      final dbHelper = DatabaseHelper.instance;
      final usuario = await dbHelper.getUsuarioById(userId);
      if (usuario != null) {
        _currentUser = usuario;
        return true;
      }
    }
    return false;
  }

  bool isAdmin() {
    return _currentUser?.rol == 'admin';
  }

  bool isCliente() {
    return _currentUser?.rol == 'cliente';
  }
}






