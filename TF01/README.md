# TF01 - TechNova Solutions

## Aluno
- **Nome:** Alison Medeiros
- **RA:** 6324005
- **Curso:** Análise e Desenvolvimento de Sistemas

## Empresa Fictícia
- **Nome:** TechNova Solutions
- **Ramo:** Consultoria em Tecnologia e Desenvolvimento de Software
- **Descrição:** Empresa de consultoria e desenvolvimento de tecnologia focada em ajudar pequenas e médias empresas a se modernizarem através de soluções digitais acessíveis e eficientes.

## Como Executar

### Pré-requisitos
- Ubuntu 20.04+ ou similar
- Acesso sudo

### Instalação
```bash
# Clone o repositório
git clone https://github.com/AlisonMedeiros/tfsImplantacaoSistemas2026.git
cd TF01

# Execute o script de instalação
chmod +x scripts/install.sh
sudo ./scripts/install.sh
```

### Acesso
- **Site principal:** http://localhost

**Páginas disponíveis:**
- `/` (Home)
- `/sobre.html` (Sobre a Empresa)
- `/servicos.html` (Serviços)
- `/contato.html` (Contato)

## Estrutura do Projeto

```
TF01/
├── README.md                  # Este arquivo
├── website/
│   ├── index.html             # Página principal
│   ├── sobre.html             # Página Sobre a Empresa
│   ├── servicos.html          # Página de Serviços
│   ├── contato.html           # Página de Contato (com formulário)
│   ├── 404.html               # Página de erro 404 customizada
│   ├── css/
│   │   └── style.css          # Estilos CSS responsivos
│   └── images/
│       └── logo.png           # Logo da empresa
├── nginx/
│   └── site.conf              # Configuração do Virtual Host
├── scripts/
│   └── install.sh             # Script de instalação automatizada
└── docs/
    ├── empresa.md             # Documentação da empresa fictícia
    └── configuracao.md        # Documentação técnica
```

## Configurações Aplicadas

- Nginx configurado com Virtual Host personalizado (`/etc/nginx/sites-available/technova`)
- Logs personalizados em `/var/log/nginx/technova_access.log` e `/var/log/nginx/technova_error.log`
- Permissões configuradas para o usuário atual (sem uso desnecessário de sudo)
- Página 404 customizada
- Headers de segurança HTTP (X-Frame-Options, X-Content-Type-Options, X-XSS-Protection)
- Bloqueio de acesso a arquivos ocultos e extensões sensíveis
- Cache de arquivos estáticos (CSS e imagens) por 7 dias

## Comandos Úteis

```bash
# Verificar status do Nginx
sudo systemctl status nginx

# Ver logs de acesso
sudo tail -f /var/log/nginx/technova_access.log

# Ver logs de erro
sudo tail -f /var/log/nginx/technova_error.log

# Testar configuração do Nginx
sudo nginx -t

# Reiniciar o Nginx
sudo systemctl restart nginx
```

## Tecnologias Utilizadas

- **Servidor Web:** Nginx
- **Frontend:** HTML5, CSS3
- **Sistema Operacional:** Ubuntu Linux
- **Automação:** Bash Script
