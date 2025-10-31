*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot
Library     RequestsLibrary
Library     Collections

Test Setup    Create Session To Backend

*** Variables ***
${USERS_ENDPOINT}    ${API_URL}/users

*** Keywords ***
Generate Unique Email
    [Arguments]    ${prefix}    ${domain}=test.com
    ${ts}=    Evaluate    str(int(time.time()*1000))    modules=time
    ${email}=    Set Variable    ${prefix}${ts}@${domain}
    RETURN    ${email}

Create Test User And Login
    [Arguments]    ${email}    ${name}=Test User    ${password}=test123
    ${reg_body}=    Create Dictionary    name=${name}    email=${email}    password=${password}
    ${reg_resp}=    POST    ${API_URL}/auth/register    json=${reg_body}
    Status Should Be    201    ${reg_resp}
    ${user_id}=    Set Variable    ${reg_resp.json()['data']['_id']}
    ${login_body}=    Create Dictionary    email=${email}    password=${password}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    RETURN    ${headers}    ${user_id}

Create Admin Headers
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    RETURN    ${headers}

*** Test Cases ***
TC01 Exibir todas as contas admin
    [Documentation]    Admin obtém lista de usuários sem senhas
    # Garantir que existam usuários
    ${email1}=    Generate Unique Email    usera
    ${h1}    ${id1}=    Create Test User And Login    ${email1}    UserA
    ${email2}=    Generate Unique Email    userb
    ${h2}    ${id2}=    Create Test User And Login    ${email2}    UserB
    
    # Admin lista usuários
    ${admin_headers}=    Create Admin Headers
    ${response}=    GET    ${USERS_ENDPOINT}    headers=${admin_headers}
    Status Should Be    200    ${response}
    Should Not Be Empty    ${response.json()}
    # Confirmar que não contém senhas
    Dictionary Should Not Contain Key    ${response.json()[0]}    password

TC02 Exibir usuarios sem identificacao
    [Documentation]    GET /users sem autenticação retorna 401
    ${response}=    GET    ${USERS_ENDPOINT}    expected_status=401
    Status Should Be    401    ${response}

TC03 Exibir usuarios como usuario regular
    [Documentation]    Usuário regular não pode listar usuários (403)
    ${email}=    Generate Unique Email    normal
    ${headers}    ${nid}=    Create Test User And Login    ${email}    Normal
    ${response}=    GET    ${USERS_ENDPOINT}    headers=${headers}    expected_status=403
    Status Should Be    403    ${response}

TC04 Confirmar exclusao de senhas na exibicao
    [Documentation]    Verifica que nenhum usuário retornado possui campo 'password'
    ${admin_headers}=    Create Admin Headers
    ${response}=    GET    ${USERS_ENDPOINT}    headers=${admin_headers}
    Status Should Be    200    ${response}
    ${users}=    Set Variable    ${response.json()}
    FOR    ${u}    IN    @{users}
        Dictionary Should Not Contain Key    ${u}    password
    END

TC05 Pesquisar usuario por id valido admin
    [Documentation]    Admin busca usuário por id e resposta não contém senha
    ${email}=    Generate Unique Email    search
    ${h}    ${user_id}=    Create Test User And Login    ${email}    SearchUser
    
    # Admin busca usuário por ID
    ${admin_headers}=    Create Admin Headers
    ${response}=    GET    ${USERS_ENDPOINT}/${user_id}    headers=${admin_headers}
    Status Should Be    200    ${response}
    Dictionary Should Not Contain Key    ${response.json()}    password

TC16 Excluir usuario admin
    [Documentation]    Admin exclui usuário por id (DELETE)
    ${email}=    Generate Unique Email    todelete
    ${h}    ${user_id}=    Create Test User And Login    ${email}    ToDelete
    
    # Admin deleta usuário
    ${admin_headers}=    Create Admin Headers
    ${response}=    DELETE    ${USERS_ENDPOINT}/${user_id}    headers=${admin_headers}
    Status Should Be    200    ${response}