#!/bin/bash
#
# Script para configurar credenciais do Central Publisher Portal
#

set -e

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Central Portal Setup${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Criar diretório SBT
SBT_DIR="$HOME/.sbt/1.0"
mkdir -p "$SBT_DIR"

# Configurar credenciais
CREDENTIALS_FILE="$SBT_DIR/credentials.sbt"

echo -e "${BLUE}Criando arquivo de credenciais...${NC}"

cat > "$CREDENTIALS_FILE" << 'EOF'
// Credenciais para Central Publisher Portal
credentials += Credentials(
  "Sonatype Nexus Repository Manager",
  "central.sonatype.com",
  "8ikEMu",
  "zAo5mAMb8LJYgvtTwNXy0lgdHdIS8vPIF"
)
EOF

echo -e "${GREEN}${NC} Credenciais configuradas em: $CREDENTIALS_FILE\n"

# Verificar GPG
echo -e "${BLUE}Verificando configuração GPG...${NC}"

if ! command -v gpg &> /dev/null; then
    echo -e "${YELLOW} GPG não encontrado. Instalando...${NC}"
    
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        sudo apt-get update && sudo apt-get install -y gnupg
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        brew install gnupg
    fi
fi

# Verificar se já tem chave GPG
if gpg --list-secret-keys | grep -q "sec"; then
    echo -e "${GREEN}${NC} Chave GPG já configurada\n"
    gpg --list-secret-keys --keyid-format LONG
else
    echo -e "${YELLOW}  Nenhuma chave GPG encontrada${NC}"
    echo -e "\n${BLUE}Deseja criar uma chave GPG agora? (y/n)${NC}"
    read -r CREATE_KEY
    
    if [ "$CREATE_KEY" = "y" ]; then
        echo -e "\n${YELLOW}Siga as instruções:${NC}"
        echo -e "1. Escolha: (1) RSA and RSA"
        echo -e "2. Tamanho: 4096"
        echo -e "3. Validade: 0 (não expira)"
        echo -e "4. Nome: Seu nome completo"
        echo -e "5. Email: Seu email (mesmo do GitHub)\n"
        
        gpg --full-generate-key
        
        # Publicar chave
        KEY_ID=$(gpg --list-secret-keys --keyid-format LONG | grep sec | awk '{print $2}' | cut -d'/' -f2)
        echo -e "\n${BLUE}Publicando chave pública no keyserver...${NC}"
        gpg --keyserver keyserver.ubuntu.com --send-keys "$KEY_ID"
        echo -e "${GREEN}${NC} Chave publicada: $KEY_ID"
    fi
fi

# Resumo
echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}   Configuração Completa!${NC}"
echo -e "${BLUE}========================================${NC}\n"

echo -e "Arquivo criado:"
echo -e "  - ${GREEN}$CREDENTIALS_FILE${NC}\n"

echo -e "Próximos passos:"
echo -e "  1. Verifique se seu namespace está verificado:"
echo -e "     ${YELLOW}https://central.sonatype.com/${NC}"
echo -e ""
echo -e "  2. Publique sua biblioteca:"
echo -e "     ${YELLOW}./release.sh${NC}"
echo -e "     ou"
echo -e "     ${YELLOW}sbt publishSigned sonatypeBundleRelease${NC}\n"

echo -e "  3. Verifique após ~15 minutos:"
echo -e "     ${YELLOW}https://repo1.maven.org/maven2/io/github/fwrock/htc-dl_3/${NC}\n"

echo -e "Documentação completa: ${BLUE}docs/CENTRAL_PORTAL_SETUP.md${NC}\n"
