*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot
Library     RequestsLibrary
Library     Collections

Test Setup    Create Session To Backend

*** Variables ***
${THEATERS_ENDPOINT}    ${API_URL}/theaters

*** Keywords ***
Create Test User And Login
    [Arguments]    ${email}    ${name}=Test User    ${password}=test123
    ${reg_body}=    Create Dictionary    name=${name}    email=${email}    password=${password}
    ${reg_resp}=    POST    ${API_URL}/auth/register    json=${reg_body}
    Status Should Be    201    ${reg_resp}
    ${login_body}=    Create Dictionary    email=${email}    password=${password}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    RETURN    ${headers}

Create Admin Headers
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    RETURN    ${headers}

Create Test Theater
    [Documentation]    Cria um teatro de teste e retorna seu ID
    ${headers}=    Create Admin Headers
    ${body}=    Create Dictionary    name=${THEATER_NAME}    capacity=${THEATER_CAPACITY}    type=${THEATER_TYPE}
    ${response}=    POST    ${THEATERS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response}
    RETURN    ${response.json()['data']['_id']}

*** Test Cases ***
TC01 Exibir todas as salas
    [Documentation]    GET /theaters retorna lista de salas
    ${response}=    GET    ${THEATERS_ENDPOINT}
    Status Should Be    200    ${response}
    Should Not Be Empty    ${response.json()}

TC03 Pesquisar sala por id valido
    [Documentation]    GET /theaters/{id} retorna sala específica
    ${theater_id}=    Create Test Theater
    ${response}=    GET    ${THEATERS_ENDPOINT}/${theater_id}
    Status Should Be    200    ${response}
    ${theater}=    Set Variable    ${response.json()}
    Should Not Be Empty    ${theater}
    Dictionary Should Contain Key    ${theater}    _id
    Dictionary Should Contain Key    ${theater}    name
    Dictionary Should Contain Key    ${theater}    capacity

TC05 Inserir sala com informacoes corretas admin
    [Documentation]    Admin pode criar sala com dados válidos
    ${headers}=    Create Admin Headers
    ${body}=    Create Dictionary    name=${THEATER_NAME}    capacity=${THEATER_CAPACITY}    type=${THEATER_TYPE}
    ${response}=    POST    ${THEATERS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response}
    Dictionary Should Contain Key    ${response.json()['data']}    _id
    Should Be Equal    ${response.json()['data']['name']}    ${THEATER_NAME}

TC06 Inserir sala sem identificacao
    [Documentation]    Usuário não logado não pode criar sala
    ${body}=    Create Dictionary    name=${THEATER_NAME}    capacity=${THEATER_CAPACITY}    type=${THEATER_TYPE}
    ${headers}=    Create Dictionary    Content-Type=application/json
    ${response}=    POST    ${THEATERS_ENDPOINT}    json=${body}    headers=${headers}    expected_status=401
    Status Should Be    401    ${response}

TC07 Inserir sala como usuario regular
    [Documentation]    Usuário regular não pode criar sala
    ${timestamp}=    Evaluate    int(time.time())    modules=time
    ${regular_email}=    Set Variable    regular${timestamp}@test.com
    ${headers}=    Create Test User And Login    ${regular_email}
    ${body}=    Create Dictionary    name=${THEATER_NAME}    capacity=${THEATER_CAPACITY}    type=${THEATER_TYPE}
    ${response}=    POST    ${THEATERS_ENDPOINT}    json=${body}    headers=${headers}    expected_status=403
    Status Should Be    403    ${response}

TC08 Inserir sala com denominacao repetida
    [Documentation]    Não pode criar sala com nome duplicado
    ${headers}=    Create Admin Headers
    # Criar primeira sala
    ${body}=    Create Dictionary    name=${THEATER_NAME_DUP}    capacity=${THEATER_CAPACITY}    type=${THEATER_TYPE}
    ${response1}=    POST    ${THEATERS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response1}
    # Tentar criar sala com mesmo nome
    ${response2}=    POST    ${THEATERS_ENDPOINT}    json=${body}    headers=${headers}    expected_status=400
    Status Should Be    400    ${response2}
    Should Contain    ${response2.json()['message']}    already exists

TC15 Modificar sala presente admin
    [Documentation]    Admin pode atualizar sala existente
    ${theater_id}=    Create Test Theater
    ${headers}=    Create Admin Headers
    ${body}=    Create Dictionary    name=${THEATER_NAME_UPDATE}    capacity=${THEATER_CAP_UPDATE}
    ${response}=    PUT    ${THEATERS_ENDPOINT}/${theater_id}    json=${body}    headers=${headers}
    Status Should Be    200    ${response}
    Should Be Equal    ${response.json()['data']['name']}    ${THEATER_NAME_UPDATE}
    Should Be Equal As Numbers    ${response.json()['data']['capacity']}    ${THEATER_CAP_UPDATE}