# Relatório de Bug - BUG-003

## Informações Básicas
- **ID do Bug:** BUG-003
- **Título:** Erro 500 ao trocar senha - bcryptjs com argumentos inválidos
- **User Story Relacionada:** US001 - Sistema de Autenticação
- **Data de Identificação:** 24/10/2025
- **Identificado por:** Teste TC11 - Trocar senha com senha antiga correta
- **Prioridade:** Alta
- **Categoria:** Erro de Implementação / Segurança

## Descrição do Bug

### Situação Atual:
O sistema possui funcionalidade de troca de senha (PUT /api/auth/profile) e interface no frontend, mas retorna erro 500 devido a problema na validação da senha atual.

### Bug Identificado:
Erro "Illegal arguments: string, undefined" no bcryptjs indica que um dos parâmetros está undefined na comparação de senhas.

## Cenários de Teste Exploratório

### Cenário Problemático Identificado:
```json
// TC11 - Trocar senha com senha antiga correta
// Conta logada, enviar solicitação PUT /api/auth/profile

PUT /api/auth/profile
Authorization: Bearer <token_valido>
{
  "currentPassword": "senha789",
  "newPassword": "novasenha456"
}

// ❌ Resposta atual (Erro 500):
{
  "success": false,
  "message": "Illegal arguments: string, undefined",
  "stack": "Error: Illegal arguments: string, undefined\n    at _async (bcryptjs/umd/index.js:305:15)\n    at Object.compare (bcryptjs/umd/index.js:334:16)\n    at userSchema.methods.matchPassword (User.js:92:23)\n    at exports.updateProfile (authController.js:141:34)"
}
```

### Comportamento Atual:
- ✅ Endpoint PUT /api/auth/profile existe
- ✅ Interface no frontend disponível (aba perfil)
- ❌ Erro 500 - bcryptjs recebe parâmetro undefined
- ❌ Falha na validação da senha atual

### Comportamento Desejado:
```json
// Resposta esperada:
{
  "success": true,
  "message": "Senha modificada com sucesso",
  "token": "novo_jwt_token"
}
// Status: 200 OK
```

## Impacto nos Negócios

### Riscos do Bug:
- **Segurança:** Usuários não conseguem alterar senhas (erro 500)
- **UX Ruim:** Funcionalidade quebrada gera frustração
- **Confiabilidade:** Sistema parece instável
- **Suporte:** Usuários reportarão erro constantemente



## Cenários de Teste para Validação

### Testes que Devem Funcionar:
```json
// Troca com senha correta:
{
  "currentPassword": "senha789",
  "newPassword": "novaSenha123",
  "confirmPassword": "novaSenha123"
}
// Esperado: 200 OK

// Login com nova senha:
{
  "email": "carlos@teste.com",
  "password": "novaSenha123"
}
// Esperado: 200 OK
```

### Testes que Devem Falhar (400):
```json
// Senha atual incorreta:
{
  "currentPassword": "senhaErrada",
  "newPassword": "novaSenha123",
  "confirmPassword": "novaSenha123"
}

// Confirmação não confere:
{
  "currentPassword": "senha789",
  "newPassword": "novaSenha123", 
  "confirmPassword": "senhasDiferentes"
}

// Nova senha muito fraca:
{
  "currentPassword": "senha789",
  "newPassword": "123",
  "confirmPassword": "123"
}
```



## Teste Robot Framework Sugerido:
```robot
TC11 Trocar senha com senha antiga correta
    [Documentation]    Usuário logado deve conseguir alterar sua senha
    [Tags]    auth    password    change
    # Login primeiro
    Go To    ${FRONTEND_URL}/login
    Input Text    id:email    ${CARLOS_EMAIL}
    Input Text    id:password    ${CARLOS_PASSWORD}
    Click Button    Login
    
    # Acessar página de troca de senha
    Go To    ${FRONTEND_URL}/profile/change-password
    
    # Preencher formulário
    Input Text    id:currentPassword    ${CARLOS_PASSWORD}
    Input Text    id:newPassword    novaSenha123
    Input Text    id:confirmPassword    novaSenha123
    
    # Submeter
    Click Button    Alterar Senha
    
    # Verificar sucesso
    Wait Until Element Is Visible    css:.success-message
    Element Should Contain    css:.success-message    alterada com sucesso
```

## Estimativa de Correção
- **Debug e identificação:** 1 hora
- **Correção do bug:** 2 horas
- **Testes:** 1 hora
- **Total:** 4 horas

## Status: Crítico - Funcionalidade Quebrada
**Próximos Passos:** Corrigir validação de troca de senha
**Responsável:** Equipe de Backend