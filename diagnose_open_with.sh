#!/bin/bash

# Script de Diagnóstico para "Abrir com" no macOS
# Este script verifica se a aplicação Flutter está configurada corretamente
# para receber arquivos através do "Abrir com"

echo "=== DIAGNÓSTICO: Funcionalidade 'Abrir com' ==="
echo "Data: $(date)"
echo

# 1. Verificar se a aplicação está instalada
echo "1. Verificando instalação da aplicação..."
APP_PATH="/Applications/flutterabrirdocs.app"
if [ -d "$APP_PATH" ]; then
    echo "✓ Aplicação encontrada em: $APP_PATH"
    echo "  Tamanho: $(du -sh "$APP_PATH" | cut -f1)"
    echo "  Modificado: $(stat -f "%Sm" "$APP_PATH")"
else
    echo "✗ Aplicação NÃO encontrada em: $APP_PATH"
    echo "  Verifique se a aplicação foi compilada e instalada corretamente"
    exit 1
fi
echo

# 2. Verificar Info.plist
echo "2. Verificando configuração do Info.plist..."
INFO_PLIST="$APP_PATH/Contents/Info.plist"
if [ -f "$INFO_PLIST" ]; then
    echo "✓ Info.plist encontrado"
    
    # Verificar CFBundleIdentifier
    BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$INFO_PLIST" 2>/dev/null)
    echo "  Bundle ID: $BUNDLE_ID"
    
    # Verificar CFBundleDocumentTypes
    if plutil -extract CFBundleDocumentTypes raw "$INFO_PLIST" >/dev/null 2>&1; then
        echo "✓ CFBundleDocumentTypes configurado"
        echo "  Tipos de documento registrados:"
        plutil -extract CFBundleDocumentTypes xml1 "$INFO_PLIST" | grep -A 5 -B 5 "com.adobe.pdf\|pdf"
    else
        echo "✗ CFBundleDocumentTypes NÃO encontrado"
    fi
else
    echo "✗ Info.plist NÃO encontrado"
fi
echo

# 3. Verificar registro no LaunchServices
echo "3. Verificando registro no LaunchServices..."
echo "  Procurando registros da aplicação..."
REGISTROS=$(lsregister -dump | grep -i "flutterabrirdocs" | wc -l)
echo "  Encontrados $REGISTROS registros"

if [ "$REGISTROS" -gt 0 ]; then
    echo "  Detalhes dos registros:"
    lsregister -dump | grep -A 10 -B 2 "flutterabrirdocs"
    echo
    
    # Verificar flags problemáticas
    if lsregister -dump | grep -A 5 "flutterabrirdocs" | grep -q "launch-disabled"; then
        echo "⚠️  AVISO: Aplicação tem flag 'launch-disabled'"
        echo "   Isso pode impedir o funcionamento correto"
    fi
else
    echo "✗