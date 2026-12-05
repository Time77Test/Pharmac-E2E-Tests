[![Robot Framework Tests](https://github.com/Time77Test/Pharmac-E2E-Tests/actions/workflows/robot-tests.yml/badge.svg)](https://github.com/Time77Test/Pharmac-E2E-Tests/actions/workflows/robot-tests.yml)

# Pharmac Robot Framework Tests

Browser-based end-to-end tests for [pharmac.fi](https://pharmac.fi/), built with Robot Framework and the Browser library (Playwright).

## Project structure

- `resources/pharmac_keywords.resource` contains shared page locators, browser configuration, and reusable page actions and assertions. It follows the Page Object Model by keeping page-specific details out of the test cases.
- `pharmac_test.robot` covers homepage and contact flows, cookies, links and PDFs, page responses, performance, and keyboard accessibility.
- `pharmac_navigation.robot` uses `Test Template` for data-driven navigation checks.
- `pharmac_form_validation.robot` uses `Test Template` to check invalid and empty form inputs.
- `pharmac_cross_browser.robot` uses `Test Template` to validate the homepage in Chromium and Firefox.

The suites include responsive checks for a mobile-sized viewport and accessibility checks for keyboard focus and the semantic page heading. `kokeilua/` and `Q-Factory_test/` contain separate examples and are not included in the Pharmac CI job.

## Requirements

- Python 3.10 or newer
- The packages listed in `requirements.txt`

## Install

Create and activate a virtual environment, then install the Python packages and Playwright browsers:

```shell
python -m venv .venv
```

On Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

On macOS or Linux:

```shell
source .venv/bin/activate
```

Then, on either platform:

```shell
python -m pip install -r requirements.txt
python -m Browser.entry init chromium firefox
```

## Run the Pharmac suites

The local default launches visible Chromium. Run all Pharmac-tagged suites and write the Robot Framework reports to `results/`:

```shell
python -m robot --include pharmac --outputdir results pharmac_test.robot pharmac_navigation.robot pharmac_form_validation.robot pharmac_cross_browser.robot
```

Run headlessly by overriding the shared variable:

```shell
python -m robot --include pharmac --variable HEADLESS:True --outputdir results pharmac_test.robot pharmac_navigation.robot pharmac_form_validation.robot pharmac_cross_browser.robot
```

Open `results/report.html` for the summary and `results/log.html` for the detailed execution log. These generated reports and browser artifacts are excluded from Git.

## Continuous integration

GitHub Actions runs the Pharmac-tagged suites on every push and pull request. The workflow installs the Python dependencies and Playwright browsers, then runs the tests headlessly. Robot Framework reports are uploaded as workflow artifacts, including when a test fails.

The suites exercise the live website, so results depend on its availability and current behavior. The transport-security test also checks for an HSTS header or an HTTP-to-HTTPS redirect; it will fail until the live site provides one of those protections.
