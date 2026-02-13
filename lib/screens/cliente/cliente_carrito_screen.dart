import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../../services/cart_service.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../database/database_helper.dart';
import '../../models/pedido.dart';
import '../../models/producto.dart';
import '../../theme/app_theme.dart';
import '../login_screen.dart';

class ClienteCarritoScreen extends StatefulWidget {
  final VoidCallback? onOrderPlaced;

  const ClienteCarritoScreen({super.key, this.onOrderPlaced});

  @override
  State<ClienteCarritoScreen> createState() => _ClienteCarritoScreenState();
}

class _ClienteCarritoScreenState extends State<ClienteCarritoScreen> {
  final _cartService = CartService.instance;
  final _authService = AuthService.instance;
  final _dbHelper = DatabaseHelper.instance;
  final _direccionController = TextEditingController();
  final _telefonoController = TextEditingController();
  String _metodoPago = 'efectivo_contra_entrega';
  String _tipoEntrega = 'domicilio';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    if (_cartService.isEmpty()) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Tu carrito está vacío',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _cartService.items.length,
            itemBuilder: (context, index) {
              final item = _cartService.items[index];
              final producto = item['producto'] as Producto;
              final cantidad = item['cantidad'] as int;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryGold,
                    child: const Icon(Icons.shopping_bag,
                        color: AppTheme.pureWhite),
                  ),
                  title: Text(
                    producto.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '\$${producto.precio.toStringAsFixed(2)} x $cantidad',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          setState(() {
                            if (cantidad > 1) {
                              _cartService.updateQuantity(
                                  producto.effectiveId, cantidad - 1);
                            } else {
                              _cartService.removeProduct(producto.effectiveId);
                            }
                          });
                        },
                      ),
                      Text(
                        '$cantidad',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          setState(() {
                            if (cantidad < producto.stock) {
                              _cartService.updateQuantity(
                                  producto.effectiveId, cantidad + 1);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Stock insuficiente'),
                                ),
                              );
                            }
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _cartService.removeProduct(producto.effectiveId);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Total y botón de comprar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '\$${_cartService.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _showCheckoutDialog,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Realizar Pedido',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showCheckoutDialog() async {
    // Verificar autenticación antes de mostrar el diálogo
    final usuario = _authService.currentUser;
    if (usuario == null) {
      // Si no está autenticado, redirigir al login
      final result = await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      
      // Si el login fue exitoso, actualizar el estado
      if (mounted && result == true) {
        setState(() {});
        // Si ahora está autenticado, mostrar el diálogo
        if (_authService.currentUser != null) {
          _showCheckoutDialogInternal();
        }
      } else if (mounted) {
        // Si no se autenticó, mostrar mensaje
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Debes iniciar sesión para realizar un pedido'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }
    
    _showCheckoutDialogInternal();
  }

  void _showCheckoutDialogInternal() {
    // Limpiar controladores antes de mostrar el diálogo
    _direccionController.clear();
    _telefonoController.clear();
    _metodoPago = 'efectivo_contra_entrega';
    _tipoEntrega = 'domicilio';
    
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Confirmar Pedido'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tipo de entrega
                const Text(
                  'Tipo de entrega:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'domicilio',
                      label: Text('A domicilio'),
                      icon: Icon(Icons.home, size: 16),
                    ),
                    ButtonSegment(
                      value: 'tienda',
                      label: Text('Recoger en tienda'),
                      icon: Icon(Icons.store, size: 16),
                    ),
                  ],
                  selected: {_tipoEntrega},
                  onSelectionChanged: (Set<String> newSelection) {
                    setDialogState(() {
                      _tipoEntrega = newSelection.first;
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Dirección (solo si es a domicilio)
                if (_tipoEntrega == 'domicilio') ...[
                  const Text(
                    'Dirección de entrega:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _direccionController,
                    decoration: const InputDecoration(
                      hintText: 'Ingresa tu dirección completa',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    maxLines: 3,
                    onChanged: (value) {
                      setDialogState(() {});
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                // Teléfono de contacto
                const Text(
                  'Teléfono de contacto:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _telefonoController,
                  decoration: const InputDecoration(
                    hintText: 'Ingresa tu número de teléfono',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  onChanged: (value) {
                    setDialogState(() {});
                  },
                ),
                const SizedBox(height: 16),
                // Método de pago
                const Text(
                  'Método de pago:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('Efectivo (Contra entrega)'),
                      subtitle: const Text('Pagas cuando recibas tu pedido'),
                      value: 'efectivo_contra_entrega',
                      groupValue: _metodoPago,
                      onChanged: (value) {
                        setDialogState(() {
                          _metodoPago = value!;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    RadioListTile<String>(
                      title: const Text('Tarjeta de crédito/débito'),
                      subtitle: const Text('Pago con tarjeta'),
                      value: 'tarjeta',
                      groupValue: _metodoPago,
                      onChanged: (value) {
                        setDialogState(() {
                          _metodoPago = value!;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    RadioListTile<String>(
                      title: const Text('Transferencia bancaria'),
                      subtitle: const Text('Transferencia o depósito'),
                      value: 'transferencia',
                      groupValue: _metodoPago,
                      onChanged: (value) {
                        setDialogState(() {
                          _metodoPago = value!;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Resumen:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._cartService.items.map((item) {
                  final producto = item['producto'] as Producto;
                  final cantidad = item['cantidad'] as int;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('${producto.nombre} x $cantidad'),
                        ),
                        Text('\$${(producto.precio * cantidad).toStringAsFixed(2)}'),
                      ],
                    ),
                  );
                }),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '\$${_cartService.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: _canConfirmOrder()
                  ? () {
                      Navigator.pop(context);
                      _placeOrder();
                    }
                  : null,
              child: const Text('Confirmar Pedido'),
            ),
          ],
        ),
      ),
    );
  }

  bool _canConfirmOrder() {
    // Validar que tenga teléfono
    if (_telefonoController.text.trim().isEmpty) {
      return false;
    }
    // Si es a domicilio, debe tener dirección
    if (_tipoEntrega == 'domicilio' && _direccionController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  Future<void> _placeOrder() async {
    setState(() => _isLoading = true);

    try {
      final usuario = _authService.currentUser;
      if (usuario == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: No hay usuario autenticado'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Validar que el carrito no esté vacío
      if (_cartService.isEmpty()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: El carrito está vacío'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Validar teléfono
      if (_telefonoController.text.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor ingresa tu número de teléfono'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Validar dirección solo si es a domicilio
      if (_tipoEntrega == 'domicilio' && _direccionController.text.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor ingresa una dirección de entrega'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      if (ApiConfig.useApi) {
        // Enviar pedido a la API
        final items = _cartService.items.map((item) {
          final producto = item['producto'] as Producto;
          final cantidad = item['cantidad'] as int;
          if (producto.apiId == null) throw Exception('Producto sin ID de API');
          return {
            'producto_id': producto.apiId,
            'cantidad': cantidad,
            'precio_unitario': producto.precio,
          };
        }).toList();
        final pedidoId = await ApiService.instance.createPedido(items);
        if (pedidoId == null) throw Exception('Error al crear el pedido en el servidor');
        _cartService.clear();
        _direccionController.clear();
        _telefonoController.clear();
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pedido realizado con éxito'),
              backgroundColor: Colors.green,
            ),
          );
          if (widget.onOrderPlaced != null) widget.onOrderPlaced!();
        }
        return;
      }

      // Crear detalles del pedido (modo local)
      final detalles = _cartService.items.map((item) {
        final producto = item['producto'] as Producto;
        final cantidad = item['cantidad'] as int;
        return DetallePedido(
          pedidoId: 0,
          productoId: producto.id ?? 0,
          cantidad: cantidad,
          precioUnitario: producto.precio,
          subtotal: producto.precio * cantidad,
        );
      }).toList();

      final pedido = Pedido(
        usuarioId: usuario.id ?? 0,
        estado: 'pendiente',
        total: _cartService.total,
        direccionEntrega: _tipoEntrega == 'domicilio'
            ? _direccionController.text.trim()
            : null,
        metodoPago: _metodoPago,
        tipoEntrega: _tipoEntrega,
        telefonoContacto: _telefonoController.text.trim(),
        fechaCreacion: DateTime.now(),
        detalles: detalles,
      );

      final pedidoId = await _dbHelper.insertPedido(pedido);
      if (pedidoId <= 0) {
        throw Exception('Error al guardar el pedido en la base de datos');
      }

      _cartService.clear();
      _direccionController.clear();
      _telefonoController.clear();

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido realizado con éxito'),
            backgroundColor: Colors.green,
          ),
        );
        
        if (widget.onOrderPlaced != null) {
          widget.onOrderPlaced!();
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al realizar el pedido: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _direccionController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }
}

