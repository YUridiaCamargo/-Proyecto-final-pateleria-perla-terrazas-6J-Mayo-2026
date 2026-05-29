import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class StorageService {
  static const String _cloudName = 'do4iaqg2w';
  static const String _uploadPreset = 'perlapastel';
  static const String _baseUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  /// Sube imagen usando bytes — compatible con Flutter Web y móvil.
  Future<String?> subirImagenBytes(Uint8List bytes, String fileName) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_baseUrl))
        ..fields['upload_preset'] = _uploadPreset
        ..files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: fileName),
        );

      final response = await request.send();
      final body = json.decode(await response.stream.bytesToString());

      if (response.statusCode == 200 && body['secure_url'] != null) {
        return body['secure_url'] as String;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> eliminarImagen(String url) async {
    // Cloudinary unsigned upload no permite eliminar imágenes fácilmente.
    // Para eliminación se requiere API Key y Secret (firmado).
  }
}
