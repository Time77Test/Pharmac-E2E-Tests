*** Settings ***
Resource    resources/pharmac_keywords.resource
Test Tags    pharmac    pharmac-form-validation
Test Setup    Open Contact Form For Validation
Test Teardown    Capture Screenshot On Failure And Close Browser
Test Template    Nimi Field Should Show Required Error

*** Test Cases ***
Tyhjä nimikenttä    ${EMPTY}
Yksi välilyönti    ${SPACE}

Kelvollinen nimi ei näytä pakollisen kentän virhettä
    [Template]    Nimi Field Should Not Show Required Error
    Aino Aalto

Puhelin on pakollinen kun muut kentät on täytetty
    [Template]    Phone Field Should Show Required Error
    Aino Aalto

Viesti on pakollinen kun muut kentät on täytetty
    [Template]    Message Field Should Show Required Error
    Aino Aalto
