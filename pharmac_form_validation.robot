*** Settings ***
Resource    resources/pharmac_keywords.resource
Test Tags    pharmac    pharmac-form-validation
Test Setup    Open Contact Form For Validation
Test Teardown    Capture Screenshot On Failure And Close Browser
Test Template    Nimi Field Should Show Required Error

*** Test Cases ***
Tyhjä nimikenttä    ${EMPTY}
Yksi välilyönti    ${SPACE}
Kaksi välilyöntiä    ${SPACE}${SPACE}
Kolme välilyöntiä    ${SPACE}${SPACE}${SPACE}
