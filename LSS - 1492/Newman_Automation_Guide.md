# Newman API Automation Testing Guide
## PCMS Search Time Entries API (LSS-1302)

**API Endpoint:** `POST /v1/time-entries/search`  
**Version:** 1.0.0  
**Date:** 2026-07-10

---

## Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Installation](#installation)
4. [Configuration](#configuration)
5. [Running Tests](#running-tests)
6. [Test Collection Structure](#test-collection-structure)
7. [Newman CLI Options](#newman-cli-options)
8. [CI/CD Integration](#cicd-integration)
9. [Test Reports](#test-reports)
10. [Troubleshooting](#troubleshooting)

---

## Overview

This package contains a comprehensive Postman collection with **50+ automated test cases** for the PCMS Search Time Entries API endpoint. The tests can be executed using Newman (Postman's command-line collection runner) for automated testing and CI/CD integration.

### Test Coverage

- ✅ **Positive Test Cases**: Valid requests with various filter combinations
- ✅ **Negative Test Cases**: Invalid inputs, validation errors
- ✅ **Authentication Tests**: Missing/invalid tokens, forbidden access
- ✅ **Pagination Tests**: Boundary values, default/custom pagination
- ✅ **Response Validation**: Structure, data types, formats
- ✅ **Edge Cases**: Empty results, non-existent IDs, business logic

### Files Included

```
LSS-1492/
├── SearchTimeEntries_Postman_Collection.json    # Postman collection (50+ tests)
├── SearchTimeEntries_Postman_Environment.json   # Environment variables
├── run_newman_tests.sh                          # Linux/Mac runner script
├── run_newman_tests.bat                         # Windows runner script
├── Newman_Automation_Guide.md                   # This documentation
└── newman-reports/                              # Generated test reports (auto-created)
```

---

## Prerequisites

### Required Software

1. **Node.js** (v14 or higher)
   - Download: https://nodejs.org/
   - Verify: `node --version`

2. **npm** (comes with Node.js)
   - Verify: `npm --version`

3. **Newman** (Postman CLI)
   - Install globally: `npm install -g newman`
   - Verify: `newman --version`

4. **Newman HTML Reporter** (optional but recommended)
   - Install: `npm install -g newman-reporter-htmlextra`

### System Requirements

- **Operating System**: Windows, macOS, or Linux
- **RAM**: Minimum 2 GB
- **Disk Space**: 100 MB for Newman and reports

---

## Installation

### Step 1: Install Node.js and npm

**Windows:**
1. Download Node.js installer from https://nodejs.org/
2. Run installer and follow prompts
3. Verify installation: Open Command Prompt and run `node --version`

**macOS (using Homebrew):**
```bash
brew install node
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt update
sudo apt install nodejs npm
```

### Step 2: Install Newman

```bash
# Install Newman globally
npm install -g newman

# Verify installation
newman --version
```

### Step 3: Install Newman HTML Reporter (Optional)

```bash
# Install HTML Extra reporter for enhanced reports
npm install -g newman-reporter-htmlextra

# Verify installation
npm list -g newman-reporter-htmlextra
```

---

## Configuration

### 1. Configure Environment Variables

Edit the `SearchTimeEntries_Postman_Environment.json` file:

```json
{
  "values": [
    {
      "key": "tenant",
      "value": "demo",                    // ← Update your tenant identifier
      "enabled": true
    },
    {
      "key": "baseUrl",
      "value": "https://demo.pcms.oneadvancedlegal.com",  // ← Update base URL
      "enabled": true
    },
    {
      "key": "bearerToken",
      "value": "YOUR_BEARER_TOKEN_HERE",  // ← **REQUIRED: Add your JWT token**
      "type": "secret",
      "enabled": true
    },
    {
      "key": "integratorToken",
      "value": "INTEGRATOR_TOKEN_HERE",   // ← For 403 Forbidden tests
      "enabled": true
    },
    {
      "key": "validFeeEarnerId",
      "value": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",  // ← Valid fee earner GUID
      "enabled": true
    },
    {
      "key": "validMatterId",
      "value": "b2c3d4e5-f6a7-8901-bcde-f12345678901",  // ← Valid matter GUID
      "enabled": true
    }
  ]
}
```

### 2. Obtain Bearer Token

**Option A: Using Postman**
1. Open Postman
2. Set up authentication request to your identity provider
3. Copy the JWT token from response
4. Paste into environment file

**Option B: Using curl**
```bash
# Example authentication request (adjust for your IdP)
curl -X POST https://your-idp.com/token \
  -H "Content-Type: application/json" \
  -d '{"username":"user","password":"pass"}' \
  | jq -r '.access_token'
```

### 3. Update Test Data

Replace `validFeeEarnerId` and `validMatterId` with actual GUIDs from your test environment:

```bash
# Find valid IDs in your test environment
# Example queries to get valid test data
```

---

## Running Tests

### Option 1: Using Runner Scripts (Recommended)

**Windows:**
```cmd
run_newman_tests.bat
```

**Linux/Mac:**
```bash
chmod +x run_newman_tests.sh
./run_newman_tests.sh
```

### Option 2: Manual Newman Command

**Basic Run:**
```bash
newman run SearchTimeEntries_Postman_Collection.json \
    -e SearchTimeEntries_Postman_Environment.json
```

**With All Reporters:**
```bash
newman run SearchTimeEntries_Postman_Collection.json \
    -e SearchTimeEntries_Postman_Environment.json \
    --reporters cli,json,htmlextra \
    --reporter-json-export newman-reports/report.json \
    --reporter-htmlextra-export newman-reports/report.html \
    --reporter-htmlextra-darkTheme \
    --delay-request 500 \
    --timeout-request 10000
```

### Option 3: Run Specific Folder

```bash
# Run only Positive Test Cases
newman run SearchTimeEntries_Postman_Collection.json \
    -e SearchTimeEntries_Postman_Environment.json \
    --folder "Positive Test Cases"

# Run only Pagination Tests
newman run SearchTimeEntries_Postman_Collection.json \
    -e SearchTimeEntries_Postman_Environment.json \
    --folder "Pagination Tests"
```

### Option 4: Run with Environment Variables Override

```bash
newman run SearchTimeEntries_Postman_Collection.json \
    -e SearchTimeEntries_Postman_Environment.json \
    --env-var "bearerToken=YOUR_NEW_TOKEN" \
    --env-var "tenant=production"
```

---

## Test Collection Structure

The Postman collection is organized into **7 main folders**:

### 1. Positive Test Cases (8 tests)
- TC_STE_001: Search by Fee Earner ID
- TC_STE_002: Search by Matter ID
- TC_STE_003: Search by Both IDs
- TC_STE_004: Status Filter - Posted
- TC_STE_005: Status Filter - Unposted
- TC_STE_006: Status Filter - Unallocated
- TC_STE_007: ChargeableType - Chargeable
- TC_STE_008: ChargeableType - NonChargeable

### 2. Pagination Tests (6 tests)
- TC_STE_011: Default Values (offset=0, limit=20)
- TC_STE_012: Custom offset and limit
- TC_STE_013: Minimum Limit (limit=1)
- TC_STE_014: Maximum Limit (limit=100)
- TC_STE_017: hasMore Flag Validation
- TC_STE_025: Totals Aggregation Across Pages

### 3. Negative Test Cases - Validation Errors (10 tests)
- TC_STE_027: Missing Both IDs (400)
- TC_STE_028: Invalid Date Range (400)
- TC_STE_029: Negative offset (400)
- TC_STE_031: Zero limit (400)
- TC_STE_033: Limit exceeds maximum (400)
- TC_STE_038: Invalid UUID Format (400)
- TC_STE_040: Empty GUID (400)
- TC_STE_044: Invalid status enum (400)
- TC_STE_045: Invalid chargeableType enum (400)

### 4. Negative Test Cases - Authentication & Authorization (3 tests)
- TC_STE_047: Missing Authorization Header (401)
- TC_STE_048: Invalid/Malformed Token (401)
- TC_STE_051: Integrator Role Forbidden (403)

### 5. Negative Test Cases - Content Type (2 tests)
- TC_STE_052: No Content-Type Header (415)
- TC_STE_053: application/xml Content-Type (415)

### 6. Negative Test Cases - HTTP Methods (3 tests)
- TC_STE_066: GET Method Not Allowed (405)
- TC_STE_067: PUT Method Not Allowed (405)
- TC_STE_068: DELETE Method Not Allowed (405)

### 7. Response Validation Tests (6 tests)
- TC_STE_024: Response Structure Validation
- TC_STE_090: UUID Format Validation
- TC_STE_091: ISO 8601 Date Format
- TC_STE_099: FeeEarnerDto Structure
- TC_STE_081: Success Response Content-Type
- TC_STE_082: Error Response Content-Type

### 8. Edge Cases & Business Logic (3 tests)
- TC_STE_026: Empty Result Set
- TC_STE_070: Non-Existent feeEarnerId
- TC_STE_116: Units Calculation Consistency

---

## Newman CLI Options

### Common Options

```bash
newman run <collection> [options]
```

| Option | Description | Example |
|--------|-------------|---------|
| `-e, --environment` | Environment file path | `-e environment.json` |
| `-g, --globals` | Global variables file | `-g globals.json` |
| `--folder` | Run specific folder | `--folder "Positive Test Cases"` |
| `-r, --reporters` | Reporters to use | `-r cli,json,htmlextra` |
| `--delay-request` | Delay between requests (ms) | `--delay-request 500` |
| `--timeout-request` | Request timeout (ms) | `--timeout-request 10000` |
| `-n, --iteration-count` | Number of iterations | `-n 5` |
| `--bail` | Stop on first failure | `--bail` |
| `--color` | Enable colored output | `--color on` |
| `--env-var` | Override environment variable | `--env-var "key=value"` |

### Reporter Options

**CLI Reporter:**
```bash
--reporter-cli-no-summary        # Hide summary
--reporter-cli-no-failures       # Hide failures
--reporter-cli-no-assertions     # Hide assertions
```

**JSON Reporter:**
```bash
--reporter-json-export report.json
```

**HTML Extra Reporter:**
```bash
--reporter-htmlextra-export report.html
--reporter-htmlextra-darkTheme
--reporter-htmlextra-title "Custom Title"
--reporter-htmlextra-showOnlyFails false
--reporter-htmlextra-testPaging true
--reporter-htmlextra-browserTitle "Test Report"
```

---

## CI/CD Integration

### Jenkins Pipeline

```groovy
pipeline {
    agent any
    
    environment {
        BEARER_TOKEN = credentials('pcms-bearer-token')
    }
    
    stages {
        stage('Setup') {
            steps {
                sh 'npm install -g newman newman-reporter-htmlextra'
            }
        }
        
        stage('Run API Tests') {
            steps {
                sh """
                    newman run SearchTimeEntries_Postman_Collection.json \
                        -e SearchTimeEntries_Postman_Environment.json \
                        --env-var "bearerToken=${BEARER_TOKEN}" \
                        --reporters cli,json,htmlextra \
                        --reporter-json-export newman-reports/report.json \
                        --reporter-htmlextra-export newman-reports/report.html \
                        --bail
                """
            }
        }
        
        stage('Publish Reports') {
            steps {
                publishHTML([
                    reportDir: 'newman-reports',
                    reportFiles: 'report.html',
                    reportName: 'Newman Test Report'
                ])
            }
        }
    }
    
    post {
        always {
            archiveArtifacts artifacts: 'newman-reports/**', allowEmptyArchive: true
        }
    }
}
```

### GitHub Actions

```yaml
name: API Tests

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]
  schedule:
    - cron: '0 2 * * *'  # Run daily at 2 AM

jobs:
  api-tests:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v3
    
    - name: Setup Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '18'
    
    - name: Install Newman
      run: |
        npm install -g newman newman-reporter-htmlextra
    
    - name: Run API Tests
      env:
        BEARER_TOKEN: ${{ secrets.PCMS_BEARER_TOKEN }}
      run: |
        newman run SearchTimeEntries_Postman_Collection.json \
          -e SearchTimeEntries_Postman_Environment.json \
          --env-var "bearerToken=$BEARER_TOKEN" \
          --reporters cli,json,htmlextra \
          --reporter-json-export newman-reports/report.json \
          --reporter-htmlextra-export newman-reports/report.html
    
    - name: Upload Test Reports
      if: always()
      uses: actions/upload-artifact@v3
      with:
        name: newman-reports
        path: newman-reports/
```

### GitLab CI

```yaml
stages:
  - test

api-tests:
  stage: test
  image: node:18-alpine
  
  before_script:
    - npm install -g newman newman-reporter-htmlextra
  
  script:
    - |
      newman run SearchTimeEntries_Postman_Collection.json \
        -e SearchTimeEntries_Postman_Environment.json \
        --env-var "bearerToken=$BEARER_TOKEN" \
        --reporters cli,json,htmlextra \
        --reporter-json-export newman-reports/report.json \
        --reporter-htmlextra-export newman-reports/report.html
  
  artifacts:
    when: always
    paths:
      - newman-reports/
    reports:
      junit: newman-reports/report.json
  
  only:
    - main
    - develop
```

### Azure DevOps

```yaml
trigger:
  - main
  - develop

pool:
  vmImage: 'ubuntu-latest'

steps:
- task: NodeTool@0
  inputs:
    versionSpec: '18.x'
  displayName: 'Install Node.js'

- script: |
    npm install -g newman newman-reporter-htmlextra
  displayName: 'Install Newman'

- script: |
    newman run SearchTimeEntries_Postman_Collection.json \
      -e SearchTimeEntries_Postman_Environment.json \
      --env-var "bearerToken=$(BEARER_TOKEN)" \
      --reporters cli,json,htmlextra \
      --reporter-json-export $(Build.ArtifactStagingDirectory)/report.json \
      --reporter-htmlextra-export $(Build.ArtifactStagingDirectory)/report.html
  displayName: 'Run API Tests'
  env:
    BEARER_TOKEN: $(bearerToken)

- task: PublishTestResults@2
  condition: always()
  inputs:
    testResultsFormat: 'JUnit'
    testResultsFiles: '$(Build.ArtifactStagingDirectory)/report.json'
  displayName: 'Publish Test Results'

- task: PublishBuildArtifacts@1
  condition: always()
  inputs:
    PathtoPublish: '$(Build.ArtifactStagingDirectory)'
    ArtifactName: 'newman-reports'
  displayName: 'Publish Newman Reports'
```

---

## Test Reports

### Report Types

Newman generates three types of reports:

#### 1. CLI Report (Console Output)
- Real-time test execution status
- Pass/Fail counts
- Failed assertion details
- Execution time

#### 2. JSON Report
- Machine-readable format
- Detailed execution data
- Test metrics and timings
- Integration with CI/CD tools

#### 3. HTML Extra Report (Recommended)
- Beautiful, interactive HTML report
- Dark/Light theme support
- Test execution timeline
- Request/Response details
- Failure screenshots
- Test metrics and charts

### Sample HTML Report Features

- **Summary Dashboard**: Total tests, passed, failed, skipped
- **Test Breakdown**: By folder/request with pass rates
- **Request Details**: Headers, body, response
- **Assertions**: All assertions with pass/fail status
- **Performance Metrics**: Response times, test duration
- **Filters**: Show only failures, search functionality

### Viewing Reports

**HTML Report:**
```bash
# Open in default browser (Windows)
start newman-reports/report.html

# Open in default browser (Mac)
open newman-reports/report.html

# Open in default browser (Linux)
xdg-open newman-reports/report.html
```

**JSON Report Analysis:**
```bash
# Pretty print JSON
cat newman-reports/report.json | jq '.'

# Extract summary
cat newman-reports/report.json | jq '.run.stats'

# List failed tests
cat newman-reports/report.json | jq '.run.executions[] | select(.assertions[].error != null)'
```

---

## Troubleshooting

### Issue: Newman not found

**Problem:**
```
'newman' is not recognized as an internal or external command
```

**Solution:**
```bash
# Install Newman globally
npm install -g newman

# Verify installation
newman --version

# If still not found, check npm global path
npm config get prefix
# Add the bin directory to your PATH environment variable
```

### Issue: Bearer Token Expired (401)

**Problem:**
```
401 Unauthorised - Invalid or missing authentication
```

**Solution:**
1. Obtain a fresh JWT token from your identity provider
2. Update `bearerToken` in environment file
3. Run tests again

```bash
# Or override token via CLI
newman run collection.json -e environment.json --env-var "bearerToken=NEW_TOKEN"
```

### Issue: SSL Certificate Error

**Problem:**
```
Error: unable to verify the first certificate
```

**Solution:**
```bash
# Disable SSL verification (NOT recommended for production)
newman run collection.json \
    -e environment.json \
    --insecure

# Or set environment variable
export NODE_TLS_REJECT_UNAUTHORIZED=0
```

### Issue: Connection Timeout

**Problem:**
```
Error: ESOCKETTIMEDOUT
```

**Solution:**
```bash
# Increase timeout values
newman run collection.json \
    -e environment.json \
    --timeout-request 30000 \
    --timeout-script 30000
```

### Issue: Rate Limiting (429)

**Problem:**
```
429 Too Many Requests
```

**Solution:**
```bash
# Add delay between requests
newman run collection.json \
    -e environment.json \
    --delay-request 1000  # 1 second delay
```

### Issue: Invalid Environment Variables

**Problem:**
```
{{variableName}} not replaced in request
```

**Solution:**
1. Check environment file JSON syntax
2. Ensure variable names match exactly (case-sensitive)
3. Verify environment file is loaded with `-e` flag
4. Check variable is enabled in environment file

```json
{
  "key": "variableName",
  "value": "actualValue",
  "enabled": true  // ← Must be true
}
```

### Issue: Collection Import Errors

**Problem:**
```
Error parsing collection file
```

**Solution:**
1. Validate JSON syntax using online validator
2. Check file encoding (should be UTF-8)
3. Re-export collection from Postman
4. Remove BOM (Byte Order Mark) if present

### Common Test Failures

**404 Not Found:**
- Check `baseUrl` in environment file
- Verify tenant identifier is correct
- Ensure API endpoint path is correct

**400 Bad Request:**
- Verify `validFeeEarnerId` and `validMatterId` exist in test environment
- Check request body JSON format
- Validate UUID formats

**403 Forbidden:**
- Ensure user has proper permissions
- Verify using non-Integrator user token
- Check authentication context

---

## Best Practices

### 1. Token Management
- Store tokens as **secret** environment variables
- Rotate tokens regularly
- Never commit tokens to version control
- Use CI/CD secrets management

### 2. Test Data Management
- Use dedicated test data in test environment
- Create data setup scripts
- Clean up test data after execution
- Document test data requirements

### 3. Performance
- Use `--delay-request` to avoid rate limiting
- Set appropriate timeouts
- Run tests during off-peak hours
- Monitor API performance metrics

### 4. Maintenance
- Update collection when API changes
- Review and update test data regularly
- Keep Newman and reporters updated
- Document test case modifications

### 5. Reporting
- Archive test reports for compliance
- Set up automated report delivery
- Configure failure notifications
- Track test metrics over time

---

## Additional Resources

### Official Documentation
- **Newman Documentation**: https://www.npmjs.com/package/newman
- **Postman Learning Center**: https://learning.postman.com/
- **Newman Reporters**: https://www.npmjs.com/search?q=newman-reporter

### Community Resources
- **Postman Community**: https://community.postman.com/
- **Newman GitHub**: https://github.com/postmanlabs/newman
- **Stack Overflow**: https://stackoverflow.com/questions/tagged/newman

### Support
- **API Documentation**: Refer to LSS-1302 OpenAPI specification
- **Technical Support**: Contact OneAdvanced API team
- **Issues**: Report bugs via your project's issue tracker

---

## Version History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0.0 | 2026-07-10 | QA Team | Initial release with 50+ test cases |

---

**End of Documentation**
