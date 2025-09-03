# Instalação e Teste no macOS

## Problema Identificado

Quando executamos a aplicação via `flutter run`, ela não é registrada no macOS como um visualizador de PDF válido. Por isso, a funcionalidade "Abrir com" não funciona durante o desenvolvimento.

## Solução

Para que o macOS reconheça nossa aplicação como um visualizador de PDF válido, precisamos:

1. ✅ Compilar a aplicação como arquivo `.app`
2. ✅ Instalar na pasta `/Applications`
3. ✅ Registrar no sistema usando `lsregister`

## Como Usar

### Método Automático (Recomendado)

```bash
# Execute o script de build e instalação
./build_and_install.sh
```

Este script irá:
- Limpar builds anteriores
- Compilar a aplicação para macOS
- Instalar na pasta `/Applications`
- Registrar no sistema

### Método Manual

```bash
# 1. Compilar aplicação
flutter build macos

# 2. Copiar para Applications
cp -R "build/macos/Build/Products/Release/flutterabrirdocs.app" "/Applications/"

# 3. Registrar no sistema
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/flutterabrirdocs.app
```

## Como Testar

### 1. Teste da Funcionalidade "Abrir com"

1. Encontre um arquivo PDF no Finder
2. Clique com botão direito no arquivo
3. Selecione "Abrir com" > "flutterabrirdocs"
4. A aplicação deve abrir e carregar o PDF automaticamente

### 2. Verificar Logs

1. Abra o **Console.app** (Aplicações > Utilitários > Console)
2. No campo de busca, digite: `flutterabrirdocs`
3. Teste a funcionalidade "Abrir com"
4. Verifique se os logs aparecem:
   ```
   [AppDelegate] Arquivo recebido via openFile: /caminho/para/arquivo.pdf
   [FileHandlerService] Arquivo recebido: /caminho/para/arquivo.pdf
   [HomePage] Arquivo processado com sucesso
   ```

### 3. Teste de Desenvolvimento

Durante o desenvolvimento, você pode usar o botão "Testar Recebimento" na interface da aplicação para simular o recebimento de um arquivo.

## Estrutura de Logs

### AppDelegate.swift
- `[AppDelegate] Arquivo recebido via openFile`
- `[AppDelegate] Arquivo recebido via openFiles`
- `[AppDelegate] Flutter não está pronto, armazenando arquivo`
- `[AppDelegate] Enviando arquivo para Flutter`

### FileHandlerService
- `[FileHandlerService] Arquivo recebido`
- `[FileHandlerService] Arquivo existe e é PDF`
- `[FileHandlerService] Callback não configurado, adicionando ao buffer`
- `[FileHandlerService] Processando arquivos pendentes`

### HomePage
- `[HomePage] Configurando callback do FileHandlerService`
- `[HomePage] Arquivo processado com sucesso`
- `[HomePage] Upload automático iniciado`

## Troubleshooting

### Aplicação não aparece em "Abrir com"

1. Verifique se a aplicação está em `/Applications`
2. Execute o comando de registro novamente:
   ```bash
   /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/flutterabrirdocs.app
   ```
3. Reinicie o Finder: `killall Finder`

### Logs não aparecem

1. Verifique se está usando a aplicação instalada (não `flutter run`)
2. Confirme que o Console.app está filtrando por "flutterabrirdocs"
3. Teste primeiro com o botão "Testar Recebimento"

### Arquivo não carrega automaticamente

1. Verifique os logs para identificar onde o fluxo está falhando
2. Confirme que o arquivo é um PDF válido
3. Teste com diferentes arquivos PDF

## Desenvolvimento

Para desenvolvimento normal, continue usando `flutter run`. Use a aplicação instalada apenas para testar a funcionalidade "Abrir com".

## Notas Importantes

- A aplicação instalada em `/Applications` não será atualizada automaticamente
- Execute o script `build_and_install.sh` sempre que fizer mudanças importantes
- Os logs só aparecerão quando usar a aplicação instalada, não durante `flutter run`