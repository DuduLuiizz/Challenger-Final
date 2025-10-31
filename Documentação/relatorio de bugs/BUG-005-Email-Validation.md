# Relatório de Bug - BUG-005

## Informações Básicas
- **ID do Bug:** BUG-005
- **Título:** Sistema retorna erro 500 ao invés de 400 para email inválido
- **User Story Relacionada:** US001 - Sistema de Autenticação
- **Data de Identificação:** 24/10/2025
- **Identificado por:** Teste TC03 - Cadastrar conta com endereço eletrônico inadequado
- **Prioridade:** Alta
- **Categoria:** Validação de Dados / Tratamento de Erro

## Descrição do Bug

### Situação Atual:
O sistema não valida adequadamente o formato do email antes de processar o registro, retornando erro 500 ao invés de 400.

### Bug Identificado:
Validação de email inválido gera erro interno do servidor ao invés de retornar Bad Request apropriado.

## Cenários de Teste Exploratório

### Cenário Problemático Identificado:
```json
// TC03 - Cadastrar conta com endereço eletrônico inadequado
// Base de dados vazia, enviar solicitação POST /api/auth/register com email malformado

POST /api/auth/register
{
  "name": "Beatriz",
  "email": "email-ruim", 
  "password": "senha789"
}

// ❌ Comportamento atual:
Status: 500 Internal Server Error
{
  "error": "Internal Server Error"
}

// ✅ Comportamento esperado:
Status: 400 Bad Request
{
  "success": false,
  "message": "E-mail inválido - formato incorreto"
}
```

### Comportamento Atual:
- ❌ Status: 500 Internal Server Error
- ❌ Erro interno não tratado pelo Mongoose
- ❌ Usuário não recebe orientação sobre formato
- ❌ Logs poluídos com exceções desnecessárias

### Comportamento Desejado:
- ✅ Status: 400 Bad Request
- ✅ Mensagem clara sobre formato de email
- ✅ Validação antes do processamento
- ✅ UX adequada para o usuário

## Impacto nos Negócios

### Riscos do Bug:
- **UX Ruim:** Usuário não entende o erro
- **Logs Poluídos:** Erros internos desnecessários
- **Confiabilidade:** Sistema parece instável
- **Validação Inadequada:** Dados inválidos processados até o banco

## Cenários de Teste para Validação

### Testes que Devem Falhar (400):
```json
// Email sem @:
{"name": "Beatriz", "email": "email-ruim", "password": "senha789"}

// Email sem domínio:
{"name": "João", "email": "joao@", "password": "senha789"}

// Email malformado:
{"name": "Ana", "email": "@teste.com", "password": "senha789"}

// Email com espaços:
{"name": "Pedro", "email": "pedro @teste.com", "password": "senha789"}
```

### Testes que Devem Passar (201):
```json
// Email válido:
{"name": "Carlos", "email": "carlos@teste.com", "password": "senha789"}

// Email com subdomínio:
{"name": "Maria", "email": "maria@mail.teste.com", "password": "senha789"}
```

## Evidências

### Teste Falhando:
```
Test: TC03 - Deve rejeitar registro com email inválido
Expected: 400 "Bad Request"
Received: 500 "Internal Server Error"
Result: ❌ FAILED
```