import 'dart:io';
import 'package:flutter/material.dart';
import '../../../config/api_config.dart';
import '../../../models/producto.dart';
import '../../../database/database_helper.dart';
import '../../../services/api_service.dart';
import '../../../services/image_service.dart';
import '../../../widgets/product_image_widget.dart';
import '../../../theme/app_theme.dart';

class AdminProductoFormScreen extends StatefulWidget {
  final Producto? producto;

  const AdminProductoFormScreen({super.key, this.producto});

  @override
  State<AdminProductoFormScreen> createState() =>
      _AdminProductoFormScreenState();
}

/// Categorías válidas en el dropdown (debe coincidir con backend/web).
const List<String> _categoriasValidas = ['calzado', 'accesorios', 'bolsos'];

/// Normaliza la categoría del producto (API puede enviar "zapatos", "Zapatos", etc.).
String _normalizarCategoria(String? valor) {
  if (valor == null || valor.isEmpty) return _categoriasValidas.first;
  final v = valor.trim().toLowerCase();
  if (_categoriasValidas.contains(v)) return v;
  if (v == 'zapatos') return 'calzado';
  return _categoriasValidas.first;
}

class _AdminProductoFormScreenState extends State<AdminProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  final _imagenUrlController = TextEditingController();
  String? _selectedImagePath; // Ruta de la imagen seleccionada (local o URL)
  String? _tempLocalImagePath; // Ruta temporal de imagen local antes de guardar
  String _categoria = 'calzado';
  bool _activo = true;
  final _dbHelper = DatabaseHelper.instance;
  final _imageService = ImageService.instance;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.producto != null) {
      final p = widget.producto!;
      _nombreController.text = p.nombre;
      _descripcionController.text = p.descripcion;
      _precioController.text = p.precio.toString();
      _stockController.text = p.stock.toString();
      _imagenUrlController.text = p.imagenUrl ?? '';
      _selectedImagePath = p.imagenUrl;
      _categoria = _normalizarCategoria(p.categoria);
      _activo = p.activo;
    }
  }

  bool get _esProductoDeApi => widget.producto?.apiId != null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    String? finalImagePath = _selectedImagePath;
    if (_tempLocalImagePath != null) {
      final savedPath = await _imageService.saveProductImage(_tempLocalImagePath!);
      if (savedPath != null) {
        finalImagePath = savedPath;
        if (widget.producto?.imagenUrl != null &&
            _imageService.isLocalImage(widget.producto!.imagenUrl) &&
            widget.producto!.imagenUrl != savedPath) {
          await _imageService.deleteLocalImage(widget.producto!.imagenUrl!);
        }
      }
    }
    if (_imagenUrlController.text.trim().isNotEmpty &&
        !_imageService.isLocalImage(_imagenUrlController.text.trim())) {
      finalImagePath = _imagenUrlController.text.trim();
    }

    if (ApiConfig.useApi) {
      final nombre = _nombreController.text.trim();
      final descripcion = _descripcionController.text.trim();
      final precio = double.parse(_precioController.text);
      final stock = int.parse(_stockController.text);
      final body = <String, dynamic>{
        'nombre': nombre,
        'descripcion': descripcion,
        'precio': precio,
        'stock': stock,
        'categoria': _categoria,
      };
      final imagenParaEnviar = (finalImagePath != null && finalImagePath.isNotEmpty)
          ? finalImagePath
          : widget.producto?.imagenUrl;
      if (imagenParaEnviar != null && imagenParaEnviar.isNotEmpty) {
        body['imagen'] = imagenParaEnviar;
        body['imagenUrl'] = imagenParaEnviar;
      }

      if (_esProductoDeApi) {
        final errorMsg = await ApiService.instance.updateProducto(widget.producto!.apiId!, body);
        setState(() => _isLoading = false);
        if (mounted) {
          if (errorMsg == null) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Producto actualizado')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error al actualizar: $errorMsg'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      } else {
        final id = await ApiService.instance.createProducto(body);
        setState(() => _isLoading = false);
        if (mounted) {
          if (id != null) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Producto creado')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error al crear. Verifica que seas administrador.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
      return;
    }

    final producto = Producto(
      id: widget.producto?.id,
      apiId: widget.producto?.apiId,
      nombre: _nombreController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      precio: double.parse(_precioController.text),
      stock: int.parse(_stockController.text),
      categoria: _categoria,
      imagenUrl: finalImagePath,
      fechaCreacion: widget.producto?.fechaCreacion ?? DateTime.now(),
      activo: _activo,
    );
    if (widget.producto == null) {
      await _dbHelper.insertProducto(producto);
    } else {
      await _dbHelper.updateProducto(producto);
    }
    setState(() => _isLoading = false);
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.producto == null ? 'Producto creado' : 'Producto actualizado'),
        ),
      );
    }
  }

  Future<void> _selectLocalImage() async {
    try {
      final imagePath = await _imageService.pickImageFromDevice();
      if (imagePath != null && mounted) {
        setState(() {
          _tempLocalImagePath = imagePath;
          _selectedImagePath = null;
          _imagenUrlController.clear();
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Imagen seleccionada correctamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se seleccionó ninguna imagen'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar imagen: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _tempLocalImagePath = null;
      _selectedImagePath = null;
      _imagenUrlController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.producto == null
            ? 'Nuevo Producto'
            : 'Editar Producto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La descripción es requerida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _precioController,
                      decoration: const InputDecoration(
                        labelText: 'Precio',
                        prefixText: '\$ ',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El precio es requerido';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Precio inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(
                        labelText: 'Stock',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El stock es requerido';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Stock inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _categoriasValidas.contains(_categoria)
                    ? _categoria
                    : _categoriasValidas.first,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                ),
                items: _categoriasValidas
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c == 'calzado'
                              ? 'Calzado'
                              : c == 'accesorios'
                                  ? 'Accesorios'
                                  : 'Bolsos'),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => _categoria = value ?? _categoriasValidas.first);
                },
              ),
              const SizedBox(height: 16),
              // Vista previa de imagen
              if (_selectedImagePath != null || _tempLocalImagePath != null)
                Container(
                  height: 200,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.primaryGold),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _tempLocalImagePath != null
                        ? Image.file(
                            File(_tempLocalImagePath!),
                            fit: BoxFit.cover,
                          )
                        : ProductImageWidget(
                            imagePath: _selectedImagePath,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              // Botones para seleccionar imagen
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectLocalImage,
                      icon: const Icon(Icons.image),
                      label: const Text('Seleccionar Imagen'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (_selectedImagePath != null || _tempLocalImagePath != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _removeImage,
                        icon: const Icon(Icons.delete),
                        label: const Text('Eliminar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              // Campo opcional para URL
              TextFormField(
                controller: _imagenUrlController,
                decoration: const InputDecoration(
                  labelText: 'O ingresa URL de imagen (opcional)',
                  helperText: 'Si seleccionas una imagen local, esta URL será ignorada',
                ),
                onChanged: (value) {
                  if (value.trim().isNotEmpty) {
                    setState(() {
                      _selectedImagePath = value.trim();
                      _tempLocalImagePath = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Producto activo'),
                value: _activo,
                onChanged: (value) {
                  setState(() => _activo = value);
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Guardar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _imagenUrlController.dispose();
    super.dispose();
  }
}

