# POST /time-entries/allocate-and-post API Test Automation

## Overview
This package contains a comprehensive Postman collection with 50+ automated test cases for the **POST /time-entries/allocate-and-post** API endpoint. The collection is designed to be executed using **Newman** for continuous integration and automated testing.

## 📁 Package Contents

```
LSS - 1539/
├── POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json
├── POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json
├── POST_TimeEntries_AllocateAndPost_TestCases.csv
├── run-newman-tests.bat (Windows)
├── run-newman-tests.sh (Linux/Mac)
└── README_NEWMAN_AUTOMATION.md (this file)
```

## 🎯 Test Coverage

The collection includes **50+ test scenarios** organized into the following categories:

### 1. **Positive Test Cases** (5 tests)
- Single time entry allocation
- Multiple time entries allocation
- Partial success scenarios
- All entries skipped scenario

### 2. **Invalid Request Validation** (13 tests)
- Missing required fields
- Empty arrays
- Invalid data types
- Format validation (UUID, ISO 8601)
- Boundary value testing
- Malformed JSON

### 3. **Business Rule Validation** (3 tests)
- Matter not found
- Matter archived/completed
- Posting date validation

### 4. **Authentication & Authorization** (3 tests)
- Missing authorization
- Invalid token
- Insufficient permissions

### 5. **Content-Type Validation** (3 tests)
- Missing Content-Type header
- Invalid Content-Type
- Content-Type with charset

### 6. **HTTP Method Validation** (4 tests)
- GET, PUT, PATCH, DELETE methods

### 7. **Edge Cases & Boundary Tests** (8 tests)
- Maximum integer values
- Duplicate IDs
- Date/time formats
- UUID variations

### 8. **Response Validation** (2 tests)
- Response schema validation
- Skipped array structure

### 9. **Error Handling** (1 test)
- Rate limiting

### 10. **Integration Tests** (2 tests)
- Mixed valid/invalid entries
- Large array processing

## 🚀 Prerequisites

### 1. Install Node.js
Download and install Node.js from: https://nodejs.org/

Verify installation:
```bash
node --version
npm --version
```

### 2. Install Newman
```bash
npm install -g newman
```

### 3. Install Newman Reporters (Optional but Recommended)
```bash
npm install -g newman-reporter-html
npm install -g newman-reporter-htmlextra
```

Verify installation:
```bash
newman --version
```

## ⚙️ Configuration

### 1. Update Environment Variables

Edit the `POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json` file and update the following variables:

```json
{
  "baseUrl": "https://api.your-domain.com/v1",
  "bearerToken": "your_actual_bearer_token_here",
  "validMatterId": "valid-uuid-of-active-matter",
  "validPostingDate": "2026-06-11T00:00:00Z",
  "validTimeEntryId1": "101",
  "validTimeEntryId2": "102",
  "validTimeEntryId3": "103",
  "archivedMatterId": "uuid-of-archived-matter",
  "completedMatterId": "uuid-of-completed-matter",
  "alreadyPostedEntryId": "200",
  "limitedPermissionToken": "token_with_limited_permissions"
}
```

### 2. Configure Test Data

Ensure you have the following test data in your system:
- Valid unallocated time entries in `dbo.TimeUnAlloc`
- Valid active matters (not archived, not completed)
- Already posted time entries for partial success tests
- Archived/completed matters for business rule validation

## 🏃 Running Tests

### Option 1: Using Pre-built Scripts (Easiest)

#### Windows:
```cmd
run-newman-tests.bat
```

#### Linux/Mac:
```bash
chmod +x run-newman-tests.sh
./run-newman-tests.sh
```

### Option 2: Manual Newman Execution

#### Basic Execution:
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json
```

#### With HTML Report:
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --reporters cli,htmlextra \
  --reporter-htmlextra-export newman-reports/test-report.html
```

#### With Multiple Reporters:
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --reporters cli,json,junit,htmlextra \
  --reporter-json-export newman-reports/test-report.json \
  --reporter-junit-export newman-reports/test-report.xml \
  --reporter-htmlextra-export newman-reports/test-report.html
```

#### Run Specific Folder Only:
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --folder "01 - Positive Test Cases"
```

#### With Iterations (Data-Driven Testing):
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --iteration-data test-data.csv \
  --iteration-count 5
```

### Option 3: Using Postman Application

1. Open Postman application
2. Click **Import** button
3. Import the collection JSON file
4. Import the environment JSON file
5. Select the imported environment from the dropdown
6. Click **Runner** button
7. Select the collection and click **Run**

## 📊 Test Reports

### Report Types Generated:

1. **CLI Report** - Real-time console output
2. **JSON Report** - Machine-readable format for CI/CD integration
3. **JUnit XML Report** - Compatible with Jenkins, Azure DevOps, etc.
4. **HTML Extra Report** - Beautiful, detailed HTML report with charts

### Report Location:
```
newman-reports/
├── test-report-YYYYMMDD_HHMMSS.html
├── test-report-YYYYMMDD_HHMMSS.json
└── test-report-YYYYMMDD_HHMMSS.xml
```

### Opening Reports:
- **HTML Report**: Opens automatically in your default browser
- **Manual**: Navigate to `newman-reports/` folder and open the latest HTML file

## 🔧 Newman Command Options

### Common Options:

| Option | Description | Example |
|--------|-------------|---------|
| `--environment` | Specify environment file | `--environment env.json` |
| `--globals` | Specify global variables | `--globals globals.json` |
| `--iteration-count` | Number of iterations | `--iteration-count 5` |
| `--iteration-data` | CSV/JSON data file | `--iteration-data data.csv` |
| `--folder` | Run specific folder | `--folder "Positive Tests"` |
| `--timeout-request` | Request timeout (ms) | `--timeout-request 30000` |
| `--delay-request` | Delay between requests (ms) | `--delay-request 500` |
| `--bail` | Stop on first failure | `--bail` |
| `--reporters` | Output reporters | `--reporters cli,json,html` |
| `--color` | Colored output | `--color on` |
| `--verbose` | Detailed output | `--verbose` |

### Reporter Options:

#### HTML Extra Reporter:
```bash
--reporter-htmlextra-export report.html
--reporter-htmlextra-darkTheme
--reporter-htmlextra-title "My Test Report"
--reporter-htmlextra-showOnlyFails false
--reporter-htmlextra-logs true
--reporter-htmlextra-testPaging true
```

#### JSON Reporter:
```bash
--reporter-json-export report.json
```

#### JUnit Reporter:
```bash
--reporter-junit-export report.xml
```

## 🔄 CI/CD Integration

### Jenkins Pipeline Example:
```groovy
pipeline {
    agent any
    
    stages {
        stage('Install Dependencies') {
            steps {
                sh 'npm install -g newman newman-reporter-htmlextra'
            }
        }
        
        stage('Run API Tests') {
            steps {
                sh '''
                    newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
                    --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
                    --reporters cli,junit,htmlextra \
                    --reporter-junit-export newman-reports/junit-report.xml \
                    --reporter-htmlextra-export newman-reports/html-report.html
                '''
            }
        }
    }
    
    post {
        always {
            junit 'newman-reports/junit-report.xml'
            publishHTML([
                reportName: 'Newman Report',
                reportDir: 'newman-reports',
                reportFiles: 'html-report.html',
                keepAll: true
            ])
        }
    }
}
```

### GitHub Actions Example:
```yaml
name: API Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v2
    
    - name: Setup Node.js
      uses: actions/setup-node@v2
      with:
        node-version: '18'
    
    - name: Install Newman
      run: |
        npm install -g newman newman-reporter-htmlextra
    
    - name: Run API Tests
      run: |
        newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
          --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
          --reporters cli,junit,htmlextra \
          --reporter-junit-export newman-reports/junit-report.xml \
          --reporter-htmlextra-export newman-reports/html-report.html
    
    - name: Upload Test Results
      uses: actions/upload-artifact@v2
      if: always()
      with:
        name: test-results
        path: newman-reports/
```

### Azure DevOps Pipeline Example:
```yaml
trigger:
- main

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
    newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
      --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
      --reporters cli,junit,htmlextra \
      --reporter-junit-export newman-reports/junit-report.xml \
      --reporter-htmlextra-export newman-reports/html-report.html
  displayName: 'Run API Tests'

- task: PublishTestResults@2
  inputs:
    testResultsFormat: 'JUnit'
    testResultsFiles: '**/junit-report.xml'
  displayName: 'Publish Test Results'

- task: PublishPipelineArtifact@1
  inputs:
    targetPath: 'newman-reports'
    artifact: 'newman-reports'
  displayName: 'Publish Reports'
```

## 📝 Test Case Structure

Each test case includes:

### 1. **Pre-request Scripts** (if needed)
- Setup test data
- Generate dynamic values
- Set environment variables

### 2. **Request Configuration**
- HTTP method
- URL with variables
- Headers
- Request body

### 3. **Test Scripts** (Assertions)
```javascript
pm.test("Status code is 201", function () {
    pm.response.to.have.status(201);
});

pm.test("Response has required fields", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData).to.have.property('message');
    pm.expect(jsonData).to.have.property('allocatedCount');
});

pm.test("Allocated count matches expected", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData.allocatedCount).to.eql(1);
});
```

## 🐛 Troubleshooting

### Issue: Newman not found
**Solution:** Ensure Newman is installed globally
```bash
npm install -g newman
```

### Issue: Environment variables not working
**Solution:** Check that:
1. Environment file is correctly specified
2. Variable names match exactly (case-sensitive)
3. Values are properly quoted in JSON

### Issue: Authentication failures (401)
**Solution:** 
1. Verify `bearerToken` in environment file is valid and not expired
2. Check token has correct format (Bearer token)
3. Ensure token has sufficient permissions

### Issue: Tests timing out
**Solution:** Increase timeout:
```bash
newman run collection.json --timeout-request 60000
```

### Issue: Rate limiting (429)
**Solution:** Add delay between requests:
```bash
newman run collection.json --delay-request 1000
```

### Issue: Some tests fail due to data dependency
**Solution:** 
1. Ensure test data exists in database
2. Run tests in correct order (use folder organization)
3. Create setup scripts to prepare test data

## 📖 Best Practices

### 1. **Environment Management**
- Keep separate environment files for different environments (dev, test, prod)
- Use environment variables for all configurable values
- Never commit sensitive tokens to version control

### 2. **Test Data Management**
- Create dedicated test data that won't interfere with production
- Use unique identifiers for test records
- Clean up test data after execution if needed

### 3. **Assertion Strategy**
- Always check status code first
- Validate response structure
- Verify business logic
- Check response times for performance

### 4. **Execution Strategy**
- Run smoke tests first (critical paths)
- Group related tests in folders
- Use `--bail` flag in CI/CD to fail fast
- Add delays between requests to avoid rate limiting

### 5. **Reporting**
- Generate multiple report formats
- Archive reports for historical comparison
- Integrate with CI/CD dashboards
- Set up notifications for failures

## 🔒 Security Considerations

1. **Token Management**
   - Store tokens in environment variables
   - Use CI/CD secrets for automated runs
   - Rotate tokens regularly
   - Never hardcode tokens in collection

2. **Sensitive Data**
   - Mask sensitive data in logs
   - Use separate test accounts
   - Don't expose production data in tests

3. **Test Isolation**
   - Run tests in isolated test environment
   - Don't run destructive tests against production
   - Implement proper access controls

## 📞 Support

For issues or questions:
1. Check the troubleshooting section above
2. Review Newman documentation: https://www.npmjs.com/package/newman
3. Review Postman documentation: https://learning.postman.com/
4. Contact your QA team or API development team

## 📄 Additional Resources

- **Newman CLI Documentation**: https://learning.postman.com/docs/running-collections/using-newman-cli/command-line-integration-with-newman/
- **Postman Test Scripts**: https://learning.postman.com/docs/writing-scripts/test-scripts/
- **Newman Reporters**: https://learning.postman.com/docs/running-collections/using-newman-cli/newman-built-in-reporters/
- **CI/CD Integration**: https://learning.postman.com/docs/running-collections/using-newman-cli/continuous-integration/

## 📅 Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2026-07-17 | Initial release with 50+ test cases |

---

**Author:** QA Automation Team  
**Last Updated:** July 17, 2026  
**API Version:** v1.0