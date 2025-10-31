*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot
Library     RequestsLibrary

Test Setup    Create Session To Backend

*** Variables ***
${AUTH_ENDPOINT}    ${API_URL}/auth

*** Test Cases ***
TC01 Cadastrar conta com informacoes corretas
    [Documentation]    TC01 - Base de dados vazia; cadastrar Carlos e receber 201 + token
    ${body}=    Create Dictionary    name=${CARLOS_NAME}    email=${CARLOS_EMAIL}    password=${CARLOS_PASSWORD}
    ${headers}=    Create Dictionary    Content-Type=application/json
    ${response}=    POST    ${AUTH_ENDPOINT}/register    json=${body}    headers=${headers}
    Status Should Be    201    ${response}
    Should Be Equal    ${response.json()['success']}    ${True}
    Dictionary Should Contain Key    ${response.json()['data']}    token

TC02 Cadastro com email ja existente
    [Documentation]    TC02 - Tentar cadastrar com mesmo email retorna 400 e mensagem apropriada
    ${body}=    Create Dictionary    name=${CARLOS_NAME}    email=${CARLOS_EMAIL}    password=${CARLOS_PASSWORD}
    ${headers}=    Create Dictionary    Content-Type=application/json
    ${response}=    POST    ${AUTH_ENDPOINT}/register    json=${body}    headers=${headers}    expected_status=400
    Status Should Be    400    ${response}
    Should Contain    ${response.json()['message']}    already exists

TC05 Entrar no sistema com credenciais corretas
    [Documentation]    TC05 - Login com email e senha corretos retorna 200 + token
    ${body}=    Create Dictionary    email=${CARLOS_EMAIL}    password=${CARLOS_PASSWORD}
    ${headers}=    Create Dictionary    Content-Type=application/json
    ${response}=    POST    ${AUTH_ENDPOINT}/login    json=${body}    headers=${headers}
    Status Should Be    200    ${response}
    Should Be Equal    ${response.json()['success']}    ${True}
    Dictionary Should Contain Key    ${response.json()['data']}    token

TC06 Entrar no sistema com senha errada
    [Documentation]    TC06 - Login com senha incorreta retorna 401 e mensagem de erro
    ${body}=    Create Dictionary    email=${CARLOS_EMAIL}    password=${INVALID_PASSWORD}
    ${headers}=    Create Dictionary    Content-Type=application/json
    ${response}=    POST    ${AUTH_ENDPOINT}/login    json=${body}    headers=${headers}    expected_status=401
    Status Should Be    401    ${response}
    Should Contain    ${response.json()['message']}    Invalid

TC08 Recuperar perfil com token adequado
    [Documentation]    TC08 - GET /auth/me com token válido retorna 200 e perfil
    # garantir token válido (login)
    ${login_body}=    Create Dictionary    email=${CARLOS_EMAIL}    password=${CARLOS_PASSWORD}
    ${login_headers}=    Create Dictionary    Content-Type=application/json
    ${login_resp}=    POST    ${AUTH_ENDPOINT}/login    json=${login_body}    headers=${login_headers}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}
    ${response}=    GET    ${AUTH_ENDPOINT}/me    headers=${headers}
    Status Should Be    200    ${response}

TC09 Recuperar perfil com token inadequado
    [Documentation]    TC09 - GET /auth/me com token inválido retorna 401
    ${headers}=    Create Dictionary    Authorization=Bearer ${INVALID_TOKEN}
    ${response}=    GET    ${AUTH_ENDPOINT}/me    headers=${headers}    expected_status=401
    Status Should Be    401    ${response}