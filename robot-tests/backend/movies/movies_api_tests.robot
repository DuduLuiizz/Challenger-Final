*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot
Library     RequestsLibrary

Test Setup    Create Session To Backend

*** Variables ***
${MOVIES_ENDPOINT}    ${API_URL}/movies

*** Test Cases ***
TC01 Exibir filmes sem identificacao
    [Documentation]    Filmes registrados na base; GET /api/movies retorna 200 e lista
    ${response}=    GET    ${MOVIES_ENDPOINT}
    Status Should Be    200    ${response}
    Should Not Be Empty    ${response.json()}

TC04 Pesquisar filme por identificador valido
    [Documentation]    Cria temporariamente um filme, consulta por id e valida retorno 200
    # Login como admin
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    
    # Criar filme
    ${movie_body}=    Create Dictionary    title=${MOVIE_TITLE}    synopsis=${MOVIE_SYNOPSIS}    director=${MOVIE_DIRECTOR}    genres=${MOVIE_GENRES}    duration=${MOVIE_DURATION}    classification=${MOVIE_CLASSIFICATION}    releaseDate=${MOVIE_RELEASEDATE}
    ${create_resp}=    POST    ${MOVIES_ENDPOINT}    json=${movie_body}    headers=${headers}
    Status Should Be    201    ${create_resp}
    ${movie_id}=    Set Variable    ${create_resp.json()['data']['_id']}
    
    # Buscar filme por ID
    ${get_resp}=    GET    ${MOVIES_ENDPOINT}/${movie_id}
    Status Should Be    200    ${get_resp}

TC06 Inserir filme com informacoes corretas admin
    [Documentation]    Admin identificado; POST /api/movies com dados válidos retorna 201
    # Login como admin
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    
    # Criar filme
    ${movie_body}=    Create Dictionary    title=${MOVIE_TITLE}    synopsis=${MOVIE_SYNOPSIS}    director=${MOVIE_DIRECTOR}    genres=${MOVIE_GENRES}    duration=${MOVIE_DURATION}    classification=${MOVIE_CLASSIFICATION}    releaseDate=${MOVIE_RELEASEDATE}
    ${response}=    POST    ${MOVIES_ENDPOINT}    json=${movie_body}    headers=${headers}
    Status Should Be    201    ${response}
    Dictionary Should Contain Key    ${response.json()['data']}    _id

TC07 Inserir filme sem identificacao
    [Documentation]    Usuário não logado; POST /api/movies retorna 401
    ${movie_body}=    Create Dictionary    title=${MOVIE_TITLE}    synopsis=${MOVIE_SYNOPSIS}    director=${MOVIE_DIRECTOR}    genres=${MOVIE_GENRES}    duration=${MOVIE_DURATION}    classification=${MOVIE_CLASSIFICATION}    releaseDate=${MOVIE_RELEASEDATE}
    ${response}=    POST    ${MOVIES_ENDPOINT}    json=${movie_body}    expected_status=401
    Status Should Be    401    ${response}

TC08 Inserir filme como usuario regular
    [Documentation]    Usuário logado não-admin; POST /api/movies retorna 403
    # Registrar usuário regular
    ${timestamp}=    Evaluate    int(time.time())    modules=time
    ${regular_email}=    Set Variable    regular${timestamp}@test.com
    ${reg_body}=    Create Dictionary    name=Regular User    email=${regular_email}    password=test123
    ${reg_resp}=    POST    ${API_URL}/auth/register    json=${reg_body}
    Status Should Be    201    ${reg_resp}
    
    # Login usuário regular
    ${login_body}=    Create Dictionary    email=${regular_email}    password=test123
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    
    # Tentar criar filme
    ${movie_body}=    Create Dictionary    title=${MOVIE_TITLE}    synopsis=${MOVIE_SYNOPSIS}    director=${MOVIE_DIRECTOR}    genres=${MOVIE_GENRES}    duration=${MOVIE_DURATION}    classification=${MOVIE_CLASSIFICATION}    releaseDate=${MOVIE_RELEASEDATE}
    ${response}=    POST    ${MOVIES_ENDPOINT}    json=${movie_body}    headers=${headers}    expected_status=403
    Status Should Be    403    ${response}

TC10 Modificar filme presente admin
    [Documentation]    Admin identificado; cria filme e faz PUT /api/movies/{id} para modificar
    # Login como admin
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    
    # Criar filme
    ${movie_body}=    Create Dictionary    title=${MOVIE_TITLE}    synopsis=${MOVIE_SYNOPSIS}    director=${MOVIE_DIRECTOR}    genres=${MOVIE_GENRES}    duration=${MOVIE_DURATION}    classification=${MOVIE_CLASSIFICATION}    releaseDate=${MOVIE_RELEASEDATE}
    ${create_resp}=    POST    ${MOVIES_ENDPOINT}    json=${movie_body}    headers=${headers}
    Status Should Be    201    ${create_resp}
    ${movie_id}=    Set Variable    ${create_resp.json()['data']['_id']}
    
    # Atualizar filme
    ${update_body}=    Create Dictionary    title=${UPDATED_TITLE}
    ${update_resp}=    PUT    ${MOVIES_ENDPOINT}/${movie_id}    json=${update_body}    headers=${headers}
    Status Should Be    200    ${update_resp}

TC13 Remover filme presente admin
    [Documentation]    Admin identificado; cria filme e faz DELETE /api/movies/{id}
    # Login como admin
    ${login_body}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${login_resp}=    POST    ${API_URL}/auth/login    json=${login_body}
    Status Should Be    200    ${login_resp}
    ${token}=    Set Variable    ${login_resp.json()['data']['token']}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    
    # Criar filme
    ${movie_body}=    Create Dictionary    title=${MOVIE_TITLE}    synopsis=${MOVIE_SYNOPSIS}    director=${MOVIE_DIRECTOR}    genres=${MOVIE_GENRES}    duration=${MOVIE_DURATION}    classification=${MOVIE_CLASSIFICATION}    releaseDate=${MOVIE_RELEASEDATE}
    ${create_resp}=    POST    ${MOVIES_ENDPOINT}    json=${movie_body}    headers=${headers}
    Status Should Be    201    ${create_resp}
    ${movie_id}=    Set Variable    ${create_resp.json()['data']['_id']}
    
    # Deletar filme
    ${delete_resp}=    DELETE    ${MOVIES_ENDPOINT}/${movie_id}    headers=${headers}
    Status Should Be    200    ${delete_resp}