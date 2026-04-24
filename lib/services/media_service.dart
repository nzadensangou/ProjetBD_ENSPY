import 'dart:io';

/// Service pour gérer l'upload simulé de médias
class MediaService {
  /// Upload une image et retourne une URL fake unique
  ///
  /// En production, cela enverrait l'image vers un serveur.
  /// Pour la démo, on génère une URL fake unique basée sur le timestamp.
  Future<String> uploadImage(File imageFile) async {
    // Simuler le délai d'upload réseau (~800ms)
    await Future.delayed(const Duration(milliseconds: 800));

    // Générer une URL fake unique basée sur le timestamp
    // Pattern: https://fake-upload.demo/image/{timestamp}_{random}.jpg
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecond;

    final fakeUrl = 'https://fake-upload.demo/image/$timestamp\_$random.jpg';

    // En production, ici on retournerait l'URL du serveur
    return fakeUrl;
  }

  /// Valide qu'un fichier est une image valide
  bool isValidImageFile(File file) {
    final path = file.path.toLowerCase();
    return path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png') ||
        path.endsWith('.gif') ||
        path.endsWith('.webp');
  }

  /// Obtient l'extension du fichier
  String getFileExtension(File file) {
    return file.path.split('.').last.toLowerCase();
  }
}
