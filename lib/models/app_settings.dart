class AppSettings {
  final String webAppUrl;
  final bool autoUpload;
  final String defaultPdfPath;
  final DateTime updatedAt;

  AppSettings({
    this.webAppUrl = '',
    this.autoUpload = false,
    this.defaultPdfPath = '',
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  // Configurações padrão
  factory AppSettings.defaultSettings() {
    return AppSettings(
      webAppUrl: 'https://example.com',
      autoUpload: false,
      defaultPdfPath: '',
    );
  }

  // Converter para JSON
  Map<String, dynamic> toJson() {
    return {
      'webAppUrl': webAppUrl,
      'autoUpload': autoUpload,
      'defaultPdfPath': defaultPdfPath,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Criar a partir de JSON
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      webAppUrl: json['webAppUrl'] as String,
      autoUpload: json['autoUpload'] as bool? ?? false,
      defaultPdfPath: json['defaultPdfPath'] as String? ?? '',
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  // Criar uma cópia com modificações
  AppSettings copyWith({
    String? webAppUrl,
    bool? autoUpload,
    String? defaultPdfPath,
    DateTime? updatedAt,
  }) {
    return AppSettings(
      webAppUrl: webAppUrl ?? this.webAppUrl,
      autoUpload: autoUpload ?? this.autoUpload,
      defaultPdfPath: defaultPdfPath ?? this.defaultPdfPath,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // Verificar se a URL é válida
  bool get isValidUrl {
    try {
      final uri = Uri.parse(webAppUrl);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  @override
  String toString() {
    return 'AppSettings(webAppUrl: $webAppUrl, autoUpload: $autoUpload)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.webAppUrl == webAppUrl &&
        other.autoUpload == autoUpload &&
        other.defaultPdfPath == defaultPdfPath;
  }

  @override
  int get hashCode {
    return Object.hash(webAppUrl, autoUpload, defaultPdfPath);
  }
}