*** Settings ***
Resource    resources/pharmac_keywords.resource
Test Tags    pharmac    pharmac-cross-browser
Test Teardown    Capture Screenshot On Failure And Close Browser
Test Template    Open And Validate Finnish Homepage In Browser

*** Test Cases ***
Etusivu Chromiumilla
    chromium

Etusivu Firefoxilla
    firefox
