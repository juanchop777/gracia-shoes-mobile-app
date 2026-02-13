import '../models/producto.dart';

class CartService {
  static final CartService instance = CartService._init();
  CartService._init();

  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  void addProduct(Producto producto, int cantidad) {
    final id = producto.effectiveId;
    final index = _items.indexWhere((item) => (item['producto'] as Producto).effectiveId == id);

    if (index >= 0) {
      _items[index]['cantidad'] += cantidad;
    } else {
      _items.add({
        'producto': producto,
        'cantidad': cantidad,
      });
    }
  }

  void removeProduct(dynamic productIdOrEffectiveId) {
    final id = productIdOrEffectiveId is Producto ? productIdOrEffectiveId.effectiveId : productIdOrEffectiveId.toString();
    _items.removeWhere((item) => (item['producto'] as Producto).effectiveId == id);
  }

  void updateQuantity(dynamic productIdOrEffectiveId, int cantidad) {
    final id = productIdOrEffectiveId is Producto ? productIdOrEffectiveId.effectiveId : productIdOrEffectiveId.toString();
    final index = _items.indexWhere((item) => (item['producto'] as Producto).effectiveId == id);
    if (index >= 0) {
      if (cantidad <= 0) {
        _items.removeAt(index);
      } else {
        _items[index]['cantidad'] = cantidad;
      }
    }
  }

  double get total {
    return _items.fold(0.0, (sum, item) {
      final producto = item['producto'] as Producto;
      final cantidad = item['cantidad'] as int;
      return sum + (producto.precio * cantidad);
    });
  }

  int get itemCount {
    return _items.fold(0, (sum, item) => sum + (item['cantidad'] as int));
  }

  void clear() {
    _items.clear();
  }

  bool isEmpty() {
    return _items.isEmpty;
  }
}






