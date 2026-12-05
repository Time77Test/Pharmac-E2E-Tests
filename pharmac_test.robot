*** Settings ***
Resource    resources/pharmac_keywords.resource
Test Tags    pharmac    pharmac-test
Test Teardown    Capture Screenshot On Failure And Close Browser

*** Test Cases ***
Etusivulta yhteystietoihin
    [Documentation]    Varmistaa etusivun otsikon ja yhteystiedot ylävalikon kautta.
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Open Finnish Contact Page From Desktop Menu
    Contact Details Should Be Visible

Etusivulta yhteystietoihin ruotsiksi
    [Documentation]    Varmistaa ruotsinkielisen etusivun ja yhteystiedot.
    [Tags]    sv
    Open Swedish Homepage
    Swedish Homepage Should Be Valid
    Open Swedish Contact Page
    Contact Details Should Be Visible

Kielen vaihto suomesta ruotsiksi ja yhteystiedot
    [Documentation]    Tarkistaa ruotsinkielisen etusivun ja yhteystietosivun nykyisen sisällön.
    [Tags]    sv    language-switch
    Open Finnish Homepage
    Switch Site Language To Swedish
    Wait For Condition    Url    contains    /sv
    Get Text    body    contains    Apotek
    Open Swedish Contact Page
    Wait For Function    () => document.body.innerText.includes('pharmac@pharmac.fi')    timeout=30s
    Get Text    body    contains    pharmac@pharmac.fi

Evästehyväksyntä säilyy sivun uudelleenlatauksessa
    [Documentation]    Hyväksyy evästeet ja varmistaa, ettei evästeikkuna palaa sivun latautuessa uudelleen.
    Open Finnish Homepage Without Accepting Cookies
    ${cookie_banner_visible}=    Run Keyword And Return Status
    ...    Wait For Elements State    role=region[name="Tämä sivusto käyttää evästeitä"]    visible    timeout=10s
    IF    ${cookie_banner_visible}
        Click    role=button[name="Salli kaikki"]
        Wait For Elements State    role=region[name="Tämä sivusto käyttää evästeitä"]    hidden    timeout=10s
    END
    Reload
    Finnish Homepage Should Be Valid
    Wait For Elements State    role=region[name="Tämä sivusto käyttää evästeitä"]    hidden    timeout=10s

Etusivun HTTP-vastauskoodi on 200
    [Documentation]    Varmistaa Browser-kirjaston Wait For Response -avainsanalla etusivun HTTP-vastauksen.
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Page    about:blank    wait_until=domcontentloaded
    Set Viewport Size    1280    800
    ${response_promise}=    Promise To    Wait For Response    ${PHARMAC_HOME_URL}
    Go To    ${PHARMAC_HOME_URL}    wait_until=domcontentloaded
    ${response}=    Wait For    ${response_promise}
    Should Be Equal As Strings    ${response}[url]    ${PHARMAC_HOME_URL}
    Should Be Equal As Integers    ${response}[status]    200

Etusivun HTTP-vastaus on 200 ilman HTTPS-ohjausta
    [Documentation]    Varmistaa, että HTTP-etusivu palauttaa 200-vastauksen eikä ohjaudu HTTPS:ään.
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Context    locale=fi-FI
    New Page    about:blank    wait_until=domcontentloaded
    Set Viewport Size    1280    800
    ${response_promise}=    Promise To    Wait For Response    http://pharmac.fi/
    Go To    http://pharmac.fi/    wait_until=domcontentloaded    timeout=30s
    ${response}=    Wait For    ${response_promise}
    Should Be Equal As Integers    ${response}[status]    200
    Get Url    should start with    http://

Etusivun latausaika on alle 4000 millisekuntia
    [Documentation]    Mittaa etusivun loadEventEnd-arvon ja varmistaa sen olevan alle neljä sekuntia.
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Wait For Function
    ...    () => performance.getEntriesByType('navigation').length > 0 && performance.getEntriesByType('navigation')[0].loadEventEnd > 0
    ...    timeout=10s
    ${load_time}=    Evaluate JavaScript    ${None}    () => performance.getEntriesByType('navigation')[0].loadEventEnd
    Should Be True    ${load_time} > 0
    Should Be True    ${load_time} < 4000

Tuntematon sivu palauttaa 404 ja tarjoaa linkin etusivulle
    [Documentation]    Varmistaa virhesivun HTTP 404 -vastauksen ja toimivan etusivulinkin.
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Page    about:blank    wait_until=domcontentloaded
    Set Viewport Size    1280    800
    ${response_promise}=    Promise To    Wait For Response    ${PHARMAC_NOT_FOUND_URL}
    Go To    ${PHARMAC_NOT_FOUND_URL}    wait_until=domcontentloaded
    ${response}=    Wait For    ${response_promise}
    Should Be Equal As Strings    ${response}[url]    ${PHARMAC_NOT_FOUND_URL}
    Should Be Equal As Integers    ${response}[status]    404
    Wait For Elements State    ${NOT_FOUND_HOME_LINK}    visible    timeout=30s
    ${home_url}=    Get Attribute    ${NOT_FOUND_HOME_LINK}    href
    Should Be Equal As Strings    ${home_url}    ${PHARMAC_HOME_URL}
    Click    ${NOT_FOUND_HOME_LINK}
    Finnish Homepage Should Be Valid

Näppäimistökohdistus etenee navigaatiolinkkeihin
    [Documentation]    Varmistaa Tab-kohdistuksen näkyvyyden päävalikossa ja H1-otsikon semantiikan.
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Wait For Elements State    ${DESKTOP_MAIN_NAV}    visible    timeout=30s
    ${navigation_focus_count}=    Set Variable    0
    FOR    ${index}    IN RANGE    20
        Keyboard Key    press    Tab
        ${focused_visible_navigation_link}=    Evaluate JavaScript    ${None}
        ...    () => {
        ...        const link = document.querySelector('nav.tt-main-menu a:focus');
        ...        if (!link || !link.matches(':focus-visible')) return false;
        ...        const rect = link.getBoundingClientRect();
        ...        const style = getComputedStyle(link);
        ...        return style.display !== 'none' && style.visibility !== 'hidden' &&
        ...            rect.width > 0 && rect.height > 0 && rect.top < innerHeight && rect.bottom > 0 &&
        ...            rect.left < innerWidth && rect.right > 0;
        ...    }
        IF    ${focused_visible_navigation_link}
            ${navigation_focus_count}=    Evaluate    ${navigation_focus_count} + 1
        END
    END
    Should Be True    ${navigation_focus_count} > 1
    ${heading_count}=    Get Element Count    role=heading[level=1]
    Should Be Equal As Integers    ${heading_count}    1
    ${heading_text}=    Get Text    role=heading[level=1]
    Should Not Be Empty    ${heading_text}

Yhteydenottolomake estää tyhjän lähetyksen
    [Documentation]    Varmistaa, että tyhjän lomakkeen lähetys näyttää pakollisten kenttien virheet.
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Open Finnish Contact Page From Homepage
    Finnish Contact Page Should Be Open
    Empty Contact Form Should Show Required Field Errors

Mobiilivalikko näyttää navigaatiolinkit
    [Documentation]    Avaa mobiilivalikon 375x812-näkymässä ja tarkistaa sen linkit.
    [Tags]    mobile
    Open Mobile Finnish Homepage
    Finnish Homepage Should Be Valid
    Open Mobile Menu
    Mobile Menu Links Should Be Visible

Etusivun näkyvät kuvat ovat latautuneet
    [Documentation]    Varmistaa Evaluate JavaScriptillä, että näkyvät kuvat ovat latautuneet.
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Wait For Function    () => { const imgs = [...document.images].filter(img => img.getClientRects().length > 0 && getComputedStyle(img).display !== 'none' && getComputedStyle(img).visibility !== 'hidden'); return imgs.length > 0 && imgs.every(img => img.complete); }    timeout=30s
    ${image_status}=    Evaluate JavaScript    ${None}
    ...    () => {
    ...        const visibleImages = Array.from(document.images).filter((img) => {
    ...            const style = window.getComputedStyle(img);
    ...            return img.getClientRects().length > 0 &&
    ...                style.display !== "none" &&
    ...                style.visibility !== "hidden";
    ...        });
    ...        return {
    ...            images: visibleImages.map((img) => img.currentSrc || img.src),
    ...            failed: visibleImages
    ...                .filter((img) => img.complete !== true || img.naturalWidth <= 0)
    ...                .map((img) => img.currentSrc || img.src)
    ...        };
    ...    }
    Should Not Be Empty    ${image_status}[images]
    Should Be Empty    ${image_status}[failed]

Ensimmäinen artikkelikortti avaa oikean artikkelin
    [Documentation]    Lukee ensimmäisen artikkelikortin otsikon ja vertaa sitä avatun artikkelin h1-otsikkoon.
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Scroll To    vertical=70%
    Hover    ${FIRST_ARTICLE_CARD_LOCATOR}
    Wait For Elements State    ${FIRST_ARTICLE_TITLE_LOCATOR}    visible    timeout=15s
    ${article_title}=    Get Text    ${FIRST_ARTICLE_TITLE_LOCATOR}
    Wait For Elements State    ${FIRST_ARTICLE_READ_LINK_LOCATOR}    visible    timeout=15s
    Click    ${FIRST_ARTICLE_READ_LINK_LOCATOR}
    Wait For Function    () => location.pathname !== "/"    timeout=30s
    Wait For Elements State    ${ARTICLE_PAGE_HEADING_TEXT_LOCATOR}    visible    timeout=30s
    ${article_heading}=    Get Text    ${ARTICLE_PAGE_HEADING_LOCATOR}
    ${normalized_article_title}=    Strip String    ${article_title}
    ${normalized_article_title}=    Convert To Lower Case    ${normalized_article_title}
    ${normalized_article_heading}=    Strip String    ${article_heading}
    ${normalized_article_heading}=    Convert To Lower Case    ${normalized_article_heading}
    Should Be Equal    ${normalized_article_heading}    ${normalized_article_title}

OmaPro Portaali avaa kirjautumissivun uuteen välilehteen
    [Documentation]    Varmistaa, että OmaPro Portaali avautuu uuteen välilehteen ja kirjautumissivu näkyy.
    Open Finnish Homepage
    Finnish Homepage Should Be Valid
    Open OmaPro Portal Login Page

Tietosuojaseloste avautuu PDF-tiedostona
    [Documentation]    Vierittää alatunnisteeseen ja varmistaa tietosuojaselosteen avautuvan PDF:nä uuteen välilehteen.
    Footer PDF Link Should Open In New Page    ${PRIVACY_POLICY_LINK}    ${PRIVACY_POLICY_PDF}

Oivahymy-raportti avautuu PDF-tiedostona
    [Documentation]    Vierittää alatunnisteeseen ja varmistaa Oivahymy-raportin avautuvan PDF:nä uuteen välilehteen.
    Footer PDF Link Should Open In New Page    ${OIVAHYMY_REPORT_LINK}    ${OIVAHYMY_REPORT_PDF}
