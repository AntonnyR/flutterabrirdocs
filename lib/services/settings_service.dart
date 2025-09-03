import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/upload_history.dart';

class SettingsService {
  static SettingsService? _instance;
  static SettingsService get instance => _instance ??= SettingsService._();
  
  SettingsService._();

  SharedPreferences? _prefs;
  
  // Chaves para SharedPreferences
  static const String _settingsKey = 'app_settings';
  static const String _historyKey = 'upload_history';
  static const String _firstRunKey = 'first_run';

  // Inicializar o serviço
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Verificar se SharedPreferences está inicializado
  void _ensureInitialized() {
    if (_prefs == null) {
      throw Exception('SettingsService não foi inicializado. Chame init() primeiro.');
    }
  }

  // Salvar configurações
  Future<bool> saveSettings(AppSettings settings) async {
    _ensureInitialized();
    try {
      final settingsJson = json.encode(settings.toJson());
      return await _prefs!.setString(_settingsKey, settingsJson);
    } catch (e) {
      print('Erro ao salvar configurações: $e');
      return false;
    }
  }

  // Carregar configurações
  Future<AppSettings> loadSettings() async {
    _ensureInitialized();
    try {
      final settingsJson = _prefs!.getString(_settingsKey);
      if (settingsJson != null) {
        final settingsMap = json.decode(settingsJson) as Map<String, dynamic>;
        return AppSettings.fromJson(settingsMap);
      }
    } catch (e) {
      print('Erro ao carregar configurações: $e');
    }
    
    // Retornar configurações padrão se não encontrar ou houver erro
    return AppSettings.defaultSettings();
  }

  // Resetar configurações para padrão
  Future<bool> resetSettings() async {
    _ensureInitialized();
    try {
      await _prefs!.remove(_settingsKey);
      return true;
    } catch (e) {
      print('Erro ao resetar configurações: $e');
      return false;
    }
  }

  // Salvar histórico de upload
  Future<bool> saveUploadHistory(List<UploadHistory> history) async {
    _ensureInitialized();
    try {
      final historyJson = json.encode(
        history.map((item) => item.toJson()).toList(),
      );
      return await _prefs!.setString(_historyKey, historyJson);
    } catch (e) {
      print('Erro ao salvar histórico: $e');
      return false;
    }
  }

  // Carregar histórico de upload
  Future<List<UploadHistory>> loadUploadHistory() async {
    _ensureInitialized();
    try {
      final historyJson = _prefs!.getString(_historyKey);
      if (historyJson != null) {
        final historyList = json.decode(historyJson) as List<dynamic>;
        return historyList
            .map((item) => UploadHistory.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      print('Erro ao carregar histórico: $e');
    }
    
    return [];
  }

  // Adicionar item ao histórico
  Future<bool> addToHistory(UploadHistory item) async {
    try {
      final history = await loadUploadHistory();
      history.insert(0, item); // Adicionar no início
      
      // Manter apenas os últimos 50 itens
      if (history.length > 50) {
        history.removeRange(50, history.length);
      }
      
      return await saveUploadHistory(history);
    } catch (e) {
      print('Erro ao adicionar ao histórico: $e');
      return false;
    }
  }

  // Limpar histórico
  Future<bool> clearHistory() async {
    _ensureInitialized();
    try {
      await _prefs!.remove(_historyKey);
      return true;
    } catch (e) {
      print('Erro ao limpar histórico: $e');
      return false;
    }
  }

  // Verificar se é a primeira execução
  Future<bool> isFirstRun() async {
    _ensureInitialized();
    return !(_prefs!.getBool(_firstRunKey) ?? false);
  }

  // Marcar como não sendo mais a primeira execução
  Future<bool> markFirstRunComplete() async {
    _ensureInitialized();
    try {
      return await _prefs!.setBool(_firstRunKey, true);
    } catch (e) {
      print('Erro ao marcar primeira execução: $e');
      return false;
    }
  }

  // Obter estatísticas do histórico
  Future<HistoryStats> getHistoryStats() async {
    try {
      final history = await loadUploadHistory();
      final totalUploads = history.length;
      final successfulUploads = history.where((item) => item.success).length;
      final failedUploads = totalUploads - successfulUploads;
      
      DateTime? lastUpload;
      if (history.isNotEmpty) {
        lastUpload = history.first.uploadedAt;
      }
      
      return HistoryStats(
        totalUploads: totalUploads,
        successfulUploads: successfulUploads,
        failedUploads: failedUploads,
        lastUpload: lastUpload,
      );
    } catch (e) {
      print('Erro ao obter estatísticas: $e');
      return HistoryStats(
        totalUploads: 0,
        successfulUploads: 0,
        failedUploads: 0,
        lastUpload: null,
      );
    }
  }

  // Limpar todos os dados
  Future<bool> clearAllData() async {
    _ensureInitialized();
    try {
      await _prefs!.remove(_settingsKey);
      await _prefs!.remove(_historyKey);
      await _prefs!.remove(_firstRunKey);
      return true;
    } catch (e) {
      print('Erro ao limpar todos os dados: $e');
      return false;
    }
  }

  // Exportar dados (para backup)
  Future<Map<String, dynamic>> exportData() async {
    try {
      final settings = await loadSettings();
      final history = await loadUploadHistory();
      
      return {
        'settings': settings.toJson(),
        'history': history.map((item) => item.toJson()).toList(),
        'exportedAt': DateTime.now().toIso8601String(),
        'version': '1.0',
      };
    } catch (e) {
      print('Erro ao exportar dados: $e');
      return {};
    }
  }

  // Importar dados (para restore)
  Future<bool> importData(Map<String, dynamic> data) async {
    try {
      // Importar configurações
      if (data['settings'] != null) {
        final settings = AppSettings.fromJson(data['settings']);
        await saveSettings(settings);
      }
      
      // Importar histórico
      if (data['history'] != null) {
        final historyList = data['history'] as List<dynamic>;
        final history = historyList
            .map((item) => UploadHistory.fromJson(item as Map<String, dynamic>))
            .toList();
        await saveUploadHistory(history);
      }
      
      return true;
    } catch (e) {
      print('Erro ao importar dados: $e');
      return false;
    }
  }
}

// Classe para estatísticas do histórico
class HistoryStats {
  final int totalUploads;
  final int successfulUploads;
  final int failedUploads;
  final DateTime? lastUpload;

  HistoryStats({
    required this.totalUploads,
    required this.successfulUploads,
    required this.failedUploads,
    this.lastUpload,
  });

  double get successRate {
    if (totalUploads == 0) return 0.0;
    return (successfulUploads / totalUploads) * 100;
  }

  String get formattedSuccessRate {
    return '${successRate.toStringAsFixed(1)}%';
  }
}