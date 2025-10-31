# Relatório de Bug - BUG-006

## Informações Básicas
- **ID do Bug:** BUG-006
- **Título:** Ausência de endpoint para usuários consultarem próprias reservas
- **User Story Relacionada:** US006 - Sistema de Reservas
- **Data de Identificação:** 24/10/2025
- **Identificado por:** Teste Exploratório - API
- **Prioridade:** Média
- **Categoria:** Funcionalidade Ausente / Usabilidade

## Descrição do Bug

### Situação Atual:
Usuários comuns não conseguem acessar GET /api/v1/reservations (retorna 403), mas não existe endpoint alternativo para consultarem suas próprias reservas.

### Bug Identificado:
Ausência do endpoint GET /api/v1/reservations/me para que usuários consultem apenas suas reservas.

## Cenários de Teste Exploratório

### Cenário Problemático Identificado:
```json
// Usuário comum tenta acessar todas as reservas:
GET /api/v1/reservations
Authorization: Bearer <user_token>

// ❌ Resposta atual:
Status: 403 Forbidden
{
  "success": false,
  "message": "Acesso negado"
}

// Usuário tenta acessar suas próprias reservas:
GET /api/v1/reservations/me
Authorization: Bearer <user_token>

// ❌ Resposta atual:
Status: 404 Not Found
{
  "message": "Endpoint não encontrado"
}
```

### Comportamento Atual:
- ❌ GET /api/reservations retorna 403 para usuários
- ❌ GET /api/reservations/me não existe
- ❌ Usuários não conseguem ver suas reservas
- ❌ Funcionalidade básica ausente

### Comportamento Desejado:
```json
// Endpoint esperado:
GET /api/v1/reservations/me
Authorization: Bearer <user_token>

// ✅ Resposta esperada:
Status: 200 OK
{
  "success": true,
  "data": [
    {
      "_id": "reservation_id",
      "session": {
        "movie": {
          "title": "Filme Exemplo"
        },
        "theater": {
          "name": "Sala 1"
        },
        "datetime": "2025-01-01T20:00:00Z"
      },
      "seats": [{"row": "A", "number": 1}],
      "total_price": 25.0,
      "status": "confirmed"
    }
  ]
}
```

## Impacto nos Negócios

### Riscos do Bug:
- **Usabilidade:** Usuários não conseguem ver suas reservas
- **Funcionalidade:** Sistema incompleto para usuários finais
- **Experiência:** Frustração por não acessar dados próprios
- **Arquitetura:** Inconsistência com padrões REST

## Cenários de Teste para Validação

### Testes que Devem Funcionar:
```json
// Usuário com reservas:
GET /api/v1/reservations/me
// Esperado: 200 OK com lista de reservas

// Usuário sem reservas:
GET /api/v1/reservations/me
// Esperado: 200 OK com array vazio

// Usuário não autenticado:
GET /api/v1/reservations/me
// Esperado: 401 Unauthorized
```

## Funcionalidades Esperadas

### Endpoint Necessário:
- **Filtro Automático:** Mostrar apenas reservas do usuário logado
- **Paginação:** Suporte a page/limit query parameters
- **População:** Incluir dados da session, movie e theater
- **Ordenação:** Por data de criação (mais recentes primeiro)
- **Formato Padrão:** Seguir estrutura de resposta da API