#!/bin/bash
#
# Script para publicação AUTOMÁTICA no Central Portal
# Upload + Validação + Release em um comando
#

set -e

echo "Publicação AUTOMÁTICA no Maven Central..."
echo ""

# Verificar credenciais
if [ ! -f "$HOME/.sbt/1.0/credentials.sbt" ]; then
    echo "Credenciais não configuradas!"
    echo "Execute primeiro: ./setup-credentials.sh"
    exit 1
fi

# Verificar GPG
if ! gpg --list-secret-keys | grep -q "sec"; then
    echo "Aviso: Nenhuma chave GPG encontrada"
    echo "A publicação pode falhar sem assinatura GPG"
    echo ""
fi

# Limpar e testar
echo "Executando testes..."
sbt clean test

# Publicar com release automático
echo ""
echo "Criando bundle assinado..."
echo "Enviando para Central Portal..."
echo "Publicando automaticamente..."
echo ""

sbt publishSigned sonatypeBundleRelease

echo ""
echo "Publicação completa e liberada para Maven Central!"
echo ""
echo "Aguarde ~15-30 minutos e verifique em:"
echo "https://repo1.maven.org/maven2/io/github/fwrock/htc-dl_3/0.1.0/"
echo ""
echo "Scaladex será atualizado automaticamente em 2-24h:"
echo "https://index.scala-lang.org/fwrock/htc-dl"
