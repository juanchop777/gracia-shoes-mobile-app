# Gracia - Tienda de Calzado, Accesorios y Bolsos

Aplicación Flutter para la tienda Gracia, especializada en calzado, accesorios y bolsos para dama. Cuenta con dos roles principales: Administrador y Cliente.

## Características

### Rol de Administrador
- **Gestión de Productos**: Agregar, editar y eliminar productos
- **Gestión de Pedidos**: Cambiar el estado de los pedidos (pendiente, en proceso, entregado, cancelado)
- **Contabilidad**: Visualizar ingresos, gastos, balance y estadísticas de ventas
- **Dashboard**: Vista general con métricas importantes

### Rol de Cliente
- **Catálogo de Productos**: Visualizar productos por categoría
- **Carrito de Compras**: Agregar productos al carrito y gestionar cantidades
- **Realizar Pedidos**: Completar compras con dirección de entrega
- **Mis Pedidos**: Ver historial de pedidos y su estado actual

## Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo multiplataforma
- **SQLite (sqflite)**: Base de datos local
- **Shared Preferences**: Almacenamiento de sesión
- **Material Design 3**: Diseño moderno y elegante

## Diseño

La aplicación utiliza un esquema de colores elegante con:
- **Dorado Principal**: `#D4AF37`
- **Blanco**: `#FFFFFF`
- **Fondo**: `#FAFAFA`

## Estructura del Proyecto

```
lib/
├── database/
│   └── database_helper.dart       # Gestión de base de datos SQLite
├── models/
│   ├── usuario.dart               # Modelo de usuario
│   ├── producto.dart              # Modelo de producto
│   ├── pedido.dart                # Modelo de pedido y detalle
│   └── contabilidad.dart          # Modelo de contabilidad
├── screens/
│   ├── login_screen.dart          # Pantalla de inicio de sesión
│   ├── register_screen.dart       # Pantalla de registro
│   ├── admin/
│   │   ├── admin_home_screen.dart
│   │   ├── productos/
│   │   │   ├── admin_productos_screen.dart
│   │   │   └── admin_producto_form_screen.dart
│   │   ├── pedidos/
│   │   │   └── admin_pedidos_screen.dart
│   │   └── contabilidad/
│   │       └── admin_contabilidad_screen.dart
│   └── cliente/
│       ├── cliente_home_screen.dart
│       ├── cliente_productos_screen.dart
│       ├── cliente_producto_detail_screen.dart
│       ├── cliente_carrito_screen.dart
│       └── cliente_pedidos_screen.dart
├── services/
│   ├── auth_service.dart          # Servicio de autenticación
│   └── cart_service.dart          # Servicio de carrito de compras
├── theme/
│   └── app_theme.dart             # Tema de la aplicación
└── main.dart                      # Punto de entrada
```

## Instalación

1. Clonar el repositorio:
```bash
git clone <url-del-repositorio>
cd gracia_app
```

2. Instalar dependencias:
```bash
flutter pub get
```

3. Ejecutar la aplicación:
```bash
flutter run
```

## Credenciales de Prueba

### Administrador
- **Email**: `admin@gracia.com`
- **Contraseña**: `admin123`

### Cliente
Los clientes pueden registrarse desde la pantalla de registro. Todos los nuevos usuarios se crean con el rol de "cliente" por defecto.

## Base de Datos

La aplicación utiliza SQLite como base de datos local. Las tablas principales son:

- **usuarios**: Información de usuarios (admin y clientes)
- **productos**: Catálogo de productos
- **pedidos**: Pedidos realizados
- **detalle_pedidos**: Detalles de cada pedido

La base de datos se inicializa automáticamente al iniciar la aplicación por primera vez, incluyendo un usuario administrador por defecto.

## Funcionalidades Clave

### Gestión de Productos
- Categorías: Calzado, Accesorios, Bolsos
- Control de stock
- Precios
- Estados activo/inactivo

### Gestión de Pedidos
- Estados: Pendiente, En proceso, Entregado, Cancelado
- Historial completo de pedidos
- Detalles de cada pedido

### Contabilidad
- Ingresos totales (pedidos entregados)
- Balance financiero
- Estadísticas de pedidos
- Conteo de productos

## Desarrollo

Este proyecto está desarrollado con Flutter y utiliza Material Design 3 para una interfaz moderna y elegante.

## Notas

- Las contraseñas se almacenan en texto plano (mejorar con hash en producción)
- La base de datos es local (considerar migración a servidor para múltiples dispositivos)
- Se recomienda implementar validaciones adicionales para producción
