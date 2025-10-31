*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot

Test Setup        Open Cinema Application
Test Teardown     Close Cinema Application

*** Test Cases ***
TC01 Exibir exibições sem filtros
    [Documentation]    Exibições registradas na base, enviar solicitação GET /api/sessions
    [Tags]    sessions    list
    # Navegar para página principal
    Go To    ${FRONTEND_URL}
    
    # Navegar para filmes em cartaz
    Wait Until Element Is Visible    xpath://a[@href="/movies"]    timeout=10s
    Click Link    xpath://a[@href="/movies"]
    
    # Selecionar um filme (clicar em "Ver Detalhes")
    Wait Until Element Is Visible    css:.btn.btn-primary[href*="/movies/"]    timeout=10s
    Click Link    css:.btn.btn-primary[href*="/movies/"]
    
    # Verificar se existem sessões disponíveis
    Wait Until Element Is Visible    css:.btn.btn-primary.session-button[href*="/sessions/"]    timeout=10s
    
    # Verificar se há pelo menos mais de uma sessão com "Selecionar Assentos"
    ${session_buttons}=    Get WebElements    css:.btn.btn-primary.session-button[href*="/sessions/"]
    ${session_count}=    Get Length    ${session_buttons}
    Should Be True    ${session_count} > 1    Deve haver mais de uma sessão disponível
    
    # Verificar que cada botão contém "Selecionar Assentos"
    FOR    ${button}    IN    @{session_buttons}
        Element Should Contain    ${button}    Selecionar Assentos
    END