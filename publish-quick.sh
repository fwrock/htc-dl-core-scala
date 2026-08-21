#!/bin/bash
#
# Script rápido para publicar no Central Portal
#

set -e

echo "Publicando htc-dl no Maven Central..."
echo ""

# Verificar se credenciais estão configuradas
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

# Publicar
echo ""
echo "Criando bundle de publicação..."
sbt publishSigned

echo ""
echo "Enviando para Central Portal..."
sbt sonatypeCentralUpload

echo ""
echo "Publicação completa!"
echo ""
echo "O bundle foi enviado para validação no Central Portal"
echo ""
echo "Próximos passos:"
echo "1. Acesse: https://central.sonatype.com/publishing/deployments"
echo "2. Aguarde validação (alguns minutos)"
echo "3. Clique em 'Publish' para liberar para o Maven Central"
echo ""
echo "Deployment ID será exibido acima para acompanhamento"
