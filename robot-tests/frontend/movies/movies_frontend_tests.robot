*** Settings ***
Resource    ../../resources/common.robot
Resource    ../../resources/variables.robot

Test Setup        Open Cinema Application
Test Teardown     Close Cinema Application

*** Test Cases ***
TC01 Exibir filmes sem identificação
    [Documentation]    Filmes registrados na base, enviar solicitação GET /api/movies
    [Tags]    movies    list
    # Navegar para página principal
    Go To    ${FRONTEND_URL}
    
    # Clicar no link "Filmes em Cartaz"
    Wait Until Element Is Visible    xpath://a[@href="/movies"]    timeout=10s
    Click Link    xpath://a[@href="/movies"]
    
    # Verificar se a página de filmes carregou
    Wait Until Element Is Visible    xpath://div[contains(@class,'movie')]    timeout=10s
    
    # Verificar se filmes são exibidos
    Page Should Contain Element    xpath://div[contains(@class,'movie')]

TC03 Filtrar filmes por categoria
    [Documentation]    Filmes de categorias distintas, enviar GET /api/movies?genre=Action
    [Tags]    movies    filter    genre
    # Navegar para página principal
    Go To    ${FRONTEND_URL}
    
    # Clicar no link "Filmes em Cartaz"
    Wait Until Element Is Visible    xpath://a[@href="/movies"]    timeout=10s
    Click Link    xpath://a[@href="/movies"]
    
    # Aguardar página de filmes carregar
    Wait Until Element Is Visible    xpath://select    timeout=10s
    
    # Selecionar categoria "Action" no dropdown
    Select From List By Value    xpath://select    Action
    
    # Aguardar filtro ser aplicado
    Sleep    2s
    
    # Verificar se filmes são exibidos
    Page Should Contain Element    xpath://div[contains(@class,'movie')]