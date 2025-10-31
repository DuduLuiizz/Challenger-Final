# Relatório de Bug - BUG-007

## Informações Básicas
- **ID do Bug:** BUG-007
- **Título:** Validação de ObjectId retorna 404 ao invés de 400
- **User Story Relacionada:** US005 - Sistema de Sessões
- **Data de Identificação:** 24/10/2025
- **Identificado por:** Teste Exploratório - API
- **Prioridade:** Média
- **Categoria:** Validação de Dados / HTTP Status

## Descrição do Bug

### Situação Atual:
Quando IDs inválidos (não-ObjectId) são fornecidos nas rotas de sessões, o sistema retorna erro 404 ao invés de 400.

### Bug Identificado:
Validação de ObjectId inadequada mascara erros de validação e dificulta debug.

## Cenários de Teste Exploratório

### Cenário Problemático Identificado:
```json
// Buscar sessão com ID inválido:
GET /api/sessions/invalid-id

// ❌ Comportamento atual:
Status: 404 Not Found
{
  "message": "Sessão não encontrada"
}

// ✅ Comportamento esperado:
Status: 400 Bad Request
{
  "success": false,
  "message": "ID inválido - formato incorreto"
}

// Casos similares:
PUT /api/sessions/abc123
DELETE /api/sessions/invalid-format
POST /api/sessions/xyz789/reset-seats
```

### Comportamento Atual:
- ❌ IDs inválidos retornam 404 Not Found
- ❌ Não há diferenciação entre ID mal formatado e ID não encontrado
- ❌ Mensagens de erro confusas
- ❌ Dificulta identificação do tipo de erro

### Comportamento Desejado:
- ✅ IDs inválidos retornam 400 Bad Request
- ✅ IDs válidos mas não encontrados retornam 404 Not Found
- ✅ Mensagem clara sobre formato inválido do ID
- ✅ Facilita debug e identificação de problemas

## Impacto nos Negócios

### Riscos do Bug:
- **UX Ruim:** Mensagens de erro confusas para desenvolvedores
- **Debug Difícil:** Não identifica causa real do erro
- **API Inconsistente:** Violação das boas práticas HTTP
- **Manutenção:** Dificulta identificação de problemas

## Cenários de Teste para Validação

### Testes que Devem Retornar 400:
```json
// IDs com formato inválido:
GET /api/sessions/invalid-id
GET /api/sessions/abc123
GET /api/sessions/12345
PUT /api/sessions/xyz789
DELETE /api/sessions/invalid-format
```

### Testes que Devem Retornar 404:
```json
// IDs válidos mas não encontrados:
GET /api/sessions/507f1f77bcf86cd799439011
PUT /api/sessions/507f1f77bcf86cd799439012
DELETE /api/sessions/507f1f77bcf86cd799439013
```

## Casos de Teste Afetados

### Operações Impactadas:
- Buscar sessão com ID inválido
- Atualizar sessão com ID mal formatado
- Deletar sessão com ID não-ObjectId
- Reset de assentos com ID inválido

## Evidências

### Teste Falhando:
```
// Teste esperava:
.expect(400); // Bad Request para ID inválido

// Sistema retornou:
404 "Not Found" // Para rota /api/sessions/invalid-id
```