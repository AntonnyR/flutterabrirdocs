class UploadHistory {
  final String id;
  final String pdfFileId;
  final String webUrl;
  final DateTime uploadedAt;
  final bool success;
  final String? errorMessage;

  UploadHistory({
    required this.id,
    required this.pdfFileId,
    required this.webUrl,
    required this.uploadedAt,
    required this.success,
    this.errorMessage,
  });

  // Converter para JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pdfFileId': pdfFileId,
      'webUrl': webUrl,
      'uploadedAt': uploadedAt.toIso8601String(),
      'success': success,
      'errorMessage': errorMessage,
    };
  }

  // Criar a partir de JSON
  factory UploadHistory.fromJson(Map<String, dynamic> json) {
    return UploadHistory(
      id: json['id'],
      pdfFileId: json['pdfFileId'],
      webUrl: json['webUrl'],
      uploadedAt: DateTime.parse(json['uploadedAt']),
      success: json['success'],
      errorMessage: json['errorMessage'],
    );
  }

  // Criar entrada de sucesso
  factory UploadHistory.success({
    required String id,
    required String pdfFileId,
    required String webUrl,
  }) {
    return UploadHistory(
      id: id,
      pdfFileId: pdfFileId,
      webUrl: webUrl,
      uploadedAt: DateTime.now(),
      success: true,
    );
  }

  // Criar entrada de erro
  factory UploadHistory.error({
    required String id,
    required String pdfFileId,
    required String webUrl,
    required String errorMessage,
  }) {
    return UploadHistory(
      id: id,
      pdfFileId: pdfFileId,
      webUrl: webUrl,
      uploadedAt: DateTime.now(),
      success: false,
      errorMessage: errorMessage,
    );
  }

  // Obter status formatado
  String get statusText {
    return success ? 'Sucesso' : 'Erro';
  }

  // Obter data formatada
  String get formattedDate {
    return '${uploadedAt.day.toString().padLeft(2, '0')}/${uploadedAt.month.toString().padLeft(2, '0')}/${uploadedAt.year} ${uploadedAt.hour.toString().padLeft(2, '0')}:${uploadedAt.minute.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return 'UploadHistory(id: $id, success: $success, uploadedAt: $formattedDate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UploadHistory && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}