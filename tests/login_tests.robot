*** Settings ***
Documentation       Scénarios de test de connexion - SauceDemo
...                 Site: https://www.saucedemo.com
...                 Framework: Robot Framework + Browser (Playwright)

Library             Browser
Library             Collections

Suite Setup         New Browser    chromium    headless=True
Suite Teardown      Close Browser

*** Variables ***
${URL}              https://www.saucedemo.com
${TIMEOUT}          10s

# Identifiants valides
${VALID_USER}       standard_user
${VALID_PASS}       secret_sauce

# Utilisateurs de test
${LOCKED_USER}      locked_out_user
${PROBLEM_USER}     problem_user
${PERF_USER}        performance_glitch_user

# Sélecteurs
${INPUT_USERNAME}   id=user-name
${INPUT_PASSWORD}   id=password
${BTN_LOGIN}        id=login-button
${ERROR_MSG}        css=[data-test="error"]
${INVENTORY_URL}    https://www.saucedemo.com/inventory.html

*** Test Cases ***

TC01 - Connexion réussie avec utilisateur standard
    [Documentation]    Vérifie qu'un utilisateur valide peut se connecter
    [Tags]             login    smoke    positive
    New Page           ${URL}
    Fill Text          ${INPUT_USERNAME}    ${VALID_USER}
    Fill Text          ${INPUT_PASSWORD}    ${VALID_PASS}
    Click              ${BTN_LOGIN}
    Wait For Elements State    css=.inventory_list    visible    timeout=${TIMEOUT}
    Get Url            ==    ${INVENTORY_URL}
    Take Screenshot    filename=TC01_login_success.png
    [Teardown]         Close Page

TC02 - Échec connexion - mot de passe incorrect
    [Documentation]    Vérifie qu'un mauvais mot de passe affiche une erreur
    [Tags]             login    negative    security
    New Page           ${URL}
    Fill Text          ${INPUT_USERNAME}    ${VALID_USER}
    Fill Text          ${INPUT_PASSWORD}    wrong_password
    Click              ${BTN_LOGIN}
    Wait For Elements State    ${ERROR_MSG}    visible    timeout=${TIMEOUT}
    ${error_text}=     Get Text    ${ERROR_MSG}
    Should Contain     ${error_text}    Username and password do not match
    Take Screenshot    filename=TC02_wrong_password.png
    [Teardown]         Close Page

TC03 - Échec connexion - utilisateur bloqué
    [Documentation]    Vérifie qu'un utilisateur bloqué ne peut pas se connecter
    [Tags]             login    negative    security
    New Page           ${URL}
    Fill Text          ${INPUT_USERNAME}    ${LOCKED_USER}
    Fill Text          ${INPUT_PASSWORD}    ${VALID_PASS}
    Click              ${BTN_LOGIN}
    Wait For Elements State    ${ERROR_MSG}    visible    timeout=${TIMEOUT}
    ${error_text}=     Get Text    ${ERROR_MSG}
    Should Contain     ${error_text}    Sorry, this user has been locked out
    Take Screenshot    filename=TC03_locked_user.png
    [Teardown]         Close Page

TC04 - Échec connexion - champs vides
    [Documentation]    Vérifie qu'un formulaire vide affiche une erreur
    [Tags]             login    negative    validation
    New Page           ${URL}
    Click              ${BTN_LOGIN}
    Wait For Elements State    ${ERROR_MSG}    visible    timeout=${TIMEOUT}
    ${error_text}=     Get Text    ${ERROR_MSG}
    Should Contain     ${error_text}    Username is required
    Take Screenshot    filename=TC04_empty_fields.png
    [Teardown]         Close Page

TC05 - Échec connexion - mot de passe vide
    [Documentation]    Vérifie qu'un mot de passe manquant affiche une erreur
    [Tags]             login    negative    validation
    New Page           ${URL}
    Fill Text          ${INPUT_USERNAME}    ${VALID_USER}
    Click              ${BTN_LOGIN}
    Wait For Elements State    ${ERROR_MSG}    visible    timeout=${TIMEOUT}
    ${error_text}=     Get Text    ${ERROR_MSG}
    Should Contain     ${error_text}    Password is required
    Take Screenshot    filename=TC05_empty_password.png
    [Teardown]         Close Page

TC06 - Connexion utilisateur performance_glitch
    [Documentation]    Vérifie que l'utilisateur avec délai peut se connecter (timeout étendu)
    [Tags]             login    positive    performance
    New Page           ${URL}
    Fill Text          ${INPUT_USERNAME}    ${PERF_USER}
    Fill Text          ${INPUT_PASSWORD}    ${VALID_PASS}
    Click              ${BTN_LOGIN}
    Wait For Elements State    css=.inventory_list    visible    timeout=30s
    Get Url            ==    ${INVENTORY_URL}
    Take Screenshot    filename=TC06_perf_user_login.png
    [Teardown]         Close Page

TC07 - Déconnexion après connexion réussie
    [Documentation]    Vérifie le flux complet connexion puis déconnexion
    [Tags]             login    logout    smoke
    New Page           ${URL}
    Fill Text          ${INPUT_USERNAME}    ${VALID_USER}
    Fill Text          ${INPUT_PASSWORD}    ${VALID_PASS}
    Click              ${BTN_LOGIN}
    Wait For Elements State    css=.inventory_list    visible    timeout=${TIMEOUT}
    # Ouvrir le menu burger
    Click              id=react-burger-menu-btn
    Wait For Elements State    id=logout_sidebar_link    visible    timeout=${TIMEOUT}
    Click              id=logout_sidebar_link
    # Vérifier retour à la page de login
    Wait For Elements State    ${BTN_LOGIN}    visible    timeout=${TIMEOUT}
    Get Url            ==    ${URL}/
    Take Screenshot    filename=TC07_logout_success.png
    [Teardown]         Close Page
