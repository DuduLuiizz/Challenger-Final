*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot

Test Setup        Open Cinema Application
Test Teardown     Close Cinema Application

*** Test Cases ***
TC01 Cadastrar conta com informações corretas
    [Documentation]    Base de dados vazia, enviar solicitação POST /api/auth/register com detalhes válidos
    [Tags]    auth    register
    Go To    ${FRONTEND_URL}/register
    Wait Until Element Is Visible    id:name
    Input Text    id:name    ${CARLOS_NAME}
    Input Text    id:email    ${CARLOS_EMAIL}
    Input Text    id:password    ${CARLOS_PASSWORD}
    Input Text    id:confirmPassword    ${CARLOS_PASSWORD}
    Click Button    xpath://button[@type='submit']

TC02 Cadastro com e-mail já existente
    [Documentation]    Usuário com e-mail já cadastrado, enviar solicitação POST /api/auth/register com email idêntico
    [Tags]    auth    register    duplicate
    Go To    ${FRONTEND_URL}/register
    Wait Until Element Is Visible    id:name
    Input Text    id:name    ${CARLOS_NAME}
    Input Text    id:email    ${CARLOS_EMAIL}
    Input Text    id:password    ${CARLOS_PASSWORD}
    Input Text    id:confirmPassword    ${CARLOS_PASSWORD}
    Click Button    xpath://button[@type='submit']

TC03 Cadastrar conta com endereço eletrônico inadequado
    [Documentation]    Base de dados vazia, enviar solicitação POST /api/auth/register com email malformado
    [Tags]    auth    register    invalid-email
    Go To    ${FRONTEND_URL}/register
    Wait Until Element Is Visible    id:name
    Input Text    id:name    Beatriz
    Input Text    id:email    email-ruim
    Input Text    id:password    ${CARLOS_PASSWORD}
    Input Text    id:confirmPassword    ${CARLOS_PASSWORD}
    Click Button    xpath://button[@type='submit']
    # Verificar validação HTML5
    ${validation_message}=    Execute Javascript    return document.querySelector('input[type="email"]:invalid').validationMessage
    Should Contain    ${validation_message}    @

TC05 User Should Be Able To Login
    [Documentation]    Verifica se um usuário consegue fazer login com sucesso
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${ADMIN_EMAIL}
    Input Text    id:password    ${ADMIN_PASSWORD}
    Click Button    xpath://button[@type='submit']

TC06 Entrar no sistema com senha errada
    [Documentation]    Conta registrada disponível, enviar solicitação POST /api/auth/login com senha incorreta
    [Tags]    auth    login    invalid
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${CARLOS_EMAIL}
    Input Text    id:password    ${INVALID_PASSWORD}
    Click Button    xpath://button[@type='submit']