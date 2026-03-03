#!/bin/bash
# =============================================================
# Script de Instalação - TechNova Solutions
# Autor: Alison Medeiros - RA 6324005
# Curso: ADS - UniFAAT
# Descrição: Instala e configura o Nginx com o site da TechNova
# =============================================================

set -e  # Para o script em caso de erro

# Cores para output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # Sem cor

# Variáveis de configuração
SITE_NAME="technova"
SITE_DIR="/var/www/${SITE_NAME}"
NGINX_CONF="/etc/nginx/sites-available/${SITE_NAME}"
NGINX_ENABLED="/etc/nginx/sites-enabled/${SITE_NAME}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Função para exibir mensagens
msg_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

msg_warn() {
    echo -e "${YELLOW}[AVISO]${NC} $1"
}

msg_error() {
    echo -e "${RED}[ERRO]${NC} $1"
}

# Verificação de privilégios
if [ "$EUID" -ne 0 ]; then
    msg_error "Este script precisa ser executado como root (use sudo)."
    echo "Uso: sudo ./install.sh"
    exit 1
fi

echo "============================================="
echo "  Instalação - TechNova Solutions"
echo "  Autor: Alison Medeiros - RA 6324005"
echo "============================================="
echo ""

# Passo 1: Atualizar repositórios
msg_info "Atualizando repositórios do sistema..."
apt update -y
apt upgrade -y

# Passo 2: Instalar Nginx
msg_info "Instalando o Nginx..."
apt install nginx -y

# Passo 3: Criar diretório do site
msg_info "Criando diretório do site em ${SITE_DIR}..."
mkdir -p ${SITE_DIR}/css
mkdir -p ${SITE_DIR}/images

# Passo 4: Copiar arquivos do site
msg_info "Copiando arquivos do site..."
cp ${PROJECT_DIR}/website/*.html ${SITE_DIR}/
cp ${PROJECT_DIR}/website/css/*.css ${SITE_DIR}/css/

# Copia imagens se existirem
if ls ${PROJECT_DIR}/website/images/* 1> /dev/null 2>&1; then
    cp ${PROJECT_DIR}/website/images/* ${SITE_DIR}/images/
fi

# Passo 5: Configurar permissões corretas
msg_info "Configurando permissões..."
# O proprietário é o usuário que chamou sudo (não root)
REAL_USER=${SUDO_USER:-$USER}
chown -R ${REAL_USER}:${REAL_USER} ${SITE_DIR}
chmod -R 755 ${SITE_DIR}
# Arquivos HTML e CSS com permissão 644 (leitura para todos, escrita só para dono)
find ${SITE_DIR} -type f -name "*.html" -exec chmod 644 {} \;
find ${SITE_DIR} -type f -name "*.css" -exec chmod 644 {} \;

# Passo 6: Configurar Virtual Host
msg_info "Configurando Virtual Host do Nginx..."
cp ${PROJECT_DIR}/nginx/site.conf ${NGINX_CONF}

# Desabilitar site padrão do Nginx
if [ -L /etc/nginx/sites-enabled/default ]; then
    rm /etc/nginx/sites-enabled/default
    msg_info "Site padrão do Nginx desabilitado."
fi

# Criar link simbólico para habilitar o site
if [ -L ${NGINX_ENABLED} ]; then
    rm ${NGINX_ENABLED}
fi
ln -s ${NGINX_CONF} ${NGINX_ENABLED}

# Passo 7: Testar configuração do Nginx
msg_info "Testando configuração do Nginx..."
nginx -t

if [ $? -ne 0 ]; then
    msg_error "Erro na configuração do Nginx! Verifique o arquivo site.conf."
    exit 1
fi

# Passo 8: Reiniciar e habilitar Nginx
msg_info "Reiniciando o Nginx..."
systemctl restart nginx
systemctl enable nginx

# Passo 9: Verificação final
msg_info "Verificando status do Nginx..."
systemctl is-active --quiet nginx && msg_info "Nginx está rodando!" || msg_error "Nginx não está rodando!"

echo ""
echo "============================================="
echo "  Instalação concluída com sucesso!"
echo "============================================="
echo ""
echo "  Acesse o site em: http://localhost"
echo ""
echo "  Páginas disponíveis:"
echo "    - Home:     http://localhost"
echo "    - Sobre:    http://localhost/sobre.html"
echo "    - Serviços: http://localhost/servicos.html"
echo "    - Contato:  http://localhost/contato.html"
echo ""
echo "  Logs:"
echo "    - Acesso: /var/log/nginx/technova_access.log"
echo "    - Erros:  /var/log/nginx/technova_error.log"
echo ""
echo "  Comandos úteis:"
echo "    - Status:    sudo systemctl status nginx"
echo "    - Reiniciar: sudo systemctl restart nginx"
echo "    - Logs:      sudo tail -f /var/log/nginx/technova_error.log"
echo ""
