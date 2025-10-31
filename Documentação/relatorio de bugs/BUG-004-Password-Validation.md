# Relatório de Bug - BUG-004

## Informações Básicas
- **ID do Bug:** BUG-004
- **Título:** Sistema retorna erro 500 ao invés de 400 para senha muito curta
- **User Story Relacionada:** US002 - Sistema de Autenticação
- **Data de Identificação:** 24/10/2025
- **Identificado por:** Teste TC04 -  Cadastrar conta com senha insuficiente
- **Prioridade:** Alta


## Descrição do Bug

### Situação Atual:
O sistema não valida adequadamente o comprimento mínimo da senha antes de processar o registro, retornando erro 500 ao invés de 400.

### Bug Identificado:
Validação de senha curta gera erro interno do servidor ao invés de retornar Bad Request apropriado.

## Cenários de Teste Exploratório

### Cenário Problemático Identificado:
```json
// TC04 - Cadastrar conta com senha insuficiente
// Base de dados vazia, enviar solicitação POST /api/auth/register com senha menor que 6 caracteres

POST /api/auth/register
{
  "name": "Rafael",
  "email": "rafael@teste.com", 
  "password": "abc"
}

// ❌ Comportamento atual:
Status: 500 Internal Server Error

// ✅ Comportamento esperado:
Status: 400 Bad Request
{
  "success": false,
  "message": "Senha inadequada - deve ter pelo menos 6 caracteres"
}
```

### Comportamento Atual:
- ❌ Status: 500 Internal Server Error
- ❌ Erro interno não tratado
- ❌ Usuário não recebe orientação sobre requisitos
- ❌ Logs desnecessários de exceção

### Comportamento Desejado:
- ✅ Status: 400 Bad Request
- ✅ Mensagem clara sobre requisito de senha
- ✅ Validação antes do processamento
- ✅ UX adequada para o usuário

## Impacto nos Negócios

### Riscos do Bug:
- **Segurança:** Senhas fracas processadas até o banco de dados
- **UX Ruim:** Usuário não entende o erro
- **Logs Poluídos:** Erros internos desnecessários
- **Confiabilidade:** Sistema parece instável

## Cenários de Teste para Validação

### Testes que Devem Falhar (400):
```json
// TC04 - Senha com 3 caracteres:
{"name": "Rafael", "email": "rafael@teste.com", "password": "abc"}

// Variações:
{"name": "Ana", "email": "ana@teste.com", "password": "12"}
{"name": "Pedro", "email": "pedro@teste.com", "password": "abcde"}
```

### Testes que Devem Passar (201):
```json
// Senha com 6 caracteres (mínimo):
{"name": "Carlos", "email": "carlos@teste.com", "password": "senha789"}
```

## Evidências

### Teste Falhando:
```
Test: TC04 - Deve rejeitar registro com senha muito curta
File: tests/integration/authRoutes.test.js:115
Expected: 400 "Bad Request"
Received: 500 "Internal Server Error"
Result: ❌ FAILED
```

### Dados de Teste:
```json
{
  "name": "Rafael",
  "email": "rafael@teste.com",
  "password": "abc"
}
```

## Estimativa de Correção
- **Validação:** 1 hora
- **Testes:** 30 minutos
- **Total:** 1.5 horas

## Status: Aberto - Correção Necessária
**Próximos Passos:** Implementar validação de senha antes do processamento
**Responsável:** Equipe de Backend