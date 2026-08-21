#!/bin/bash
#
# Publicação usando bundle ZIP manual e API REST do Central Portal
# Este método funciona 100% com o novo portal
#

set -e

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Publicação via Bundle ZIP${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Verificar credenciais
USERNAME="8ikEMu"
PASSWORD="zAo5mAMb8LJYgvtTwNXy0lgdHdIS8vPIF"
AUTH_TOKEN=$(printf "%s:%s" "$USERNAME" "$PASSWORD" | base64)

# 1. Limpar e criar bundle
echo -e "${BLUE}📦 Criando bundle assinado...${NC}"
sbt clean publishSigned

# 2. Criar estrutura de diretórios Maven
STAGING_DIR="target/sonatype-staging/0.1.0/io/github/fwrock/htc-dl_3/0.1.0"
BUNDLE_DIR="target/central-bundle"
VERSION="0.1.0"

if [ ! -d "$STAGING_DIR" ]; then
    echo -e "${RED} Diretório de staging não encontrado!${NC}"
    echo "Execute primeiro: sbt publishSigned"
    exit 1
fi

echo -e "${BLUE} Preparando bundle...${NC}"
rm -rf "$BUNDLE_DIR"
mkdir -p "$BUNDLE_DIR"

# 3. Copiar arquivos para estrutura Maven
cd target/sonatype-staging/0.1.0
zip -r ../../central-bundle/htc-dl-0.1.0.zip *
cd ../../..

BUNDLE_FILE="target/central-bundle/htc-dl-0.1.0.zip"

if [ ! -f "$BUNDLE_FILE" ]; then
    echo -e "${RED} Bundle não criado!${NC}"
    exit 1
fi

echo -e "${GREEN}${NC} Bundle criado: $BUNDLE_FILE"
echo -e "${BLUE}📊 Tamanho: $(du -h $BUNDLE_FILE | cut -f1)${NC}\n"

# 4. Upload para Central Portal
echo -e "${BLUE}Enviando bundle para Central Portal...${NC}"

RESPONSE=$(curl -s -w "\n%{http_code}" \
  --request POST \
  --header "Authorization: Bearer $AUTH_TOKEN" \
  --form bundle=@"$BUNDLE_FILE" \
  --form publishingType=AUTOMATIC \
  "https://central.sonatype.com/api/v1/publisher/upload?name=htc-dl-$VERSION&publishingType=AUTOMATIC")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | head -n-1)

if [ "$HTTP_CODE" -eq 201 ]; then
    DEPLOYMENT_ID=$(echo "$BODY" | tr -d '\n')
    echo -e "${GREEN}Upload bem-sucedido!${NC}"
    echo -e "${GREEN}Deployment ID: $DEPLOYMENT_ID${NC}\n"
    
    # 5. Verificar status
    echo -e "${BLUE}⏳ Aguardando validação...${NC}"
    sleep 5
    
    for i in {1..30}; do
        STATUS_RESPONSE=$(curl -s \
          --header "Authorization: Bearer $AUTH_TOKEN" \
          "https://central.sonatype.com/api/v1/publisher/status?id=$DEPLOYMENT_ID")
        
        STATE=$(echo "$STATUS_RESPONSE" | grep -o '"deploymentState":"[^"]*"' | cut -d'"' -f4)
        
        echo -e "${BLUE}Status: $STATE${NC}"
        
        if [ "$STATE" = "PUBLISHED" ]; then
            echo -e "\n${GREEN}Publicação completa!${NC}"
            echo -e "${GREEN}Biblioteca disponível no Maven Central em ~15-30 minutos${NC}\n"
            echo -e "Verificar em:"
            echo -e "  https://repo1.maven.org/maven2/io/github/fwrock/htc-dl_3/$VERSION/"
            echo -e "\nScaladex será atualizado automaticamente em 2-24h:"
            echo -e "  https://index.scala-lang.org/fwrock/htc-dl"
            exit 0
        elif [ "$STATE" = "FAILED" ]; then
            echo -e "\n${RED} Falha na validação!${NC}"
            echo -e "Detalhes: $STATUS_RESPONSE"
            echo -e "\nAcesse: https://central.sonatype.com/publishing/deployments"
            exit 1
        elif [ "$STATE" = "VALIDATING" ] || [ "$STATE" = "PUBLISHING" ]; then
            echo -e "${YELLOW}⏳ Aguardando... (${i}/30)${NC}"
            sleep 10
        else
            echo -e "${YELLOW}Status desconhecido: $STATE${NC}"
            sleep 10
        fi
    done
    
    echo -e "\n${YELLOW} Timeout aguardando validação${NC}"
    echo -e "Acesse o portal para verificar:"
    echo -e "  https://central.sonatype.com/publishing/deployments"
    
else
    echo -e "${RED} Erro no upload!${NC}"
    echo -e "${RED}HTTP Code: $HTTP_CODE${NC}"
    echo -e "${RED}Response: $BODY${NC}"
    echo -e "\nVerifique:"
    echo -e "1. Suas credenciais estão corretas"
    echo -e "2. O namespace io.github.fwrock está verificado"
    echo -e "3. Acesse: https://central.sonatype.com/"
    exit 1
fi
