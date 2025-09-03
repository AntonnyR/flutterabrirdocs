import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import '../models/pdf_file.dart';
import '../models/app_settings.dart';
import '../models/upload_result.dart';
import '../models/upload_history.dart';
import '../services/file_picker_service.dart';
import '../services/upload_service.dart';
import '../services/settings_service.dart';
import '../services/file_handler_service.dart';
import 'webview_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FilePickerService _filePickerService = FilePickerService();
  final UploadService _uploadService = UploadService();
  final SettingsService _settingsService = SettingsService.instance;

  PDFFile? _selectedFile;
  UploadResult? _uploadResult;
  AppSettings? _settings;
  bool _isLoading = false;
  String? _errorMessage;
  List<UploadHistory> _uploadHistory = [];
  
  static void _log(String message) {
    developer.log('[HomePage] $message', name: 'HomePage');
    if (kDebugMode) {
      print('[HomePage] $message');
    }
  }
  
  // Método de teste para simular recebimento de arquivo
  void _testFileReceived() {
    _log('Testing file received simulation');
    // Simular um arquivo PDF de teste
    const testFilePath = '/Users/antonnyrezende/Desktop/test.pdf';
    _handleReceivedFile(testFilePath);
  }

  @override
  void initState() {
    super.initState();
    _log('HomePage initState called');
    _loadSettings();
    _loadHistory();
    _setupFileHandler();
    _log('HomePage initState completed');
  }
  
  @override
  void dispose() {
    _log('HomePage dispose called');
    // Remover callback quando a página for destruída
    FileHandlerService.instance.removeFileReceivedCallback();
    super.dispose();
    _log('HomePage dispose completed');
  }
  
  void _setupFileHandler() {
    _log('Setting up file handler callback');
    
    // Configurar callback para receber arquivos via "Abrir com"
    FileHandlerService.instance.setFileReceivedCallback(_handleReceivedFile);
    _log('File handler callback configured successfully');
    
    // Verificar se há arquivos pendentes no buffer e processá-los
    if (FileHandlerService.instance.hasPendingFiles) {
      _log('Detected pending files in buffer');
      // O método setFileReceivedCallback já processa arquivos pendentes automaticamente
    } else {
      _log('No pending files in buffer');
    }
  }
  
  Future<void> _handleReceivedFile(String filePath) async {
    _log('_handleReceivedFile called with: $filePath');
    
    try {
      final file = File(filePath);
      _log('Checking if file exists: $filePath');
      
      if (await file.exists()) {
        _log('File exists, creating PDFFile object');
        
        // Criar objeto PDFFile a partir do caminho
        final pdfFile = PDFFile(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: file.path.split('/').last,
          path: file.path,
          size: await file.length(),
          selectedAt: DateTime.now(),
        );
        
        _log('PDFFile created: ${pdfFile.name}, size: ${pdfFile.size}');
        
        setState(() {
          _selectedFile = pdfFile;
          _errorMessage = null;
          _uploadResult = null;
        });
        
        _log('State updated with new file selection');
        
        // Mostrar notificação de que o arquivo foi recebido
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Arquivo recebido: ${pdfFile.name}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        
        _log('Notification shown to user');
        
        // Auto upload se configurado
        if (_settings?.autoUpload == true) {
          _log('Auto upload is enabled, starting upload');
          await _uploadPDF();
        } else {
          _log('Auto upload is disabled or settings not loaded');
        }
      } else {
        _log('File does not exist: $filePath');
        _showError('Arquivo não encontrado: $filePath');
      }
    } catch (e) {
      _log('Error in _handleReceivedFile: $e');
      _showError('Erro ao processar arquivo recebido: $e');
    }
  }

  Future<void> _loadSettings() async {
    _log('Loading settings');
    try {
      final settings = await _settingsService.loadSettings();
      setState(() {
        _settings = settings;
      });
      _log('Settings loaded successfully. Auto upload: ${settings.autoUpload}');
    } catch (e) {
      _log('Error loading settings: $e');
      _showError('Erro ao carregar configurações: $e');
    }
  }

  Future<void> _loadHistory() async {
    try {
      final history = await _settingsService.loadUploadHistory();
      setState(() {
        _uploadHistory = history;
      });
    } catch (e) {
      print('Erro ao carregar histórico: $e');
    }
  }

  Future<void> _selectPDF() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _uploadResult = null;
    });

    try {
      final file = await FilePickerService.pickPDFFile();
      if (file != null) {
        setState(() {
          _selectedFile = file;
        });
        
        // Auto upload se configurado
        if (_settings?.autoUpload == true) {
          await _uploadPDF();
        }
      }
    } catch (e) {
      _showError('Erro ao selecionar arquivo: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _uploadPDF() async {
    if (_selectedFile == null || _settings == null) {
      _showError('Nenhum arquivo selecionado ou configurações não carregadas');
      return;
    }

    if (_settings!.webAppUrl.isEmpty) {
      _showError('URL da aplicação web não configurada. Acesse as configurações.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _uploadResult = UploadResult.loading();
    });

    try {
      // Simular stream de progresso
      setState(() {
        _uploadResult = UploadResult.loading(progress: 0.0);
      });
      
      final result = await UploadService.uploadPDF(
        pdfFile: _selectedFile!,
        webAppUrl: _settings!.webAppUrl,
        onProgress: (progress) {
          setState(() {
            _uploadResult = UploadResult.loading(progress: progress);
          });
        },
      );
      
      setState(() {
        _uploadResult = result;
      });

      // Se o upload foi concluído (sucesso ou erro)
      if (!result.isLoading) {
        // Adicionar ao histórico
        final history = result.success
              ? UploadHistory.success(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  pdfFileId: _selectedFile!.id,
                  webUrl: result.uploadUrl ?? _settings!.webAppUrl,
                )
              : UploadHistory.error(
                   id: DateTime.now().millisecondsSinceEpoch.toString(),
                   pdfFileId: _selectedFile!.id,
                   webUrl: _settings!.webAppUrl,
                   errorMessage: result.errorMessage ?? 'Erro desconhecido',
                 );

        await _settingsService.addToHistory(history);
        await _loadHistory();

        // Se sucesso e não é simulação, abrir WebView
        if (result.success && result.uploadUrl != null) {
          _openWebView(result.uploadUrl!);
        }
      }
    } catch (e) {
      setState(() {
        _uploadResult = UploadResult.error(
          errorMessage: 'Erro no upload: $e',
        );
      });
      _showError('Erro no upload: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _openWebView(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WebViewPage(url: url),
      ),
    );
  }

  void _openSettings() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsPage(),
      ),
    );

    // Recarregar configurações se foram alteradas
    if (result == true) {
      await _loadSettings();
    }
  }

  void _showError(String message) {
    setState(() {
      _errorMessage = message;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _clearSelection() {
    setState(() {
      _selectedFile = null;
      _uploadResult = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Uploader'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: 'Configurações',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card de seleção de arquivo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.picture_as_pdf, color: Colors.red),
                        const SizedBox(width: 8),
                        const Text(
                          'Selecionar PDF',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (_selectedFile != null)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _clearSelection,
                            tooltip: 'Limpar seleção',
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_selectedFile == null) ...
                      [
                        const Text(
                          'Nenhum arquivo selecionado',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isLoading ? null : _selectPDF,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.folder_open),
                          label: Text(_isLoading ? 'Selecionando...' : 'Selecionar PDF'),
                        ),
                      ]
                    else ...
                      [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedFile!.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tamanho: ${_selectedFile!.formattedSize}',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              Text(
                                'Selecionado em: ${_selectedFile!.formattedSelectedAt}',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : _uploadPDF,
                                icon: const Icon(Icons.cloud_upload),
                                label: const Text('Fazer Upload'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: _isLoading ? null : _selectPDF,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Trocar'),
                            ),
                          ],
                        ),
                      ],
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Card de status do upload
            if (_uploadResult != null) ...
              [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _uploadResult!.success
                                  ? Icons.check_circle
                                  : _uploadResult!.hasError
                                      ? Icons.error
                                      : Icons.cloud_upload,
                              color: _uploadResult!.success
                                  ? Colors.green
                                  : _uploadResult!.hasError
                                      ? Colors.red
                                      : Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _uploadResult!.isLoading
                                  ? 'Fazendo Upload...'
                                  : _uploadResult!.success
                                      ? 'Upload Concluído'
                                      : 'Erro no Upload',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_uploadResult!.isLoading) ...
                          [
                            LinearProgressIndicator(
                              value: _uploadResult!.progress,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${(_uploadResult!.progress * 100).toInt()}%',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ]
                        else if (_uploadResult!.success) ...
                          [
                            Text(
                              'PDF enviado com sucesso!',
                              style: TextStyle(color: Colors.green.shade700),
                            ),
                            if (_uploadResult!.uploadUrl != null) ...
                              [
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: () => _openWebView(_uploadResult!.uploadUrl!),
                                  icon: const Icon(Icons.open_in_browser),
                                  label: const Text('Abrir PDF'),
                                ),
                              ],
                          ]
                        else if (_uploadResult!.hasError) ...
                          [
                            Text(
                              _uploadResult!.errorMessage ?? 'Erro desconhecido',
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            
            // Histórico de uploads
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.history),
                          const SizedBox(width: 8),
                          const Text(
                            'Histórico de Uploads',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (_uploadHistory.isNotEmpty)
                            TextButton(
                              onPressed: () async {
                                await _settingsService.clearHistory();
                                await _loadHistory();
                              },
                              child: const Text('Limpar'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _uploadHistory.isEmpty
                            ? const Center(
                                child: Text(
                                  'Nenhum upload realizado ainda',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _uploadHistory.length,
                                itemBuilder: (context, index) {
                                  final item = _uploadHistory[index];
                                  return ListTile(
                                    leading: Icon(
                                      item.success ? Icons.check_circle : Icons.error,
                                      color: item.success ? Colors.green : Colors.red,
                                    ),
                                    title: Text(item.formattedDate),
                                    subtitle: Text(
                                      item.success
                                          ? 'Upload realizado com sucesso'
                                          : item.errorMessage ?? 'Erro desconhecido',
                                    ),
                                    trailing: item.success
                                        ? IconButton(
                                            icon: const Icon(Icons.open_in_browser),
                                            onPressed: () => _openWebView(item.webUrl),
                                            tooltip: 'Abrir PDF',
                                          )
                                        : null,
                                  );
                                },
                              ),
                ),
                // Botão de teste (apenas em modo debug)
                if (kDebugMode)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: ElevatedButton(
                      onPressed: _testFileReceived,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('🧪 Testar Recebimento'),
                    ),
                  ),
              ],
            ),
          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}