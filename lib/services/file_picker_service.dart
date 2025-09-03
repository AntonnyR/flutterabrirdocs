import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../models/pdf_file.dart';

class FilePickerService {
  static const int maxFileSizeBytes = 50 * 1024 * 1024; // 50MB
  static const List<String> allowedExtensions = ['pdf'];

  // Selecionar um arquivo PDF
  static Future<PDFFile?> pickPDFFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
        withData: false,
        withReadStream: false,
      );

      if (result != null && result.files.single.path != null) {
        final platformFile = result.files.single;
        final file = File(platformFile.path!);
        
        // Validar o arquivo
        final validation = await validatePDFFile(file);
        if (!validation.isValid) {
          throw Exception(validation.errorMessage);
        }

        // Criar objeto PDFFile
        return PDFFile(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: platformFile.name,
          path: platformFile.path!,
          size: platformFile.size,
          selectedAt: DateTime.now(),
          mimeType: 'application/pdf',
        );
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao selecionar arquivo: $e');
    }
  }

  // Validar arquivo PDF
  static Future<FileValidationResult> validatePDFFile(File file) async {
    try {
      // Verificar se o arquivo existe
      if (!await file.exists()) {
        return FileValidationResult(
          isValid: false,
          errorMessage: 'Arquivo não encontrado',
        );
      }

      // Verificar extensão
      final fileName = file.path.split('/').last.toLowerCase();
      if (!fileName.endsWith('.pdf')) {
        return FileValidationResult(
          isValid: false,
          errorMessage: 'Apenas arquivos PDF são permitidos',
        );
      }

      // Verificar tamanho
      final fileSize = await file.length();
      if (fileSize > maxFileSizeBytes) {
        final maxSizeMB = maxFileSizeBytes / (1024 * 1024);
        return FileValidationResult(
          isValid: false,
          errorMessage: 'Arquivo muito grande. Tamanho máximo: ${maxSizeMB}MB',
        );
      }

      // Verificar se o arquivo não está vazio
      if (fileSize == 0) {
        return FileValidationResult(
          isValid: false,
          errorMessage: 'Arquivo está vazio',
        );
      }

      return FileValidationResult(isValid: true);
    } catch (e) {
      return FileValidationResult(
        isValid: false,
        errorMessage: 'Erro ao validar arquivo: $e',
      );
    }
  }

  // Obter informações do arquivo
  static Future<FileInfo?> getFileInfo(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return null;
      }

      final stat = await file.stat();
      final fileName = filePath.split('/').last;

      return FileInfo(
        name: fileName,
        path: filePath,
        size: stat.size,
        lastModified: stat.modified,
        isDirectory: stat.type == FileSystemEntityType.directory,
      );
    } catch (e) {
      return null;
    }
  }

  // Verificar se o arquivo ainda existe
  static Future<bool> fileExists(String filePath) async {
    try {
      return await File(filePath).exists();
    } catch (e) {
      return false;
    }
  }

  // Obter tamanho formatado
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}

// Classe para resultado de validação
class FileValidationResult {
  final bool isValid;
  final String? errorMessage;

  FileValidationResult({
    required this.isValid,
    this.errorMessage,
  });
}

// Classe para informações do arquivo
class FileInfo {
  final String name;
  final String path;
  final int size;
  final DateTime lastModified;
  final bool isDirectory;

  FileInfo({
    required this.name,
    required this.path,
    required this.size,
    required this.lastModified,
    required this.isDirectory,
  });

  String get formattedSize => FilePickerService.formatFileSize(size);
}