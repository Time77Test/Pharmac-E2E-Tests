*** Settings ***
Resource    resources/pharmac_keywords.resource
Test Tags    pharmac    pharmac-navigation
Test Setup    Open Finnish Homepage
Test Teardown    Capture Screenshot On Failure And Close Browser
Test Template    Navigation Item Should Open Expected Page

*** Test Cases ***
Apteekeille - Annosjakelupalvelu
    Apteekeille    Annosjakelupalvelu    Pharmac on valtakunnallinen annosjakelun asiantuntija

Hoivalle - Koulutukset
    Hoivalle    Koulutukset    Koulutusta turvallisen lääkehoidon

Kuluttajille - Oma-annospalvelu
    Kuluttajille    Oma-annospalvelu    sujuvuutta

Ajankohtaista
    Ajankohtaista    DIRECT    Siirry tästä lukemaan Pharmacin ajankohtaisia uutisia

Pharmac - Pharmac Finland Oy
    Pharmac    Pharmac Finland Oy    Lääke turvalliseen hoivaan.
