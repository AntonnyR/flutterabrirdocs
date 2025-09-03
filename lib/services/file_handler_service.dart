import 'package:flutter/services.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;

class FileHandlerService {
  static final FileHandlerService _instance = FileHandlerService._internal();
  static FileHandlerService get instance => _instance;
  
  FileHandlerService._internal();
  
  static const MethodChannel _channel = MethodChannel('com.pdfuploader.file_handler');
  
  // Callback para quando um arquivo é recebido
  Function(String)? onFileReceived;
  
  // Buffer para armazenar arquivos recebidos antes do callback ser configurado
  final List<String> _pendingFiles = [];
  
  static void _log(String message) {
    developer.log('[FileHandlerService] $message', name: 'FileHandler');
    if (kDebugMode) {
      print('[FileHandlerService] $message');
    }
  }
  
  void init() {
    _log('Initializing FileHandlerService');
    _channel.setMethodCallHandler(_handleMethodCall);
    _log('MethodCallHandler set successfully');
  }
  
  Future<dynamic> _handleMethodCall(MethodCall call) async {
    _log('Received method call: ${call.method} with arguments: ${call.arguments}');
    
    switch (call.method) {
      case 'openFile':
        final String filePath = call.arguments as String;
        _log('Processing openFile request for: $filePath');
        await _handleOpenFile(filePath);
        break;
      default:
        _log('Unknown method call: ${call.method}');
        throw PlatformException(
          code: 'Unimplemented',
          details: 'Method ${call.method} not implemented',
        );
    }
  }
  
  Future<void> _handleOpenFile(String filePath) async {
    _log('Handling open file request for: $filePath');
    
    try {
      // Verificar se o arquivo existe
      final file = File(filePath);
      if (await file.exists()) {
        _log('File exists, continuing processing');
        // Verificar se é um arquivo PDF
        if (filePath.toLowerCase().endsWith('.pdf')) {
          _log('File is a valid PDF');
          // Chamar o callback se estiver definido
          if (onFileReceived != null) {
            _log('Callback is available, calling onFileReceived');
            onFileReceived!(filePath);
            _log('onFileReceived callback executed successfully');
          } else {
            _log('No callback available, adding to pending files buffer');
            // Se não há callback, armazenar no buffer
            _pendingFiles.add(filePath);
            _log('File added to pending buffer. Total pending: ${_pendingFiles.length}');
          }
        } else {
          _log('File is not a PDF: $filePath');
        }
      } else {
        _log('File does not exist: $filePath');
      }
    } catch (e) {
      _log('Erro ao processar arquivo: $e');
    }
  }
  
  // Método para registrar callback
  void setFileReceivedCallback(Function(String) callback) {
    _log('Setting file received callback');
    onFileReceived = callback;
    _log('Callback set successfully');
    
    // Processar arquivos pendentes
    _processPendingFiles();
  }
  
  // Método para remover callback
  void removeFileReceivedCallback() {
    _log('Clearing file received callback');
    onFileReceived = null;
    _log('Callback cleared successfully');
  }
  
  // Processar arquivos que estavam no buffer
  void _processPendingFiles() {
    if (onFileReceived != null && _pendingFiles.isNotEmpty) {
      _log('Processing ${_pendingFiles.length} pending files');
      
      // Processar todos os arquivos pendentes
      for (final filePath in _pendingFiles) {
        _log('Processing pending file: $filePath');
        onFileReceived!(filePath);
      }
      
      // Limpar o buffer
      _pendingFiles.clear();
      _log('All pending files processed and buffer cleared');
    } else if (onFileReceived != null) {
      _log('No pending files to process');
    }
  }
  
  // Método para verificar se há arquivos pendentes
  bool get hasPendingFiles => _pendingFiles.isNotEmpty;
  
  // Método para obter a lista de arquivos pendentes (para debug)
  List<String> get pendingFiles => List.unmodifiable(_pendingFiles);
  
  // Método para limpar arquivos pendentes manualmente (se necessário)
  void clearPendingFiles() {
    _pendingFiles.clear();
  }
}