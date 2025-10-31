# 🧪 Testes de Backend - Cinema Challenge API

## 📊 Resultado dos Testes

❌ **24 testes falharam, 16 passaram (40% de sucesso)**

### 🔍 Principais Problemas Identificados

#### 1. Problema de Admin (403 Forbidden) - 23 falhas

O sistema tem um **problema real de permissões de admin**. O usuário `admin@cinema.com` não tem role `admin`, apenas role `user`, causando 403 Forbidden em todas as operações administrativas.

**Causa**: O banco de dados não possui um usuário com role `admin` configurado corretamente.

**Módulos Afetados:**
- **Movies**: 4/7 testes falharam por falta de permissão admin
- **Reservations**: 6/6 testes falharam (dependem de criar filmes/teatros)
- **Sessions**: 5/8 testes falharam (dependem de criar filmes/teatros)  
- **Theaters**: 4/7 testes falharam por falta de permissão admin
- **Users**: 4/6 testes falharam por falta de permissão admin

### ✅ Testes que Passaram (16)

- **Auth**: 6/6 ✅ (autenticação funciona corretamente)
- **Movies**: 3/7 ✅ (testes que não precisam de admin)
- **Sessions**: 3/8 ✅ (testes que não precisam de admin)
- **Theaters**: 3/7 ✅ (testes que não precisam de admin)
- **Users**: 2/6 ✅ (testes que não precisam de admin)

## 🎯 Conclusão

O sistema tem um **problema real de permissões de admin**. Para resolver seria necessário:

1. **Criar um usuário com role admin real**
2. **Ou alterar o role do usuário existente para admin**
3. **Ou ajustar as permissões do sistema**

## 🚀 Como Executar

```bash
# Executar todos os testes de backend
robot backend/

# Executar por módulo
robot backend/auth/
robot backend/movies/
robot backend/reservations/
robot backend/sessions/
robot backend/theaters/
robot backend/users/

# Executar teste específico
robot -t "TC01 Login com credenciais corretas" backend/auth/
```

## 📁 Estrutura dos Testes

```
backend/
├── auth/                   # Autenticação (6 testes)
├── movies/                 # Filmes (7 testes)
├── reservations/           # Reservas (6 testes)
├── sessions/               # Sessões (8 testes)
├── theaters/               # Teatros (7 testes)
└── users/                  # Usuários (6 testes)
```

## 🔧 Configuração

Os testes utilizam as seguintes configurações:

- **API URL**: `http://localhost:3000/api/v1`
- **Admin Email**: `admin@cinema.com`
- **Admin Password**: `admin123`

## 🗄️ Pré-requisitos do Sistema

### Bancos de Dados
O sistema utiliza **3 bancos de dados** simultaneamente:
1. **MongoDB** (porta 27017)
2. **PostgreSQL** (porta 5432)
3. **MySQL** (porta 3306)

### Docker
```bash
# Subir todos os bancos
docker-compose up -d
```

### Backend
```bash
# Instalar dependências
npm install

# Configurar .env com todos os bancos
MONGO_URL=mongodb://localhost:27017/cinema
POSTGRES_URL=postgresql://admin:admin123@localhost:5432/cinema
MYSQL_URL=mysql://admin:admin123@localhost:3306/cinema

# Iniciar servidor
npm start
```

**Nota**: Certifique-se de que o backend esteja rodando na porta 3000 e todos os 3 bancos de dados estejam rodando antes de executar os testes.