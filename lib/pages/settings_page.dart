import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';
import '../services/settings_service.dart';
import '../services/upload_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsService _settingsService = SettingsService.instance;
  final UploadService _uploadService = UploadService();
  
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _pathController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  AppSettings? _settings;
  bool _isLoading = false;
  bool _isTesting = false;
  bool _hasChanges = false;
  String? _testResult;
  HistoryStats? _stats;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadStats();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final settings = await _settingsService.loadSettings();
      setState(() {
        _settings = settings;
        _urlController.text = settings.webAppUrl;
        _pathController.text = settings.defaultPdfPath;
      });
    } catch (e) {
      _showError('Erro ao carregar configurações: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _settingsService.getHistoryStats();
      setState(() {
        _stats = stats;
      });
    } catch (e) {
      print('Erro ao carregar estatísticas: $e');
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final newSettings = _settings!.copyWith(
        webAppUrl: _urlController.text.trim(),
        defaultPdfPath: _pathController.text.trim(),
        updatedAt: DateTime.now(),
      );

      final success = await _settingsService.saveSettings(newSettings);
      
      if (success) {
        setState(() {
          _settings = newSettings;
          _hasChanges = false;
        });
        
        _showSuccess('Configurações salvas com sucesso!');
        
        // Retornar true para indicar que as configurações foram alteradas
        Navigator.of(context).pop(true);
      } else {
        _showError('Erro ao salvar configurações');
      }
    } catch (e) {
      _showError('Erro ao salvar configurações: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testConnection() async {
    final url = _urlController.text.trim();
    
    if (url.isEmpty) {
      _showError('Digite uma URL para testar');
      return;
    }

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    try {
      final isConnected = await UploadService.testConnection(url);
      
      setState(() {
        _testResult = isConnected 
            ? 'Conexão bem-sucedida!' 
            : 'Falha na conexão';
      });
      
      if (isConnected) {
        _showSuccess('Conexão testada com sucesso!');
      } else {
        _showError('Não foi possível conectar à URL');
      }
    } catch (e) {
      setState(() {
        _testResult = 'Erro: $e';
      });
      _showError('Erro ao testar conexão: $e');
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _resetSettings() async {
    final confirmed = await _showConfirmDialog(
      'Resetar Configurações',
      'Tem certeza que deseja resetar todas as configurações para os valores padrão?',
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _settingsService.resetSettings();
      
      if (success) {
        await _loadSettings();
        _showSuccess('Configurações resetadas com sucesso!');
      } else {
        _showError('Erro ao resetar configurações');
      }
    } catch (e) {
      _showError('Erro ao resetar configurações: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await _showConfirmDialog(
      'Limpar Todos os Dados',
      'Tem certeza que deseja limpar todas as configurações e histórico? Esta ação não pode ser desfeita.',
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _settingsService.clearAllData();
      
      if (success) {
        await _loadSettings();
        await _loadStats();
        _showSuccess('Todos os dados foram limpos!');
      } else {
        _showError('Erro ao limpar dados');
      }
    } catch (e) {
      _showError('Erro ao limpar dados: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
    
    return result ?? false;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _onFieldChanged() {
    if (_settings != null) {
      final hasUrlChanged = _urlController.text.trim() != _settings!.webAppUrl;
      final hasPathChanged = _pathController.text.trim() != _settings!.defaultPdfPath;
      
      setState(() {
        _hasChanges = hasUrlChanged || hasPathChanged;
        _testResult = null; // Limpar resultado do teste quando URL muda
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _isLoading ? null : _saveSettings,
              child: const Text(
                'Salvar',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Configurações da aplicação web
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.web),
                                SizedBox(width: 8),
                                Text(
                                  'Aplicação Web',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _urlController,
                              decoration: InputDecoration(
                                labelText: 'URL da Aplicação Web',
                                hintText: 'https://exemplo.com',
                                prefixIcon: const Icon(Icons.link),
                                suffixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_testResult != null)
                                      Icon(
                                        _testResult!.contains('sucesso')
                                            ? Icons.check_circle
                                            : Icons.error,
                                        color: _testResult!.contains('sucesso')
                                            ? Colors.green
                                            : Colors.red,
                                        size: 20,
                                      ),
                                    IconButton(
                                      icon: _isTesting
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            )
                                          : const Icon(Icons.wifi_protected_setup),
                                      onPressed: _isTesting ? null : _testConnection,
                                      tooltip: 'Testar Conexão',
                                    ),
                                  ],
                                ),
                              ),
                              keyboardType: TextInputType.url,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Por favor, insira a URL da aplicação web';
                                }
                                if (!UploadService.isValidUrl(value.trim())) {
                                  return 'Por favor, insira uma URL válida';
                                }
                                return null;
                              },
                              onChanged: (_) => _onFieldChanged(),
                            ),
                            if (_testResult != null) ...
                              [
                                const SizedBox(height: 8),
                                Text(
                                  _testResult!,
                                  style: TextStyle(
                                    color: _testResult!.contains('sucesso')
                                        ? Colors.green
                                        : Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Configurações de arquivo
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.folder),
                                SizedBox(width: 8),
                                Text(
                                  'Configurações de Arquivo',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _pathController,
                              decoration: const InputDecoration(
                                labelText: 'Caminho Padrão para PDFs',
                                hintText: '/Users/usuario/Documents',
                                prefixIcon: Icon(Icons.folder_open),
                              ),
                              onChanged: (_) => _onFieldChanged(),
                            ),
                            const SizedBox(height: 16),
                            if (_settings != null)
                              SwitchListTile(
                                title: const Text('Upload Automático'),
                                subtitle: const Text(
                                  'Fazer upload automaticamente após selecionar o arquivo',
                                ),
                                value: _settings!.autoUpload,
                                onChanged: (value) {
                                  setState(() {
                                    _settings = _settings!.copyWith(autoUpload: value);
                                    _hasChanges = true;
                                  });
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Estatísticas
                    if (_stats != null)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.analytics),
                                  SizedBox(width: 8),
                                  Text(
                                    'Estatísticas',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      'Total de Uploads',
                                      _stats!.totalUploads.toString(),
                                      Icons.cloud_upload,
                                      Colors.blue,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildStatCard(
                                      'Sucessos',
                                      _stats!.successfulUploads.toString(),
                                      Icons.check_circle,
                                      Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      'Falhas',
                                      _stats!.failedUploads.toString(),
                                      Icons.error,
                                      Colors.red,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildStatCard(
                                      'Taxa de Sucesso',
                                      _stats!.formattedSuccessRate,
                                      Icons.trending_up,
                                      Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                    const SizedBox(height: 16),
                    
                    // Ações
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.settings),
                                SizedBox(width: 8),
                                Text(
                                  'Ações',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _resetSettings,
                                    icon: const Icon(Icons.restore),
                                    label: const Text('Resetar'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _clearAllData,
                                    icon: const Icon(Icons.delete_forever),
                                    label: const Text('Limpar Tudo'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Botão de salvar
                    if (_hasChanges)
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _saveSettings,
                        icon: const Icon(Icons.save),
                        label: const Text('Salvar Configurações'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}