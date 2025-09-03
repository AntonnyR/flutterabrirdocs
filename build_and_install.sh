#!/bin/bash

# Script para compilar e instalar a aplicação PDF Uploader no macOS
# Este script automatiza o processo de build e registro da aplicação

echo "🔨 Iniciando build da aplicação..."

# Limpar builds anteriores
echo "🧹 Limpando builds anteriores..."
flutter clean

# Obter dependências
echo "📦 Obtendo dependências..."
flutter pub get

# Compilar para macOS
echo "🏗️ Compilando aplicação para macOS..."
flutter build macos

if [ $? -eq 0 ]; then
    echo "✅ Build concluído com sucesso!"
    
    # Remover aplicação anterior se existir
    if [ -d "/Applications/flutterabrirdocs.app" ]; then
        echo "🗑️ Removendo versão anterior..."
        rm -rf "/Applications/flutterabrirdocs.app"
    fi
    
    # Copiar nova versão para Applications
    echo "📋 Copiando aplicação para /Applications..."
    cp -R "build/macos/Build/Products/Release/flutterabrirdocs.app" "/Applications/"
    
    if [ $? -eq 0 ]; then
        echo "✅ Aplicação instalada com sucesso!"
        
        # Registrar aplicação no sistema
        echo "📝 Registrando aplicação no sistema..."
        /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/flutterabrirdocs.app
        
        if [ $? -eq 0 ]; then
            echo "✅ Aplicação registrada com sucesso!"
            echo ""
            echo "🎉 Instalação completa!"
            echo "📄 Agora você pode testar o 'Abrir com' em arquivos PDF"
            echo "🔍 Para verificar logs, abra o Console.app e procure por 'flutterabrirdocs'"
            echo ""
            echo "Para testar:"
            echo "1. Clique com botão direito em um arquivo PDF"
            echo "2. Selecione 'Abrir com' > 'flutterabrirdocs'"
            echo "3. Verifique os logs no Console.app"
        else
            echo "❌ Erro ao registrar aplicação no sistema"
            exit 1
        fi
    else
        echo "❌ Erro ao copiar aplicação para /Applications"
        exit 1
    fi
else
    echo "❌ Erro no build da aplicação"
    exit 1
fi