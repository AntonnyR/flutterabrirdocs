# Documento de Arquitetura Técnica - Flutter PDF Desktop App

## 1. Design da Arquitetura

```mermaid
graph TD
    A[Flutter Desktop App] --> B[File Picker Service]
    A --> C[Upload Service]
    A --> D[WebView Controller]
    A --> E[Local Storage]
    
    B --> F[Sistema de Arquivos Local]
    C --> G[Aplicação Web Externa]
    D --> G
    E --> H[Configurações Locais]
    
    subgraph "Camada de Apresentação"
        A
        D
    end
    
    subgraph "Camada de Serviços"
        B
        C
        E
    end
    
    subgraph "Camada Externa"
        F
        G
        H
    end
```

## 2. Descrição da Tecnologia

- Frontend: Flutter@3.16 + Material Design + desktop platform support
- Plugins: file_picker@6.0.0, http@1.1.0, webview_flutter@4.4.2
- Armazenamento: shared_preferences@2.2.2 para configurações locais
- Plataformas: Windows (win32) + macOS (Cocoa)

## 3. Definições de Rotas

| Rota | Propósito |
|------|----------|
| / | Página principal com seletor de PDF e upload automático |
| /webview | Página de webview para exibição do PDF uploadado |
| /settings | Página de configurações da aplicação |

## 4. Definições de API

### 4.1 APIs Principais

**Seleção de Arquivo PDF**
```dart
Future<FilePickerResult?> pickPDFFile()
```

Parâmetros:
| Nome do Parâmetro | Tipo | Obrigatório | Descrição |
|-------------------|------|-------------|-----------|
| allowedExtensions | List<String> | false | Extensões permitidas (padrão: ['pdf']) |
| allowMultiple | bool | false | Permitir múltiplos arquivos (padrão: false) |

Resposta:
| Nome do Parâmetro | Tipo | Descrição |
|-------------------|------|-----------|
| files | List<PlatformFile> | Lista de arquivos selecionados |
| paths | List<String> | Caminhos dos arquivos |

Exemplo:
```dart
{
  "files": [{
    "name": "documento.pdf",
    "path": "/Users/user/Documents/documento.pdf",
    "size": 1024000
  }]
}
```

**Upload Real para Web**
```dart
Future<UploadResult> uploadPDFToWeb(String filePath, String webUrl)
```

Parâmetros:
| Nome do Parâmetro | Tipo | Obrigatório | Descrição |
|-------------------|------|-------------|-----------||
| filePath | String | true | Caminho do arquivo PDF local |
| webUrl | String | true | URL da aplicação web de destino |
| onProgress | Function(double) | false | Callback para progresso do upload |

Resposta:
| Nome do Parâmetro | Tipo | Descrição |
|-------------------|------|-----------||
| success | bool | Status do upload |
| uploadUrl | String | URL do arquivo na aplicação web |
| progress | double | Progresso do upload (0.0 a 1.0) |

## 5. Arquitetura do Servidor

```mermaid
graph TD
    A[Flutter Desktop App] --> B[File System Access]
    A --> C[HTTP Upload Service]
    A --> D[WebView Controller]
    C --> E[Web Application]
    D --> E
    
    subgraph "Desktop Layer"
        A
        B
    end
    
    subgraph "Upload Layer"
        C
    end
    
    subgraph "Display Layer"
        D
    end
    
    subgraph "Web Layer"
        E
    end
```

## 6. Modelo de Dados

### 6.1 Definição do Modelo de Dados

```mermaid
erDiagram
    PDF_FILE {
        string id PK
        string name
        string path
        int size
        datetime selected_at
        string mime_type
    }
    
    APP_SETTINGS {
        string id PK
        string web_app_url
        bool auto_upload
        string default_pdf_path
        datetime updated_at
    }
    
    UPLOAD_HISTORY {
        string id PK
        string pdf_file_id FK
        string web_url
        datetime uploaded_at
        bool success
    }
    
    PDF_FILE ||--o{ UPLOAD_HISTORY : uploads
```

### 6.2 Linguagem de Definição de Dados

**Modelo de Arquivo PDF (PDFFile)**
```dart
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
}
```

**Configurações da Aplicação (AppSettings)**
```dart
class AppSettings {
  final String webAppUrl;
  final bool autoUpload;
  final String defaultPdfPath;
  final DateTime updatedAt;
  
  AppSettings({
    required this.webAppUrl,
    this.autoUpload = false,
    this.defaultPdfPath = '',
    required this.updatedAt,
  });
  
  // Métodos para serialização JSON
  Map<String, dynamic> toJson() => {
    'webAppUrl': webAppUrl,
    'autoUpload': autoUpload,
    'defaultPdfPath': defaultPdfPath,
    'updatedAt': updatedAt.toIso8601String(),
  };
}
```

**Histórico de Upload (UploadHistory)**
```dart
class UploadHistory {
  final String id;
  final String pdfFileId;
  final String webUrl;
  final DateTime uploadedAt;
  final bool success;
  
  UploadHistory({
    required this.id,
    required this.pdfFileId,
    required this.webUrl,
    required this.uploadedAt,
    required this.success,
  });
}
```

**Armazenamento Local com SharedPreferences**
```dart
// Salvar configurações
final prefs = await SharedPreferences.getInstance();
await prefs.setString('app_settings', jsonEncode(appSettings.toJson()));

// Carregar configurações
final settingsJson = prefs.getString('app_settings');
if (settingsJson != null) {
  final settings = AppSettings.fromJson(jsonDecode(settingsJson));
}
```