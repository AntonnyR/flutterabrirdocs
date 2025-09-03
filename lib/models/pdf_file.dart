class PDFFile {
  final String id;
  final String name;
  final String path;
  final int size;
  final DateTime selectedAt;
  final String mimeType;

  PDFFile({
    required this.id,
    required this.name,
    required this.path,
    required this.size,
    required this.selectedAt,
    this.mimeType = 'application/pdf',
  });

  // Converter para JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'size': size,
      'selectedAt': selectedAt.toIso8601String(),
      'mimeType': mimeType,
    };
  }

  // Criar a partir de JSON
  factory PDFFile.fromJson(Map<String, dynamic> json) {
    return PDFFile(
      id: json['id'],
      name: json['name'],
      path: json['path'],
      size: json['size'],
      selectedAt: DateTime.parse(json['selectedAt']),
      mimeType: json['mimeType'] ?? 'application/pdf',
    );
  }

  // Obter tamanho formatado
  String get formattedSize {
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  // Getter para verificar se é um PDF válido
  bool get isValidPDF => mimeType == 'application/pdf' && name.toLowerCase().endsWith('.pdf');
  
  // Getter para data formatada
  String get formattedSelectedAt {
    return '${selectedAt.day.toString().padLeft(2, '0')}/${selectedAt.month.toString().padLeft(2, '0')}/${selectedAt.year} às ${selectedAt.hour.toString().padLeft(2, '0')}:${selectedAt.minute.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return 'PDFFile(id: $id, name: $name, size: $formattedSize)';
  }

  // Método para comparar objetos
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PDFFile &&
        other.id == id &&
        other.name == name &&
        other.path == path &&
        other.size == size &&
        other.selectedAt == selectedAt &&
        other.mimeType == mimeType;
  }
  
  @override
  int get hashCode {
    return Object.hash(id, name, path, size, selectedAt, mimeType);
  }
}