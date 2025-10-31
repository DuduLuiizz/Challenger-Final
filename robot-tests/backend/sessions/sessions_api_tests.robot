*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot
Library     RequestsLibrary
Library     Collections

Test Setup    Create Session To Backend

*** Variables ***
${SESSIONS_ENDPOINT}    ${API_URL}/sessions

*** Keywords ***
Create Movie And Theater
    [Documentation]    Cria um filme e teatro para testes e retorna seus IDs
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    
    # Criar filme
    @{genres}=    Create List    Action
    ${movie_body}=    Create Dictionary    title=Test Movie    synopsis=Test    director=Director    genres=${genres}    duration=120    classification=PG    releaseDate=2025-01-01
    ${movie_resp}=    POST    ${API_URL}/movies    json=${movie_body}    headers=${headers}
    Status Should Be    201    ${movie_resp}
    ${movie_id}=    Set Variable    ${movie_resp.json()['data']['_id']}
    
    # Criar teatro
    ${theater_body}=    Create Dictionary    name=Test Theater    capacity=${THEATER_CAPACITY}
    ${theater_resp}=    POST    ${API_URL}/theaters    json=${theater_body}    headers=${headers}
    Status Should Be    201    ${theater_resp}
    ${theater_id}=    Set Variable    ${theater_resp.json()['data']['_id']}
    
    RETURN    ${movie_id}    ${theater_id}    ${headers}

Create Test Session
    [Documentation]    Cria uma sessão de teste e retorna seu ID
    ${movie_id}    ${theater_id}    ${headers}=    Create Movie And Theater
    ${body}=    Create Dictionary    movieId=${movie_id}    theaterId=${theater_id}    datetime=${SESSION_DATETIME}    price=${PRICE_FULL}
    ${response}=    POST    ${SESSIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response}
    RETURN    ${response.json()['data']['_id']}

*** Test Cases ***
TC01 Exibir sessoes sem filtros
    [Documentation]    GET /sessions retorna lista de sessões
    ${response}=    GET    ${SESSIONS_ENDPOINT}
    Status Should Be    200    ${response}
    Should Not Be Empty    ${response.json()}

TC06 Pesquisar sessao por id valido
    [Documentation]    GET /sessions/{id} retorna sessão específica
    ${session_id}=    Create Test Session
    ${response}=    GET    ${SESSIONS_ENDPOINT}/${session_id}
    Status Should Be    200    ${response}
    ${session}=    Set Variable    ${response.json()}
    Should Not Be Empty    ${session}
    Dictionary Should Contain Key    ${session}    _id

TC08 Inserir sessao com informacoes corretas admin
    [Documentation]    Admin pode criar sessão com dados válidos
    ${movie_id}    ${theater_id}    ${headers}=    Create Movie And Theater
    ${body}=    Create Dictionary    movieId=${movie_id}    theaterId=${theater_id}    datetime=${SESSION_DATETIME}    price=${PRICE_FULL}
    ${response}=    POST    ${SESSIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response}
    ${session}=    Set Variable    ${response.json()['data']}
    Dictionary Should Contain Key    ${session}    _id

TC09 Inserir sessao sem identificacao
    [Documentation]    Usuário não logado não pode criar sessão
    ${body}=    Create Dictionary    movieId=fake_id    theaterId=fake_id    datetime=${SESSION_DATETIME}    price=${PRICE_FULL}
    ${headers}=    Create Dictionary    Content-Type=application/json
    ${response}=    POST    ${SESSIONS_ENDPOINT}    json=${body}    headers=${headers}    expected_status=401
    Status Should Be    401    ${response}

TC10 Inserir sessao como usuario regular
    [Documentation]    Usuário regular não pode criar sessão
    # Criar usuário regular
    ${timestamp}=    Evaluate    int(time.time())    modules=time
    ${regular_email}=    Set Variable    regular${timestamp}@test.com
    ${reg_body}=    Create Dictionary    name=Test User    email=${regular_email}    password=test123
    ${reg_resp}=    POST    ${API_URL}/auth/register    json=${reg_body}
    Status Should Be    201    ${reg_resp}
    
    # Login usuário regular
    ${login_body}=    Create Dictionary    email=${regular_email}    password=test123
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    
    # Tentar criar sessão
    ${body}=    Create Dictionary    movieId=fake_id    theaterId=fake_id    datetime=${SESSION_DATETIME}    price=${PRICE_FULL}
    ${response}=    POST    ${SESSIONS_ENDPOINT}    json=${body}    headers=${headers}    expected_status=403
    Status Should Be    403    ${response}

TC14 Confirmar producao automatica de lugares
    [Documentation]    Verifica se lugares são criados corretamente
    ${movie_id}    ${theater_id}    ${headers}=    Create Movie And Theater
    ${body}=    Create Dictionary    movieId=${movie_id}    theaterId=${theater_id}    datetime=${SESSION_DATETIME}    price=${PRICE_FULL}
    ${response}=    POST    ${SESSIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response}
    ${seats}=    Set Variable    ${response.json()['data']['seats']}
    Should Not Be Empty    ${seats}
    # Verificar primeiro assento
    ${first_seat}=    Set Variable    ${seats[0]}
    Dictionary Should Contain Key    ${first_seat}    row
    Dictionary Should Contain Key    ${first_seat}    number

TC15 Modificar sessao presente admin
    [Documentation]    Admin pode atualizar preços da sessão
    ${session_id}=    Create Test Session
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    ${body}=    Create Dictionary    price=${NEW_PRICE_FULL}
    ${response}=    PUT    ${SESSIONS_ENDPOINT}/${session_id}    json=${body}    headers=${headers}
    Status Should Be    200    ${response}

TC22 Reinicializar lugares de sessao admin
    [Documentation]    Admin pode resetar lugares ocupados
    ${session_id}=    Create Test Session
    # Admin tenta resetar lugares
    ${admin_login}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${admin_resp}=    POST    ${API_URL}/auth/login    json=${admin_login}
    ${admin_token}=    Set Variable    ${admin_resp.json()['data']['token']}
    ${admin_headers}=    Create Dictionary    Authorization=Bearer ${admin_token}    Content-Type=application/json
    ${response}=    PUT    ${SESSIONS_ENDPOINT}/${session_id}/reset-seats    headers=${admin_headers}
    Status Should Be    200    ${response}