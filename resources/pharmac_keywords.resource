*** Settings ***
Library    Browser    timeout=30s
Library    String

*** Variables ***
${BROWSER}    chromium
${HEADLESS}    ${False}
${PHARMAC_HOME_URL}    https://pharmac.fi/
${PHARMAC_NOT_FOUND_URL}    https://pharmac.fi/this-page-does-not-exist-404-check
${PHARMAC_SWEDISH_HOME_URL}    https://pharmac.fi/sv/
${PHARMAC_SWEDISH_CONTACT_URL}    https://pharmac.fi/sv/kontakta-oss/
${OMAPRO_PORTAL_URL}    https://portaali.omapro.fi/
${CONTACT_FORM_URL}    https://pharmac.fi/ota-yhteytta/
${CONTACT_URL_FRAGMENT}    /ota-yhteytta/
${CONTACT_PAGE_HEADING}    Kysy lisää palveluistamme ja ota meihin yhteyttä!
${SWEDISH_HOME_HEADING}    Vi hjälper till att främja säker läkemedelsbehandling i vardagen
${CONTACT_PHONE}    (09) 3154 5800
${CONTACT_ADDRESS}    Rajatorpantie 41 C
${REQUIRED_FIELD_ERROR}    Tämä on pakollinen kenttä.
${FINNISH_CONTACT_MENU_LINK}    nav >> role=link[name="Ota yhteyttä"]
${CONTACT_HERO_LINK}    a[href="https://pharmac.fi/ota-yhteytta/"]:visible
${SWEDISH_LANGUAGE_LINK}    a[href*="/sv"] >> visible=true >> nth=0
${OMAPRO_PORTAL_LINK}    css=a[href="https://portaali.omapro.fi/"]:visible
${OMAPRO_WELCOME_HEADING}    Tervetuloa OmaPro Portaaliin
${OMAPRO_LOGIN_BUTTON}    role=button[name="Kirjaudu sisään"]
${NOT_FOUND_HOME_LINK}    role=link[name="Etusivulle"]
${PRIVACY_POLICY_LINK}    text=Tietosuojaseloste
${PRIVACY_POLICY_PDF}    pharmac_tietosuojaseloste_asiakkaille_ja_sidosryhmille.pdf
${OIVAHYMY_REPORT_LINK}    text=Oivahymy-raportti
${OIVAHYMY_REPORT_PDF}    oivaraportti_236656-18-9-2025.pdf
${CONTACT_SECTION_LINK}    a[href="#intro"]
${CONTACT_ADDRESS_LOCATOR}    css=.tt-contact-info li:has-text("Rajatorpantie 41 C")
${CONTACT_INFO_LOCATOR}    css=.tt-contact-info
${NAME_FIELD_LOCATOR}    css=#nf-field-6
${PHONE_FIELD_LOCATOR}    css=#nf-field-8
${MESSAGE_FIELD_LOCATOR}    css=#nf-field-9
${FORM_SUBMIT_BUTTON}    css=#nf-field-11
${NAME_ERROR_LOCATOR}    css=#nf-error-6
${PHONE_ERROR_LOCATOR}    css=#nf-error-8
${MESSAGE_ERROR_LOCATOR}    css=#nf-error-9
${MOBILE_MENU_TOGGLE}    css=a.tt-m-menu-toggle-btn
${MOBILE_PHARMACIES_LINK}    css=nav.tt-main-menu a:has-text("Apteekeille"):visible
${MOBILE_NEWS_LINK}    css=nav.tt-main-menu a:has-text("Ajankohtaista"):visible
${MOBILE_CONTACT_LINK}    css=nav.tt-main-menu a:has-text("Ota yhteyttä"):visible
${MOBILE_SWEDISH_LINK}    css=nav.tt-main-menu a:has-text("Svenska"):visible
${DESKTOP_MAIN_NAV}    css=nav.tt-main-menu
${FIRST_ARTICLE_CARD_LOCATOR}    css=.tt-blog-carousel-item:has(a.tt-btn-link) >> nth=0
${FIRST_ARTICLE_TITLE_LOCATOR}    css=.tt-blog-carousel-item:has(a.tt-btn-link) >> nth=0 >> h2.tt-bci-title
${FIRST_ARTICLE_READ_LINK_LOCATOR}    css=.tt-blog-carousel-item:has(a.tt-btn-link) >> nth=0 >> a.tt-btn-link
${ARTICLE_PAGE_HEADING_LOCATOR}    css=h1.ph-caption-title
${ARTICLE_PAGE_HEADING_TEXT_LOCATOR}    css=h1.ph-caption-title span.ph-appear

*** Keywords ***
Open Pharmac Page
    [Arguments]    ${url}    ${width}    ${height}    ${browser}=${BROWSER}
    New Browser    ${browser}    headless=${HEADLESS}
    New Context    locale=fi-FI
    New Page    ${url}    wait_until=commit
    Set Viewport Size    ${width}    ${height}
    Accept Cookies If Shown

Open Finnish Homepage
    [Arguments]    ${browser}=${BROWSER}
    Open Pharmac Page    ${PHARMAC_HOME_URL}    1280    800    ${browser}

Open Finnish Homepage Without Accepting Cookies
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Context    locale=fi-FI
    New Page    ${PHARMAC_HOME_URL}    wait_until=commit
    Set Viewport Size    1280    800

Open And Validate Finnish Homepage In Browser
    [Arguments]    ${browser}
    Open Finnish Homepage    ${browser}
    Finnish Homepage Should Be Valid

Open Mobile Finnish Homepage
    Open Pharmac Page    ${PHARMAC_HOME_URL}    375    812

Open Swedish Homepage
    Open Pharmac Page    ${PHARMAC_SWEDISH_HOME_URL}    1280    800

Accept Cookies If Shown
    FOR    ${button_name}    IN    Acceptera alla    Tillåt alla    Salli kaikki
        ${button_count}=    Get Element Count    role=button[name="${button_name}"]
        IF    ${button_count} > 0
            Click    role=button[name="${button_name}"]
            BREAK
        END
    END

Finnish Homepage Should Be Valid
    Wait For Elements State    text=Tuomme turvallisen lääkehoidon arjen keskelle.    visible    timeout=30s

Swedish Homepage Should Be Valid
    Wait For Elements State    text=${SWEDISH_HOME_HEADING}    visible    timeout=30s

Open Finnish Contact Page From Desktop Menu
    Wait For Elements State    ${FINNISH_CONTACT_MENU_LINK}    visible    timeout=10s
    Click    ${FINNISH_CONTACT_MENU_LINK}
    Finnish Contact Page Should Be Open

Open Finnish Contact Page From Homepage
    Wait For Elements State    ${CONTACT_HERO_LINK}    visible    timeout=10s
    Click    ${CONTACT_HERO_LINK}

Finnish Contact Page Should Be Open
    Wait For Elements State    text=${CONTACT_PAGE_HEADING}    visible    timeout=30s
    ${url}=    Get Url
    Should Contain    ${url}    ${CONTACT_URL_FRAGMENT}

Open Swedish Contact Page
    Go To    ${PHARMAC_SWEDISH_CONTACT_URL}    wait_until=commit

Switch Site Language To Swedish
    Go To    https://pharmac.fi    wait_until=commit
    Finnish Homepage Should Be Valid
    Wait For Elements State    ${SWEDISH_LANGUAGE_LINK}    visible    timeout=10s
    Click    ${SWEDISH_LANGUAGE_LINK}

Open OmaPro Portal Login Page
    Wait For Elements State    ${OMAPRO_PORTAL_LINK}    visible    timeout=10s
    Click    ${OMAPRO_PORTAL_LINK}
    Switch Page    NEW
    Wait For Elements State    text=${OMAPRO_WELCOME_HEADING}    visible    timeout=30s
    Wait For Elements State    ${OMAPRO_LOGIN_BUTTON}    visible    timeout=10s
    ${url}=    Get Url
    Should Contain    ${url}    ${OMAPRO_PORTAL_URL}

Footer PDF Link Should Open In New Page
    [Arguments]    ${link_locator}    ${expected_filename}
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Scroll To Element    ${link_locator}
    ${link_url}=    Get Attribute    ${link_locator}    href
    ${link_target}=    Get Attribute    ${link_locator}    target
    Should Contain    ${link_url}    ${expected_filename}
    Should Be Equal    ${link_target}    _blank
    Click    ${link_locator}
    Switch Page    NEW

Contact Details Should Be Visible
    Click    ${CONTACT_SECTION_LINK}
    Wait For Elements State    ${CONTACT_ADDRESS_LOCATOR}    visible    timeout=30s
    ${contact_text}=    Get Text    ${CONTACT_INFO_LOCATOR}
    Should Contain    ${contact_text}    ${CONTACT_PHONE}
    Should Contain    ${contact_text}    ${CONTACT_ADDRESS}

Empty Contact Form Should Show Required Field Errors
    Click    ${CONTACT_SECTION_LINK}
    Scroll By    vertical=height
    Wait For Elements State    ${FORM_SUBMIT_BUTTON}    visible    timeout=20s
    Click    ${FORM_SUBMIT_BUTTON}
    Wait For Elements State    css=#nf-error-6:has-text("${REQUIRED_FIELD_ERROR}")    visible    timeout=20s
    ${name_error}=    Get Text    ${NAME_ERROR_LOCATOR}
    ${phone_error}=    Get Text    ${PHONE_ERROR_LOCATOR}
    ${message_error}=    Get Text    ${MESSAGE_ERROR_LOCATOR}
    Should Be Equal    ${name_error}    ${REQUIRED_FIELD_ERROR}
    Should Be Equal    ${phone_error}    ${REQUIRED_FIELD_ERROR}
    Should Be Equal    ${message_error}    ${REQUIRED_FIELD_ERROR}

Open Contact Form For Validation
    Open Pharmac Page    ${CONTACT_FORM_URL}    1280    800
    Finnish Contact Page Should Be Open
    Click    ${CONTACT_SECTION_LINK}
    Scroll By    vertical=height
    Wait For Elements State    ${NAME_FIELD_LOCATOR}    visible    timeout=20s

Nimi Field Should Show Required Error
    [Arguments]    ${value}
    Fill Text    ${NAME_FIELD_LOCATOR}    ${value}
    Click    ${FORM_SUBMIT_BUTTON}
    Wait For Elements State    css=#nf-error-6:has-text("${REQUIRED_FIELD_ERROR}")    visible    timeout=20s
    ${error}=    Get Text    ${NAME_ERROR_LOCATOR}
    Should Be Equal    ${error}    ${REQUIRED_FIELD_ERROR}

Nimi Field Should Not Show Required Error
    [Arguments]    ${value}
    Fill Text    ${NAME_FIELD_LOCATOR}    ${value}
    Click    ${FORM_SUBMIT_BUTTON}
    Wait For Elements State    ${PHONE_ERROR_LOCATOR}    visible    timeout=20s
    Wait For Elements State    ${MESSAGE_ERROR_LOCATOR}    visible    timeout=20s
    Wait For Elements State    ${NAME_ERROR_LOCATOR}    hidden    timeout=5s

Phone Field Should Show Required Error
    [Arguments]    ${valid_name}
    Fill Text    ${NAME_FIELD_LOCATOR}    ${valid_name}
    Fill Text    ${MESSAGE_FIELD_LOCATOR}    Testiviesti
    Submit Form And Check Required Error    ${PHONE_ERROR_LOCATOR}

Message Field Should Show Required Error
    [Arguments]    ${valid_name}
    Fill Text    ${NAME_FIELD_LOCATOR}    ${valid_name}
    Fill Text    ${PHONE_FIELD_LOCATOR}    0401234567
    Submit Form And Check Required Error    ${MESSAGE_ERROR_LOCATOR}

Submit Form And Check Required Error
    [Arguments]    ${error_locator}
    Click    ${FORM_SUBMIT_BUTTON}
    Wait For Elements State    ${error_locator}    visible    timeout=20s
    ${error}=    Get Text    ${error_locator}
    Should Be Equal    ${error}    ${REQUIRED_FIELD_ERROR}

Open Mobile Menu
    Wait For Elements State    ${MOBILE_MENU_TOGGLE}    visible    timeout=10s
    Click    ${MOBILE_MENU_TOGGLE}

Mobile Menu Links Should Be Visible
    Wait For Elements State    ${MOBILE_PHARMACIES_LINK}    visible    timeout=10s
    Wait For Elements State    ${MOBILE_NEWS_LINK}    visible    timeout=10s
    Wait For Elements State    ${MOBILE_CONTACT_LINK}    visible    timeout=10s
    Wait For Elements State    ${MOBILE_SWEDISH_LINK}    visible    timeout=10s

Navigation Item Should Open Expected Page
    [Arguments]    ${menu_label}    ${target_label}    ${expected_heading}
    IF    "${target_label}" == "DIRECT"
        ${target_link}=    Set Variable    ${DESKTOP_MAIN_NAV} a:has-text("${menu_label}")
    ELSE
        Hover    ${DESKTOP_MAIN_NAV} a[href="#"]:has-text("${menu_label}")
        ${target_link}=    Set Variable    ${DESKTOP_MAIN_NAV} a:has-text("${target_label}"):visible
        Wait For Elements State    ${target_link}    visible    timeout=10s
    END
    Click    ${target_link}
    ${heading_locator}=    Set Variable    css=h1:has-text("${expected_heading}")
    Wait For Elements State    ${heading_locator}    visible    timeout=30s

Capture Screenshot On Failure And Close Browser
    Run Keyword If Test Failed    Run Keyword And Ignore Error    Take Screenshot    EMBED
    Close Browser
