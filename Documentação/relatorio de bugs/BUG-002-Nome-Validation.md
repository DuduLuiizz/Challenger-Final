# Relatório de Bug - BUG-002

## Informações Básicas
- **ID do Bug:** BUG-002
- **Título:** Sistema aceita nomes inadequados no cadastro de usuários
- **User Story Relacionada:** US001 - Sistema de Autenticação
- **Data de Identificação:** 24/10/2025
- **Identificado por:** Teste Exploratório - Postman
- **Prioridade:** Média
- **Categoria:** Validação de Dados / Qualidade

## Descrição do Bug

### Situação Atual:
O sistema permite criar contas com nomes muito curtos ou com caracteres inadequados, comprometendo a qualidade dos dados.

### Bug Identificado:
Validação insuficiente do campo NOME permite dados inconsistentes no banco de dados.

## Cenários de Teste Exploratório

### Cenários Problemáticos Identificados:
```json
// ❌ Aceita atualmente, mas deveria ser rejeitado:

// Nome com 1 caractere:
POST /api/auth/register
{
  "name": "A",
  "email": "a@test.com", 
  "password": "123456"
}
// Resposta: 201 Created ❌

// Nome com 2 caracteres:
{
  "name": "Jo",
  "email": "jo@test.com",
  "password": "123456" 
}
// Resposta: 201 Created ❌

// Nome com números:
{
  "name": "João123",
  "email": "joao123@test.com",
  "password": "123456"
}
// Resposta: 201 Created ❌

// Nome com símbolos:
{
  "name": "User@2024",
  "email": "user@test.com", 
  "password": "123456"
}
// Resposta: 201 Created ❌

// Nome só números:
{
  "name": "123",
  "email": "number@test.com",
  "password": "123456"
}
// Resposta: 201 Created ❌
```

### Comportamento Atual:
- ✅ Status: 201 Created
- ✅ Usuário criado normalmente
- ❌ Dados de baixa qualidade no banco

### Comportamento Desejado:
```json
// Resposta esperada para nomes inadequados:
{
  "success": false,
  "message": "Nome deve ter pelo menos 3 caracteres e conter apenas letras",
  "status": 400
}
```

## Impacto nos Negócios

### Riscos do Bug:
- **Dados Inconsistentes:** Nomes como "A", "123" no sistema
- **Problemas de Comunicação:** Dificuldade para contatar usuários
- **Experiência Ruim:** Outros usuários veem nomes estranhos
- **Credibilidade:** Sistema parece não profissional

## Cenários de Teste para Validação

### Testes que Devem Falhar (400):
```json
{"name": "A", "email": "test1@test.com", "password": "123456"}
{"name": "Jo", "email": "test2@test.com", "password": "123456"}  
{"name": "João123", "email": "test3@test.com", "password": "123456"}
{"name": "User@2024", "email": "test4@test.com", "password": "123456"}
{"name": "123", "email": "test5@test.com", "password": "123456"}
```

### Testes que Devem Passar (201):
```json
{"name": "João Silva", "email": "joao@test.com", "password": "123456"}
{"name": "José María", "email": "jose@test.com", "password": "123456"}
{"name": "Ana Paula Santos", "email": "ana@test.com", "password": "123456"}
```

## Melhoria no Robot Framework

### Teste Adicional Sugerido:
```robot
TC04 Cadastrar conta com nome inadequado
    [Documentation]    Sistema deve rejeitar nomes muito curtos ou com números
    [Tags]    auth    register    validation
    Go To    ${FRONTEND_URL}/register
    
    Wait Until Element Is Visible    id:name
    Input Text    id:name    A
    Input Text    id:email    teste@email.com
    Input Text    id:password    ${CARLOS_PASSWORD}
    Input Text    id:confirmPassword    ${CARLOS_PASSWORD}
    
    Click Button    Cadastrar
    
    # Verificar mensagem de erro
    Wait Until Element Is Visible    css:.alert-error    timeout=5s
    Element Should Contain    css:.alert-error    pelo menos 3 caracteres
```

## Estimativa de Correção
- **Desenvolvimento:** 2 horas
- **Testes:** 1 hora
- **Total:** 3 horas

## Status: Aberto - Correção Necessária
**Próximos Passos:** Implementar validações rigorosas no backend
**Responsável:** Equipe de Backend