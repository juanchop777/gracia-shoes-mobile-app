import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ImageService {
  static final ImageService instance = ImageService._init();
  ImageService._init();

  final ImagePicker _imagePicker = ImagePicker();

  /// Obtiene el directorio donde se guardan las imágenes de productos
  Future<Directory> getImageDirectory() async {
    final appDocumentsDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(path.join(appDocumentsDir.path, 'product_images'));
    
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    
    return imagesDir;
  }

  /// Selecciona una imagen desde la galería o cámara
  Future<String?> pickImageFromDevice() async {
    // En Windows, Linux y macOS usar file_picker
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          dialogTitle: 'Selecciona una imagen para el producto',
        );

        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          
          // Verificar que tenga path
          if (file.path != null && file.path!.isNotEmpty) {
            final filePath = file.path!;
            
            // Verificar que el archivo existe
            final fileObj = File(filePath);
            if (await fileObj.exists()) {
              return filePath;
            } else {
              print('El archivo seleccionado no existe: $filePath');
            }
          } else {
            print('El archivo no tiene ruta válida');
          }
        }
      } catch (e, stackTrace) {
        print('Error al seleccionar imagen: $e');
        print('Stack trace: $stackTrace');
        rethrow;
      }
      return null;
    }

    // En web usar file_picker también
    if (kIsWeb) {
      try {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );

        if (result != null && result.files.single.path != null) {
          return result.files.single.path;
        }
      } catch (e) {
        print('Error al seleccionar imagen: $e');
      }
      return null;
    }

    // En móviles (Android/iOS) usar image_picker
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        return pickedFile.path;
      }
    } catch (e) {
      print('Error al seleccionar imagen: $e');
    }
    return null;
  }

  /// Copia una imagen al directorio de imágenes de productos y devuelve la ruta relativa
  Future<String?> saveProductImage(String sourcePath) async {
    try {
      final imagesDir = await getImageDirectory();
      final fileName = path.basename(sourcePath);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final newFileName = '$timestamp$fileName';
      final destPath = path.join(imagesDir.path, newFileName);
      
      final sourceFile = File(sourcePath);
      await sourceFile.copy(destPath);
      
      // Devolver una ruta que identifique que es local
      return 'local:$newFileName';
    } catch (e) {
      return null;
    }
  }

  /// Obtiene el archivo de imagen local a partir de la ruta guardada
  Future<File?> getLocalImageFile(String imagePath) async {
    if (!imagePath.startsWith('local:')) {
      return null; // No es una imagen local
    }

    try {
      final fileName = imagePath.replaceFirst('local:', '');
      final imagesDir = await getImageDirectory();
      final file = File(path.join(imagesDir.path, fileName));
      
      if (await file.exists()) {
        return file;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Verifica si una ruta es local o URL
  bool isLocalImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return false;
    return imagePath.startsWith('local:');
  }

  /// Elimina una imagen local
  Future<bool> deleteLocalImage(String imagePath) async {
    if (!isLocalImage(imagePath)) return false;

    try {
      final fileName = imagePath.replaceFirst('local:', '');
      final imagesDir = await getImageDirectory();
      final file = File(path.join(imagesDir.path, fileName));
      
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

