*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot

Test Setup        Open Cinema Application
Test Teardown     Close Cinema Application

*** Test Cases ***
TC01 Acessar perfil do usuário
    [Documentation]    Verificar se usuário consegue acessar área de perfil
    [Tags]    users    profile    access
    # Fazer login
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${ADMIN_EMAIL}
    Input Text    id:password    ${ADMIN_PASSWORD}
    Click Button    xpath://button[@type='submit']
    
    # Clicar no link "Perfil"
    Wait Until Element Is Visible    xpath://a[contains(text(),'Perfil')]    timeout=10s
    Click Link    xpath://a[contains(text(),'Perfil')]
    
    # Verificar se chegou na página de perfil
    Wait Until Element Is Visible    xpath://*[contains(text(),'Informações Pessoais')]    timeout=10s

TC02 Visualizar informações pessoais
    [Documentation]    Verificar se informações do usuário são exibidas
    [Tags]    users    profile    info
    # Fazer login
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${ADMIN_EMAIL}
    Input Text    id:password    ${ADMIN_PASSWORD}
    Click Button    xpath://button[@type='submit']
    
    # Navegar para perfil
    Wait Until Element Is Visible    xpath://a[contains(text(),'Perfil')]    timeout=10s
    Click Link    xpath://a[contains(text(),'Perfil')]
    
    # Verificar se informações são exibidas
    Wait Until Element Is Visible    xpath://*[contains(text(),'Nome Completo')]    timeout=10s
    Wait Until Element Is Visible    xpath://*[contains(text(),'E-mail')]    timeout=10s

TC03 Acessar área de alteração de senha
    [Documentation]    Verificar se área de alteração de senha está acessível
    [Tags]    users    password    change
    # Fazer login
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${ADMIN_EMAIL}
    Input Text    id:password    ${ADMIN_PASSWORD}
    Click Button    xpath://button[@type='submit']
    
    # Navegar para perfil
    Wait Until Element Is Visible    xpath://a[contains(text(),'Perfil')]    timeout=10s
    Click Link    xpath://a[contains(text(),'Perfil')]
    
    # Verificar se seção de alteração de senha existe
    Wait Until Element Is Visible    xpath://*[contains(text(),'Alterar Senha')]    timeout=10s

TC04 Verificar campos de alteração de senha
    [Documentation]    Verificar se campos de senha estão presentes
    [Tags]    users    password    fields
    # Fazer login
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${ADMIN_EMAIL}
    Input Text    id:password    ${ADMIN_PASSWORD}
    Click Button    xpath://button[@type='submit']
    
    # Navegar para perfil
    Wait Until Element Is Visible    xpath://a[contains(text(),'Perfil')]    timeout=10s
    Click Link    xpath://a[contains(text(),'Perfil')]
    
    # Verificar campos de senha
    Wait Until Element Is Visible    xpath://input[@placeholder='Digite sua senha atual']    timeout=10s
    Wait Until Element Is Visible    xpath://input[@placeholder='Digite a nova senha']    timeout=10s
    Wait Until Element Is Visible    xpath://input[@placeholder='Confirme a nova senha']    timeout=10s

TC05 Verificar navegação no menu do usuário
    [Documentation]    Verificar se menu de usuário logado funciona
    [Tags]    users    navigation    menu
    # Fazer login
    Go To    ${FRONTEND_URL}/login
    Wait Until Element Is Visible    id:email
    Input Text    id:email    ${ADMIN_EMAIL}
    Input Text    id:password    ${ADMIN_PASSWORD}
    Click Button    xpath://button[@type='submit']
    
    # Verificar se menu de usuário está visível
    Wait Until Element Is Visible    xpath://a[contains(text(),'Perfil')]    timeout=10s
    
    # Verificar links do menu
    Page Should Contain Element    xpath://a[contains(text(),'Perfil')]
    Page Should Contain Element    xpath://a[contains(text(),'Minhas Reservas')]