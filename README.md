# 🎬 Cinema Challenge - Testes Automatizados

Este projeto contém uma suíte completa de testes automatizados para o sistema de cinema, cobrindo tanto a API (backend) quanto a interface web (frontend) da aplicação.

## 📋 Sobre o Projeto

O Cinema Challenge é um sistema completo de gerenciamento de cinema que permite:
- **Autenticação** de usuários e administradores
- **Gerenciamento de filmes** (cadastro, listagem, filtros)
- **Controle de teatros** e salas de cinema
- **Agendamento de sessões** de filmes
- **Sistema de reservas** com seleção de assentos
- **Processamento de pagamentos** para ingressos

### 🧪 Cobertura de Testes

Os testes estão organizados em duas categorias principais:

#### **Backend (API)**
- ✅ Autenticação (login, registro, validações)
- ✅ Filmes (CRUD, filtros, validações)
- ✅ Teatros (criação, atualização, duplicatas)
- ✅ Sessões (agendamento, preços, disponibilidade)
- ✅ Reservas (criação, cancelamento, validações)
- ✅ Usuários (perfis, permissões)

#### **Frontend (Interface Web)**
- ✅ Fluxo de autenticação completo
- ✅ Navegação e listagem de filmes
- ✅ Filtros por categoria
- ✅ Seleção de sessões e assentos
- ✅ Processo de reserva e pagamento
- ✅ Validações de interface

## 🚀 Como Configurar o Ambiente

### Pré-requisitos

Antes de executar os testes, certifique-se de ter instalado:

1. **Python 3.8+** - [Download aqui](https://python.org)
2. **Node.js 16+** - [Download aqui](https://nodejs.org)
3. **Google Chrome** - Para os testes de interface

### Passo 1: Configurar os Bancos de Dados

O sistema utiliza **3 bancos de dados** simultaneamente:

```bash
# Subir todos os bancos com Docker
docker run -d -p 27017:27017 --name cinema-mongo mongo:latest
docker run -d -p 5432:5432 --name cinema-postgres \
  -e POSTGRES_DB=cinema \
  -e POSTGRES_USER=admin \
  -e POSTGRES_PASSWORD=admin123 \
  postgres:latest
docker run -d -p 3306:3306 --name cinema-mysql \
  -e MYSQL_DATABASE=cinema \
  -e MYSQL_USER=admin \
  -e MYSQL_PASSWORD=admin123 \
  -e MYSQL_ROOT_PASSWORD=root123 \
  mysql:latest
```

### Passo 2: Configurar o Backend

```bash
# Navegar para a pasta do backend
cd cinema-challenge-back-main/cinema-challenge-back-main

# Instalar dependências
npm install

# Configurar arquivo .env com todos os bancos
MONGO_URL=mongodb://localhost:27017/cinema
POSTGRES_URL=postgresql://admin:admin123@localhost:5432/cinema
MYSQL_URL=mysql://admin:admin123@localhost:3306/cinema

# Iniciar o servidor backend
npm start
```

O backend estará rodando em: `http://localhost:3000`

### Passo 3: Configurar o Frontend

```bash
# Navegar para a pasta do frontend
cd cinema-challenge-front-main/cinema-challenge-front-main

# Instalar dependências
npm install

# Iniciar o servidor frontend
npm start
```

O frontend estará rodando em: `http://localhost:3000`

**Nota:** Frontend e backend estão configurados para a mesma porta. Execute apenas um por vez ou configure portas diferentes.

### Passo 4: Configurar os Testes

```bash
# Navegar para a pasta de testes
cd robot-tests

# Instalar dependências Python
pip install -r requirements.txt
```

## 🐳 Docker Compose (Recomendado)

Para facilitar a configuração, use Docker Compose para subir todos os bancos:

```yaml
# docker-compose.yml
version: '3.8'
services:
  mongodb:
    image: mongo:latest
    ports:
      - "27017:27017"
    environment:
      MONGO_INITDB_DATABASE: cinema
  
  postgres:
    image: postgres:latest
    ports:
      - "5432:5432"
    environment:
      POSTGRES_DB: cinema
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: admin123
  
  mysql:
    image: mysql:latest
    ports:
      - "3306:3306"
    environment:
      MYSQL_DATABASE: cinema
      MYSQL_USER: admin
      MYSQL_PASSWORD: admin123
      MYSQL_ROOT_PASSWORD: root123
```

```bash
# Subir todos os bancos
docker-compose up -d
```

## 🎯 Como Executar os Testes

### Executar Todos os Testes

```bash
# Na pasta robot-tests
robot .
```

### Executar Testes por Categoria

#### Testes de Backend (API)
```bash
# Todos os testes de backend
robot backend/

# Testes específicos por módulo
robot backend/auth/
robot backend/movies/
robot backend/reservations/
robot backend/sessions/
robot backend/theaters/
robot backend/users/
```

#### Testes de Frontend (Interface)
```bash
# Todos os testes de frontend
robot frontend/

# Testes específicos por módulo
robot frontend/auth/
robot frontend/movies/
robot frontend/reservations/
robot frontend/sessions/
robot frontend/theaters/
robot frontend/users/
```

### Executar Testes Específicos

```bash
# Por tag
robot --include auth .
robot --include movies .
robot --include reservations .

# Teste específico
robot -t "TC01 Cadastrar conta com informações corretas" frontend/auth/
```

### Executar com Diferentes Navegadores

```bash
# Chrome (padrão)
robot frontend/

# Firefox
robot --variable BROWSER:firefox frontend/

# Headless (sem interface gráfica)
robot --variable BROWSER:headlesschrome frontend/
```

## 📊 Relatórios de Teste

Após a execução, os seguintes arquivos são gerados:

- **`report.html`** - Relatório visual completo dos testes
- **`log.html`** - Log detalhado da execução
- **`output.xml`** - Dados em formato XML para integração

Abra o arquivo `report.html` no navegador para ver os resultados de forma visual e interativa.

## 🔧 Configurações Importantes

### Variáveis de Ambiente

As principais configurações estão no arquivo `resources/variables.robot`:

```robot
# URLs dos serviços
${API_URL}             http://localhost:3000/api
${FRONTEND_URL}        http://localhost:3002

# Credenciais de teste
${ADMIN_EMAIL}         admin@cinema.com
${ADMIN_PASSWORD}      admin123
${CARLOS_EMAIL}        carlos@teste.com
${CARLOS_PASSWORD}     senha789
```

### Timeouts e Configurações

Os testes estão configurados com timeouts apropriados para diferentes cenários:
- **Carregamento de páginas**: 10 segundos
- **Elementos de interface**: 5 segundos
- **Requisições de API**: 3 segundos

## 🐛 Solução de Problemas

### Problemas Comuns

**1. Erro "Connection refused"**
- Verifique se o backend e frontend estão rodando
- Confirme a porta 3000 (API/Frontend)
- Verifique se o banco de dados está rodando

**2. Erro de banco de dados**
- Verifique se o banco escolhido está rodando
- Confirme as credenciais no arquivo .env
- Teste a conexão: `telnet localhost 27017` (MongoDB)

**3. Testes de interface falhando**
- Verifique se o Chrome está instalado
- Tente executar com `--variable BROWSER:headlesschrome`
- Verifique se apenas um serviço (backend ou frontend) está rodando na porta 3000

**4. Elementos não encontrados**
- Os seletores podem ter mudado na interface
- Verifique se a aplicação carregou completamente

**5. Problemas de dependências**
```bash
# Reinstalar dependências Python
pip uninstall robotframework robotframework-seleniumlibrary
pip install -r requirements.txt

# Atualizar ChromeDriver
pip install --upgrade selenium
```

**6. Problemas com Docker**
```bash
# Verificar containers rodando
docker ps

# Logs do container
docker logs cinema-mongo  # ou cinema-postgres, cinema-mysql

# Reiniciar container
docker restart cinema-mongo
```

### Logs e Debug

Para mais informações de debug:

```bash
# Executar com log detalhado
robot --loglevel DEBUG .

# Capturar screenshots em falhas
robot --variable CAPTURE_SCREENSHOTS:true .
```

## 📁 Estrutura do Projeto

```
Desafio Final/
├── cinema-challenge-back-main/     # Backend da aplicação
├── cinema-challenge-front-main/    # Frontend da aplicação
├── Documentação/                   # Documentação do projeto
│   ├── Mapas mentais/             # Mapas mentais das APIs
│   ├── Planos de Testes/          # Planos de teste em PDF
│   │   ├── Plano de Teste01 - API de Autenticação do Cinema App.pdf
│   │   ├── Plano de Teste02 - API de Filmes do Cinema App.pdf
│   │   ├── Plano de Teste03 - API de Reservas do Cinema App.pdf
│   │   ├── Plano de Teste04 - API de Sessões do Cinema App.pdf
│   │   ├── Plano de Teste05 - API de Teatros do Cinema App.pdf
│   │   └── Plano de Teste06 - API de Usuários do Cinema App.pdf
│   ├── melhorias/                 # Relatórios de melhorias
│   │   ├── MELHORIA-001-Nome-Validation.md
│   │   └── MELHORIA-002-Admin-Access.md
│   └── relatorio de bugs/         # Relatórios de bugs
│       ├── BUG-001-Admin-Access.md
│       ├── BUG-002-Nome-Validation.md
│       ├── BUG-003-Password-Change.md
│       ├── BUG-004-Password-Validation.md
│       ├── BUG-005-Email-Validation.md
│       ├── BUG-006-Reservations-Me.md
│       └── BUG-007-ObjectId-Validation.md
├── Postman/                       # Coleção Postman para testes
│   └── API Postmam Cinema.postman_collection.json
├── robot-tests/                   # Testes automatizados
│   ├── backend/                   # Testes de API
│   │   ├── auth/                 # Autenticação
│   │   ├── movies/               # Filmes
│   │   ├── reservations/         # Reservas
│   │   ├── sessions/             # Sessões
│   │   ├── theaters/             # Teatros
│   │   └── users/                # Usuários
│   ├── frontend/                 # Testes de Interface
│   │   └── cinema_frontend_tests.robot
│   ├── resources/                # Recursos compartilhados
│   │   ├── common.robot          # Keywords comuns
│   │   └── variables.robot       # Variáveis globais
│   └── requirements.txt          # Dependências Python
└── README.md                     # Este arquivo
```

## 🤝 Contribuindo

Para adicionar novos testes:

1. **Backend**: Crie arquivos `.robot` na pasta `backend/[módulo]/`
2. **Frontend**: Crie arquivos `.robot` na pasta `frontend/[módulo]/`
3. **Variáveis**: Adicione novas variáveis em `resources/variables.robot`
4. **Keywords**: Adicione funções reutilizáveis em `resources/common.robot`

## 📄 Documentação Adicional

### Relatórios de Bugs
O projeto inclui relatórios detalhados de bugs identificados durante os testes:
- **BUG-001:** Administrador sem acesso diferenciado no frontend
- **BUG-002:** Sistema aceita nomes inadequados no cadastro
- **BUG-003:** Erro 500 ao trocar senha com bcryptjs
- **BUG-004:** Validação de senha curta retorna erro interno
- **BUG-005:** Validação de email inválido retorna erro interno
- **BUG-006:** Ausência de endpoint para usuários consultarem próprias reservas
- **BUG-007:** Validação de ObjectId retorna 404 ao invés de 400

### Relatórios de Melhorias
- **MELHORIA-001:** Implementar validação rigorosa para campo NOME
- **MELHORIA-002:** Implementar sistema de acesso administrativo no frontend

### Mapas Mentais
Disponíveis mapas mentais para todas as APIs:
- API de Autenticação
- API de Filmes
- API de Reservas
- API de Sessões
- API de Teatros
- API de Usuários

### Planos de Teste
Planos de teste detalhados em PDF para cada módulo do sistema:
- **Plano 01:** API de Autenticação do Cinema App
- **Plano 02:** API de Filmes do Cinema App
- **Plano 03:** API de Reservas do Cinema App
- **Plano 04:** API de Sessões do Cinema App
- **Plano 05:** API de Teatros do Cinema App
- **Plano 06:** API de Usuários do Cinema App

## 👥 Créditos

Este trabalho foi desenvolvido com a ajuda do **Caio Alencar** da squad **String Testers**.

## 📞 Suporte

Em caso de dúvidas ou problemas:
- Verifique os logs em `log.html`
- Consulte a documentação do [Robot Framework](https://robotframework.org)
- Revise as configurações em `resources/variables.robot`