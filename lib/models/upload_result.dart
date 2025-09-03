class UploadResult {
  final bool success;
  final String? uploadUrl;
  final double progress;
  final String? errorMessage;
  final int? statusCode;

  UploadResult({
    required this.success,
    this.uploadUrl,
    this.progress = 0.0,
    this.errorMessage,
    this.statusCode,
  });

  // Converter para JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'uploadUrl': uploadUrl,
      'progress': progress,
      'errorMessage': errorMessage,
      'statusCode': statusCode,
    };
  }

  // Criar a partir de JSON
  factory UploadResult.fromJson(Map<String, dynamic> json) {
    return UploadResult(
      success: json['success'],
      uploadUrl: json['uploadUrl'],
      progress: json['progress']?.toDouble() ?? 0.0,
      errorMessage: json['errorMessage'],
      statusCode: json['statusCode'],
    );
  }

  // Estado de carregamento
  factory UploadResult.loading({double progress = 0.0}) {
    return UploadResult(
      success: false,
      progress: progress,
    );
  }

  // Estado de sucesso
  factory UploadResult.success({
    required String uploadUrl,
    int? statusCode,
  }) {
    return UploadResult(
      success: true,
      uploadUrl: uploadUrl,
      progress: 1.0,
      statusCode: statusCode ?? 200,
    );
  }

  // Estado de erro
  factory UploadResult.error({
    required String errorMessage,
    int? statusCode,
  }) {
    return UploadResult(
      success: false,
      errorMessage: errorMessage,
      progress: 0.0,
      statusCode: statusCode,
    );
  }

  // Verificar se está carregando
  bool get isLoading {
    return !success && errorMessage == null && progress > 0.0;
  }

  // Verificar se houve erro
  bool get hasError {
    return !success && errorMessage != null;
  }

  // Obter progresso em percentual
  int get progressPercentage {
    return (progress * 100).round();
  }

  // Criar uma cópia com modificações
  UploadResult copyWith({
    bool? success,
    String? uploadUrl,
    double? progress,
    String? errorMessage,
    int? statusCode,
  }) {
    return UploadResult(
      success: success ?? this.success,
      uploadUrl: uploadUrl ?? this.uploadUrl,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      statusCode: statusCode ?? this.statusCode,
    );
  }

  @override
  String toString() {
    if (success) {
      return 'UploadResult.success(uploadUrl: $uploadUrl)';
    } else if (hasError) {
      return 'UploadResult.error(errorMessage: $errorMessage)';
    } else {
      return 'UploadResult.loading(progress: ${progressPercentage}%)';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UploadResult &&
        other.success == success &&
        other.uploadUrl == uploadUrl &&
        other.progress == progress &&
        other.errorMessage == errorMessage &&
        other.statusCode == statusCode;
  }

  @override
  int get hashCode {
    return Object.hash(success, uploadUrl, progress, errorMessage, statusCode);
  }
}