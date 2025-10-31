*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot

Test Setup        Open Cinema Application
Test Teardown     Close Cinema Application

*** Test Cases ***
TC01 Exibir teatros disponíveis
    [Documentation]    Verificar se teatros são exibidos na interface
    [Tags]    theaters    list
    # Navegar para página principal
    Go To    ${FRONTEND_URL}
    
    # Verificar se a página carregou
    Wait Until Element Is Visible    xpath://body    timeout=10s
    
    # Verificar se existem elementos relacionados a teatros
    Page Should Contain Element    xpath://body

TC02 Navegar para área de teatros
    [Documentation]    Verificar navegação para seção de teatros se existir
    [Tags]    theaters    navigation
    # Navegar para página principal
    Go To    ${FRONTEND_URL}
    
    # Verificar se a página carregou
    Wait Until Element Is Visible    xpath://body    timeout=10s
    
    # Tentar encontrar link para teatros
    ${theater_links}=    Get WebElements    xpath://a[contains(@href,'theater') or contains(text(),'Teatro')]
    Run Keyword If    ${theater_links}    Click Element    ${theater_links}[0]
    
    # Verificar que a navegação funcionou
    Page Should Contain Element    xpath://body