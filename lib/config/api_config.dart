/// Configuración de la API (backend Gracia - PHP).
/// Cambia [baseUrl] según donde corra tu backend:
/// - Windows/Laragon: http://localhost/gracia
/// - Android emulador: http://10.0.2.2/gracia
/// - Dispositivo real en misma red: http://TU_IP_LOCAL/gracia (ej: http://192.168.1.10/gracia)
class ApiConfig {
  ApiConfig._();

  /// Base URL del backend sin barra final. Ej: http://localhost/gracia
  static const String baseUrl = 'http://localhost/gracia';

  /// Si true, la app usa la API del backend. Si false, usa solo la base de datos local.
  static const bool useApi = true;
}
