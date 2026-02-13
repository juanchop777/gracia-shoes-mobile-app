import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'database/database_helper.dart';
import 'widgets/butterfly_icon.dart';
import 'screens/login_screen.dart';
import 'screens/admin/admin_home_screen.dart';
import 'screens/cliente/cliente_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar database factory para Windows/Linux/macOS
  await DatabaseHelper.initialize();
  
  // Manejar errores de inicialización
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gracia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const InitializationScreen(),
    );
  }
}

class InitializationScreen extends StatefulWidget {
  const InitializationScreen({super.key});

  @override
  State<InitializationScreen> createState() => _InitializationScreenState();
}

class _InitializationScreenState extends State<InitializationScreen> {
  bool _isInitializing = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Inicializar base de datos (solo si no es web)
      try {
        await DatabaseHelper.instance.database;
      } catch (e) {
        // Si falla la base de datos, mostrar error específico
        if (mounted) {
          setState(() {
            _isInitializing = false;
            _errorMessage = 'Error al inicializar la base de datos: $e\n\nPor favor, ejecuta la aplicación en Windows, Android o iOS.';
          });
        }
        return;
      }
      
      // Verificar autenticación
      final authService = AuthService.instance;
      await authService.checkAuth();
      
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    } catch (e, stackTrace) {
      // Log del error completo para debugging
      debugPrint('Error completo: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (mounted) {
        setState(() {
          _isInitializing = false;
          _errorMessage = 'Error al inicializar: $e';
        });
      }
    }
  }

  Widget _getInitialScreen() {
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isInitializing = true;
                    _errorMessage = null;
                  });
                  _initializeApp();
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    // Siempre mostrar la pantalla principal del cliente
    // El usuario puede ver productos sin autenticación
    return const ClienteHomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.offWhite,
                AppTheme.lightGold.withOpacity(0.3),
              ],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ButterflyIcon(
                  color: AppTheme.primaryGold,
                  size: 80,
                ),
                const SizedBox(height: 24),
                Text(
                  'Gracia',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGold,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 32),
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGold),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _getInitialScreen();
  }
}
