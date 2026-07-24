@echo off
REM =============================================================================
REM Newman Test Execution Script for POST /time-entries/allocate-and-post API
REM =============================================================================
REM
REM This script runs the Postman collection using Newman CLI
REM
REM Prerequisites:
REM   1. Node.js installed
REM   2. Newman installed: npm install -g newman
REM   3. Newman HTML Reporter (optional): npm install -g newman-reporter-html
REM   4. Newman HTML Reporter Extra (optional): npm install -g newman-reporter-htmlextra
REM
REM =============================================================================

echo ====================================================================
echo Running POST Time Entries - Allocate and Post API Tests with Newman
echo ====================================================================
echo.

REM Set variables
set COLLECTION=POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json
set ENVIRONMENT=POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json
set TIMESTAMP=%date:~-4,4%%date:~-7,2%%date:~-10,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%
set REPORT_DIR=newman-reports
set REPORT_FILE=%REPORT_DIR%\test-report-%TIMESTAMP%

REM Create reports directory if it doesn't exist
if not exist "%REPORT_DIR%" mkdir "%REPORT_DIR%"

echo Collection: %COLLECTION%
echo Environment: %ENVIRONMENT%
echo Report Directory: %REPORT_DIR%
echo.

REM Check if Newman is installed
where newman >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Newman is not installed!
    echo Please install Newman: npm install -g newman
    echo.
    pause
    exit /b 1
)

echo Newman version:
newman --version
echo.

REM Run Newman with multiple reporters
echo Starting test execution...
echo.

newman run "%COLLECTION%" ^
    --environment "%ENVIRONMENT%" ^
    --reporters cli,json,junit,htmlextra ^
    --reporter-json-export "%REPORT_FILE%.json" ^
    --reporter-junit-export "%REPORT_FILE%.xml" ^
    --reporter-htmlextra-export "%REPORT_FILE%.html" ^
    --reporter-htmlextra-darkTheme ^
    --reporter-htmlextra-title "POST Time Entries API Test Report" ^
    --reporter-htmlextra-showOnlyFails false ^
    --timeout-request 30000 ^
    --delay-request 500 ^
    --bail false ^
    --color on ^
    --verbose

REM Check exit code
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ====================================================================
    echo Test execution completed successfully!
    echo ====================================================================
    echo.
    echo Test Report Generated:
    echo   HTML: %REPORT_FILE%.html
    echo   JSON: %REPORT_FILE%.json
    echo   JUnit XML: %REPORT_FILE%.xml
    echo.
    echo Opening HTML report in default browser...
    start "" "%REPORT_FILE%.html"
) else (
    echo.
    echo ====================================================================
    echo Test execution completed with failures!
    echo ====================================================================
    echo.
    echo Check the reports for details:
    echo   HTML: %REPORT_FILE%.html
    echo   JSON: %REPORT_FILE%.json
    echo   JUnit XML: %REPORT_FILE%.xml
    echo.
)

pause
exit /b %ERRORLEVEL%