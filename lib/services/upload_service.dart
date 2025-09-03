import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pdf_file.dart';
import '../models/upload_result.dart';

class UploadService {
  static const int timeoutSeconds = 30;
  static const int maxRetries = 3;

  // Upload de PDF para aplicação web
  static Future<UploadResult> uploadPDF({
    required PDFFile pdfFile,
    required String webAppUrl,
    Function(double)? onProgress,
  }) async {
    try {
      // Validar URL
      if (!isValidUrl(webAppUrl)) {
        return UploadResult.error(
          errorMessage: 'URL inválida: $webAppUrl',
        );
      }

      // Verificar se o arquivo existe
      final file = File(pdfFile.path);
      if (!await file.exists()) {
        return UploadResult.error(
          errorMessage: 'Arquivo não encontrado: ${pdfFile.name}',
        );
      }

      // Se a URL contém 'example.com', simular upload
      if (webAppUrl.contains('example.com')) {
        return await simulateUpload(
          pdfFile: pdfFile,
          webAppUrl: webAppUrl,
          onProgress: onProgress,
        );
      }

      // Upload real
      return await performRealUpload(
        pdfFile: pdfFile,
        webAppUrl: webAppUrl,
        onProgress: onProgress,
      );
    } catch (e) {
      return UploadResult.error(
        errorMessage: 'Erro durante upload: $e',
      );
    }
  }

  // Realizar upload real
  static Future<UploadResult> performRealUpload({
    required PDFFile pdfFile,
    required String webAppUrl,
    Function(double)? onProgress,
  }) async {
    try {
      final file = File(pdfFile.path);
      final request = http.MultipartRequest('POST', Uri.parse(webAppUrl));
      
      // Adicionar arquivo
      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        pdfFile.path,
        filename: pdfFile.name,
      );
      request.files.add(multipartFile);

      // Adicionar headers
      request.headers.addAll({
        'Content-Type': 'multipart/form-data',
        'Accept': 'application/json',
      });

      // Adicionar campos adicionais
      request.fields['filename'] = pdfFile.name;
      request.fields['filesize'] = pdfFile.size.toString();
      request.fields['timestamp'] = DateTime.now().toIso8601String();

      // Enviar requisição
      final streamedResponse = await request.send().timeout(
        Duration(seconds: timeoutSeconds),
      );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Sucesso
        String uploadUrl = webAppUrl;
        
        // Tentar extrair URL do response
        try {
          final responseData = json.decode(response.body);
          if (responseData['url'] != null) {
            uploadUrl = responseData['url'];
          } else if (responseData['viewUrl'] != null) {
            uploadUrl = responseData['viewUrl'];
          }
        } catch (e) {
          // Usar URL padrão se não conseguir parsear
        }

        onProgress?.call(1.0);
        return UploadResult.success(
          uploadUrl: uploadUrl,
          statusCode: response.statusCode,
        );
      } else {
        // Erro HTTP
        String errorMessage = 'Erro HTTP ${response.statusCode}';
        try {
          final responseData = json.decode(response.body);
          if (responseData['error'] != null) {
            errorMessage = responseData['error'];
          } else if (responseData['message'] != null) {
            errorMessage = responseData['message'];
          }
        } catch (e) {
          // Usar mensagem padrão
        }

        return UploadResult.error(
          errorMessage: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return UploadResult.error(
        errorMessage: 'Erro de conexão: $e',
      );
    }
  }

  // Simular upload para demonstração
  static Future<UploadResult> simulateUpload({
    required PDFFile pdfFile,
    required String webAppUrl,
    Function(double)? onProgress,
  }) async {
    try {
      // Simular progresso
      for (int i = 0; i <= 100; i += 10) {
        await Future.delayed(Duration(milliseconds: 100));
        onProgress?.call(i / 100.0);
      }

      // Simular URL de visualização
      final viewUrl = '$webAppUrl/view/${pdfFile.id}';
      
      return UploadResult.success(
        uploadUrl: viewUrl,
        statusCode: 200,
      );
    } catch (e) {
      return UploadResult.error(
        errorMessage: 'Erro na simulação: $e',
      );
    }
  }

  // Verificar se uma URL é válida
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }
  


  // Testar conexão com a URL
  static Future<bool> testConnection(String url) async {
    try {
      final response = await http.head(
        Uri.parse(url),
        headers: {'User-Agent': 'PDF-Uploader/1.0'},
      ).timeout(Duration(seconds: 10));
      
      return response.statusCode < 500;
    } catch (e) {
      return false;
    }
  }

  // Verificar se o serviço está disponível
  static Future<ServiceStatus> checkServiceStatus(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'PDF-Uploader/1.0'},
      ).timeout(Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return ServiceStatus.available;
      } else if (response.statusCode >= 500) {
        return ServiceStatus.serverError;
      } else {
        return ServiceStatus.unavailable;
      }
    } catch (e) {
      return ServiceStatus.connectionError;
    }
  }

  // Cancelar upload (para implementação futura)
  static void cancelUpload() {
    // Implementar cancelamento se necessário
  }
}

// Enum para status do serviço
enum ServiceStatus {
  available,
  unavailable,
  serverError,
  connectionError,
}

// Extensão para ServiceStatus
extension ServiceStatusExtension on ServiceStatus {
  String get message {
    switch (this) {
      case ServiceStatus.available:
        return 'Serviço disponível';
      case ServiceStatus.unavailable:
        return 'Serviço indisponível';
      case ServiceStatus.serverError:
        return 'Erro no servidor';
      case ServiceStatus.connectionError:
        return 'Erro de conexão';
    }
  }

  bool get isAvailable => this == ServiceStatus.available;
}