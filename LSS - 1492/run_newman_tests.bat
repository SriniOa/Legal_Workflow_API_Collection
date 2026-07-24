@echo off
REM ###############################################################################
REM Newman Test Runner Script for PCMS Search Time Entries API (Windows)
REM API Endpoint: POST /v1/time-entries/search
REM Ticket: LSS-1302
REM ###############################################################################

echo ================================================
echo   PCMS Time Entries API - Newman Test Runner
echo ================================================
echo.

REM Configuration
set COLLECTION_FILE=SearchTimeEntries_Postman_Collection.json
set ENVIRONMENT_FILE=SearchTimeEntries_Postman_Environment.json
set REPORT_DIR=newman-reports
set TIMESTAMP=%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%

REM Create reports directory if it doesn't exist
if not exist %REPORT_DIR% mkdir %REPORT_DIR%

REM Check if Newman is installed
newman --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Newman is not installed
    echo Install Newman using: npm install -g newman
    echo Install HTML reporter: npm install -g newman-reporter-htmlextra
    exit /b 1
)

echo [OK] Newman is installed
echo.

REM Validate collection and environment files exist
if not exist %COLLECTION_FILE% (
    echo ERROR: Collection file not found: %COLLECTION_FILE%
    exit /b 1
)

if not exist %ENVIRONMENT_FILE% (
    echo ERROR: Environment file not found: %ENVIRONMENT_FILE%
    exit /b 1
)

echo [OK] Collection file found: %COLLECTION_FILE%
echo [OK] Environment file found: %ENVIRONMENT_FILE%
echo.

echo Starting Newman test execution...
echo.

REM Run Newman with multiple reporters
newman run %COLLECTION_FILE% ^
    -e %ENVIRONMENT_FILE% ^
    --reporters cli,json,htmlextra ^
    --reporter-json-export "%REPORT_DIR%/report_%TIMESTAMP%.json" ^
    --reporter-htmlextra-export "%REPORT_DIR%/report_%TIMESTAMP%.html" ^
    --reporter-htmlextra-title "PCMS Search Time Entries API Test Report" ^
    --reporter-htmlextra-showOnlyFails false ^
    --reporter-htmlextra-darkTheme ^
    --timeout-request 10000 ^
    --delay-request 500 ^
    --color on

set EXIT_CODE=%errorlevel%

echo.
echo ================================================
if %EXIT_CODE% EQU 0 (
    echo [OK] All tests passed successfully!
) else (
    echo [FAIL] Some tests failed. Exit code: %EXIT_CODE%
)
echo ================================================
echo.
echo Reports generated in: %REPORT_DIR%/
echo   - JSON Report: %REPORT_DIR%/report_%TIMESTAMP%.json
echo   - HTML Report: %REPORT_DIR%/report_%TIMESTAMP%.html
echo.

pause
exit /b %EXIT_CODE%
