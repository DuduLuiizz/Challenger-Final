*** Settings ***
Library    SeleniumLibrary
Library    RequestsLibrary
Library    Collections
Resource   variables.robot

*** Variables ***
${BROWSER}               chrome
${DEFAULT_TIMEOUT}      20s

*** Keywords ***
Open Cinema Application
    ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    Call Method    ${chrome_options}    add_argument    --no-sandbox
    Call Method    ${chrome_options}    add_argument    --disable-dev-shm-usage
    Open Browser    ${FRONTEND_URL}    ${BROWSER}    options=${chrome_options}
    Maximize Browser Window
    Set Selenium Implicit Wait    ${DEFAULT_TIMEOUT}

Close Cinema Application
    Close All Browsers

Create Session To Backend
    Create Session    backend    http://localhost:3000    verify=True