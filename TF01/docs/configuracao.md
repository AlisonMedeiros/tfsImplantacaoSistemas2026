# Documentação Técnica - Configuração do Servidor

**Autor:** Alison Medeiros - RA 6324005  
**Data:** Março/2026  
**Disciplina:** Implementação de Software - UniFAAT

## Ambiente

- **Sistema Operacional:** Ubuntu 20.04+ (Linux)
- **Servidor Web:** Nginx
- **Protocolo:** HTTP (porta 80)
- **Document Root:** `/var/www/technova`

## Instalação do Nginx

O Nginx foi instalado via gerenciador de pacotes APT:

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install nginx -y
```

Após a instalação, o serviço é habilitado para iniciar automaticamente no boot:

```bash
sudo systemctl enable nginx
sudo systemctl start nginx
```

## Configuração do Virtual Host

O Virtual Host personalizado foi criado em `/etc/nginx/sites-available/technova` com as seguintes configurações:

### Configurações principais
- **Porta:** 80 (HTTP) - IPv4 e IPv6
- **Server Name:** `localhost` e `technova.local`
- **Document Root:** `/var/www/technova`
- **Index:** `index.html`

### Logs personalizados
- **Log de acesso:** `/var/log/nginx/technova_access.log`
- **Log de erros:** `/var/log/nginx/technova_error.log`

### Página de erro 404
Configurada uma página 404 personalizada usando a diretiva `error_page`:
```
error_page 404 /404.html;
```

### Cache de arquivos estáticos
Arquivos CSS e imagens são cacheados por 7 dias para melhorar a performance:
```
location ~* \.(css|jpg|jpeg|png|gif|ico|svg)$ {
    expires 7d;
    add_header Cache-Control "public, immutable";
}
```

## Configurações de Segurança

### 1. Permissões de Arquivos
As permissões foram configuradas seguindo o princípio do menor privilégio:

- **Diretórios:** `755` (rwxr-xr-x) - O dono pode ler, escrever e acessar. Outros podem apenas ler e acessar.
- **Arquivos HTML/CSS:** `644` (rw-r--r--) - O dono pode ler e escrever. Outros podem apenas ler.
- **Proprietário:** O usuário atual (não root), configurado via `chown -R $USER:$USER`

**Por que não usar root?**
- Princípio do menor privilégio: aplicações web não devem rodar como root
- Reduz o risco de execução acidental de comandos destrutivos
- Em produção, o Nginx roda como usuário `www-data`

### 2. Bloqueio de Arquivos Ocultos
Arquivos que começam com `.` (como `.htaccess`, `.git`) são bloqueados:
```
location ~ /\. {
    deny all;
}
```
Isso impede que arquivos de configuração ou dados sensíveis sejam expostos.

### 3. Bloqueio de Extensões Sensíveis
Arquivos com extensões potencialmente perigosas são bloqueados:
- `.bak`, `.config`, `.sql`, `.log`, `.sh`, `.ini`, `.inc`, `.swp`, `.dist`

### 4. Headers de Segurança HTTP
Foram adicionados headers de segurança no Virtual Host:

- **X-Frame-Options: SAMEORIGIN** - Previne ataques de clickjacking impedindo que o site seja carregado em iframes de outros domínios
- **X-Content-Type-Options: nosniff** - Impede que o navegador tente adivinhar o tipo do conteúdo (MIME sniffing)
- **X-XSS-Protection: 1; mode=block** - Ativa o filtro de XSS do navegador

## Estrutura de Diretórios no Servidor

```
/var/www/technova/
├── index.html          # Página principal
├── sobre.html          # Página Sobre a Empresa
├── servicos.html       # Página de Serviços
├── contato.html        # Página de Contato (com formulário)
├── 404.html            # Página de erro 404 personalizada
├── css/
│   └── style.css       # Folha de estilos
└── images/
    └── logo.png        # Logo da empresa
```

## Comandos Úteis

```bash
# Verificar status do Nginx
sudo systemctl status nginx

# Reiniciar o Nginx
sudo systemctl restart nginx

# Recarregar configuração sem parar o serviço
sudo systemctl reload nginx

# Testar configuração antes de aplicar
sudo nginx -t

# Ver logs de acesso em tempo real
sudo tail -f /var/log/nginx/technova_access.log

# Ver logs de erro em tempo real
sudo tail -f /var/log/nginx/technova_error.log

# Verificar portas em uso
sudo lsof -i :80

# Ver processos do Nginx
ps aux | grep nginx
```

## Troubleshooting

### Problema: "Permission denied"
**Solução:** Verificar se o `chown` foi executado corretamente:
```bash
ls -la /var/www/technova/
sudo chown -R $USER:$USER /var/www/technova
```

### Problema: Página não carrega
**Solução:** Verificar se o Nginx está rodando e a configuração está correta:
```bash
sudo systemctl status nginx
sudo nginx -t
```

### Problema: "Address already in use"
**Solução:** Identificar e parar o processo que está usando a porta 80:
```bash
sudo lsof -i :80
sudo kill <PID>
```

### Problema: Página 404 não aparece personalizada
**Solução:** Verificar se o arquivo `404.html` existe no Document Root e se a diretiva `error_page` está configurada corretamente no Virtual Host.
