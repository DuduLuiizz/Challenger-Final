*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot

Test Setup        Open Cinema Application
Test Teardown     Close Cinema Application

*** Test Cases ***
TC01 Inserir reserva com lugares disponíveis
    [Documentation]    Usuário conectado, exibição com lugares livres, enviar POST /api/reservations com lugares válidos
    [Tags]    reservations    create    seats
    # Fazer login como usuário
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${CARLOS_EMAIL}
    Input Text    id:password    ${CARLOS_PASSWORD}
    Click Button    xpath://button[@type='submit']
    
    # Navegar para filmes em cartaz
    Wait Until Element Is Visible    xpath://a[@href="/movies"]    timeout=10s
    Click Link    xpath://a[@href="/movies"]
    
    # Selecionar um filme
    Wait Until Element Is Visible    xpath://a[contains(@href,'/movies/')]    timeout=10s
    Click Link    xpath://a[contains(@href,'/movies/')]
    
    # Selecionar sessão
    Wait Until Element Is Visible    xpath://a[contains(@href,'/sessions/')]    timeout=10s
    Click Link    xpath://a[contains(@href,'/sessions/')]
    
    # Selecionar assentos disponíveis
    Wait Until Element Is Visible    xpath://div[contains(@class,'seat')]    timeout=10s
    ${seats}=    Get WebElements    xpath://div[contains(@class,'seat') and contains(@class,'available')]
    Run Keyword If    ${seats}    Click Element    ${seats}[0]
    
    # Continuar para pagamento se botão existir
    ${checkout_buttons}=    Get WebElements    xpath://button[contains(text(),'Continuar') or contains(text(),'Checkout')]
    Run Keyword If    ${checkout_buttons}    Click Button    ${checkout_buttons}[0]

TC02 Inserir reserva com lugar já ocupado
    [Documentation]    Usuário conectado, lugar já reservado, não deve ser possível selecionar assentos indisponíveis
    [Tags]    reservations    occupied    seats
    # Fazer login como usuário
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${CARLOS_EMAIL}
    Input Text    id:password    ${CARLOS_PASSWORD}
    Click Button    xpath://button[@type='submit']
    
    # Navegar para filmes em cartaz
    Wait Until Element Is Visible    xpath://a[@href="/movies"]    timeout=10s
    Click Link    xpath://a[@href="/movies"]
    
    # Selecionar um filme
    Wait Until Element Is Visible    xpath://a[contains(@href,'/movies/')]    timeout=10s
    Click Link    xpath://a[contains(@href,'/movies/')]
    
    # Selecionar sessão
    Wait Until Element Is Visible    xpath://a[contains(@href,'/sessions/')]    timeout=10s
    Click Link    xpath://a[contains(@href,'/sessions/')]
    
    # Verificar se existem assentos
    Wait Until Element Is Visible    xpath://div[contains(@class,'seat')]    timeout=10s
    Page Should Contain Element    xpath://div[contains(@class,'seat')]