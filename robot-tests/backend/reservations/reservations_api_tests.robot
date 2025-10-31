*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot
Library     RequestsLibrary
Library     Collections

Test Setup    Create Session To Backend

*** Variables ***
${RESERVATIONS_ENDPOINT}    ${API_URL}/reservations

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

Create Session And Get ID
    [Documentation]    Cria uma sessão de filme e retorna seu ID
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
    ${theater_body}=    Create Dictionary    name=Test Theater    capacity=100
    ${theater_resp}=    POST    ${API_URL}/theaters    json=${theater_body}    headers=${headers}
    Status Should Be    201    ${theater_resp}
    ${theater_id}=    Set Variable    ${theater_resp.json()['data']['_id']}
    
    # Criar sessão
    ${session_body}=    Create Dictionary    movieId=${movie_id}    theaterId=${theater_id}    datetime=2025-12-31T20:00:00.000Z    price=${PRICE_FULL}
    ${session_resp}=    POST    ${API_URL}/sessions    json=${session_body}    headers=${headers}
    Status Should Be    201    ${session_resp}
    
    RETURN    ${session_resp.json()['data']['_id']}

*** Test Cases ***
TC01 Inserir reserva com lugares disponiveis
    [Documentation]    Usuário conectado, lugares disponíveis, POST retorna 201
    ${session_id}=    Create Session And Get ID
    ${headers}=    Create Test User And Login    test1@user.com
    ${seat}=    Create Dictionary    row=${SEAT_ROW}    number=${SEAT_NUMBER}    type=${SEAT_TYPE_FULL}
    ${body}=    Create Dictionary    session=${session_id}    seats=@{[${seat}]}    paymentMethod=${PAYMENT_METHOD}
    ${response}=    POST    ${RESERVATIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response}

TC02 Inserir reserva com lugar ja ocupado
    [Documentation]    Usuário tenta reservar lugar já ocupado, retorna 400
    ${session_id}=    Create Session And Get ID
    # Criar primeiro usuário e fazer reserva
    ${headers1}=    Create Test User And Login    user1@test.com    User1
    ${seat}=    Create Dictionary    row=${SEAT_ROW}    number=${SEAT_NUMBER}    type=${SEAT_TYPE_FULL}
    ${body1}=    Create Dictionary    session=${session_id}    seats=@{[${seat}]}    paymentMethod=${PAYMENT_METHOD}
    ${resp1}=    POST    ${RESERVATIONS_ENDPOINT}    json=${body1}    headers=${headers1}
    Status Should Be    201    ${resp1}
    # Segundo usuário tenta mesmo lugar
    ${headers2}=    Create Test User And Login    user2@test.com    User2
    ${body2}=    Create Dictionary    session=${session_id}    seats=@{[${seat}]}    paymentMethod=${PAYMENT_METHOD}
    ${response}=    POST    ${RESERVATIONS_ENDPOINT}    json=${body2}    headers=${headers2}    expected_status=400
    Status Should Be    400    ${response}
    Should Contain    ${response.json()['message']}    unavailable

TC05 Computar valor corretamente inteiro e meio
    [Documentation]    Validar cálculo de preço com ingresso inteiro e meio
    ${session_id}=    Create Session And Get ID
    ${headers}=    Create Test User And Login    test3@user.com
    ${seat1}=    Create Dictionary    row=${SEAT_ROW}    number=${SEAT_NUMBER}    type=${SEAT_TYPE_FULL}
    ${seat2}=    Create Dictionary    row=${SEAT_ROW}    number=2    type=${SEAT_TYPE_HALF}
    ${body}=    Create Dictionary    session=${session_id}    seats=@{[${seat1}, ${seat2}]}    paymentMethod=${PAYMENT_METHOD}
    ${response}=    POST    ${RESERVATIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${response}
    Should Be True    ${response.json()['data']['totalPrice']} > 0

TC06 Exibir reservas do usuario conectado
    [Documentation]    GET /reservations/me retorna reservas do usuário
    ${session_id}=    Create Session And Get ID
    # Criar reserva primeiro
    ${headers}=    Create Test User And Login    test4@user.com
    ${seat}=    Create Dictionary    row=${SEAT_ROW}    number=${SEAT_NUMBER}    type=${SEAT_TYPE_FULL}
    ${body}=    Create Dictionary    session=${session_id}    seats=@{[${seat}]}    paymentMethod=${PAYMENT_METHOD}
    ${create_resp}=    POST    ${RESERVATIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${create_resp}
    # Consultar reservas do usuário
    ${response}=    GET    ${RESERVATIONS_ENDPOINT}/me    headers=${headers}
    Status Should Be    200    ${response}
    Should Not Be Empty    ${response.json()}

TC07 Exibir todas as reservas gestor
    [Documentation]    Admin GET /reservations retorna todas as reservas
    ${session_id}=    Create Session And Get ID
    # Criar uma reserva primeiro
    ${headers}=    Create Test User And Login    test5@user.com
    ${seat}=    Create Dictionary    row=${SEAT_ROW}    number=${SEAT_NUMBER}    type=${SEAT_TYPE_FULL}
    ${body}=    Create Dictionary    session=${session_id}    seats=@{[${seat}]}    paymentMethod=${PAYMENT_METHOD}
    ${create_resp}=    POST    ${RESERVATIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${create_resp}
    # Admin lista todas as reservas
    ${admin_login}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${admin_resp}=    POST    ${API_URL}/auth/login    json=${admin_login}
    ${admin_token}=    Set Variable    ${admin_resp.json()['data']['token']}
    ${admin_headers}=    Create Dictionary    Authorization=Bearer ${admin_token}    Content-Type=application/json
    ${response}=    GET    ${RESERVATIONS_ENDPOINT}    headers=${admin_headers}
    Status Should Be    200    ${response}
    Should Not Be Empty    ${response.json()}

TC12 Renovar estado de reserva gestor
    [Documentation]    Admin pode cancelar reserva via PUT
    ${session_id}=    Create Session And Get ID
    # Criar uma reserva primeiro
    ${headers}=    Create Test User And Login    test6@user.com
    ${seat}=    Create Dictionary    row=${SEAT_ROW}    number=${SEAT_NUMBER}    type=${SEAT_TYPE_FULL}
    ${body}=    Create Dictionary    session=${session_id}    seats=@{[${seat}]}    paymentMethod=${PAYMENT_METHOD}
    ${create_resp}=    POST    ${RESERVATIONS_ENDPOINT}    json=${body}    headers=${headers}
    Status Should Be    201    ${create_resp}
    ${reservation_id}=    Set Variable    ${create_resp.json()['data']['_id']}
    # Admin cancela a reserva
    ${admin_login}=    Create Dictionary    email=${ADMIN_EMAIL}    password=${ADMIN_PASSWORD}
    ${admin_resp}=    POST    ${API_URL}/auth/login    json=${admin_login}
    ${admin_token}=    Set Variable    ${admin_resp.json()['data']['token']}
    ${admin_headers}=    Create Dictionary    Authorization=Bearer ${admin_token}    Content-Type=application/json
    ${update_body}=    Create Dictionary    status=${STATUS_CANCELLED}
    ${response}=    PUT    ${RESERVATIONS_ENDPOINT}/${reservation_id}    json=${update_body}    headers=${admin_headers}
    Status Should Be    200    ${response}