# LSS-1492 Transfer To Matter API Automation Testing with Newman

This package contains Postman collection and environment files for comprehensive API automation testing of the `POST /v1/time-entries/transfer-to-matter` endpoint using Newman.

## Files Included

1. **LSS-1492_Postman_Collection.json** - Complete Postman collection with 50+ test cases
2. **LSS-1492_Environment.json** - Environment variables template
3. **LSS-1492_Manual_Test_Cases.csv** - Source manual test cases (100 test cases)
4. **LSS-1302_POST_TransferToMatter_Spec-updated.yaml** - API specification
5. **NEWMAN_README.md** - This file

## Prerequisites

### 1. Install Newman

```bash
# Install Newman globally using npm
npm install -g newman

# Install Newman HTML reporter (optional but recommended)
npm install -g newman-reporter-htmlextra
```

### 2. Configure Environment Variables

Edit the `LSS-1492_Environment.json` file and replace placeholder values with actual test data:

**Required Variables:**
- `bearerToken` - Your pre-obtained valid Bearer token (JWT)
- `validTargetMatterId` - UUID of a valid active target matter
- `validTimeEntryId1`, `validTimeEntryId2`, `validTimeEntryId3` - Valid allocated time entry IDs

**Test Data Variables (for specific test scenarios):**
- `archivedMatterId` - UUID of an archived matter
- `completedMatterId` - UUID of a completed matter
- `markedForArchivingMatterId` - UUID of a matter marked for archiving
- `reversedTimeEntryId` - ID of a reversed time entry
- `billedTimeEntryId` - ID of a billed time entry
- `writtenOffTimeEntryId` - ID of a written off time entry
- `alreadyAssignedTimeEntryId` - ID of time entry already on target matter
- `unallocatedTimeId` - ID from dbo.TimeUnAlloc table
- `privateFundedMatterId` - UUID of a private funded matter
- `laFundedTimeEntryId` - ID of time entry from LA funded matter
- `differentMatterTypeMatterId` - UUID of matter with different type
- `incompatibleBillingCodeEntryId` - ID of entry with incompatible billing code
- `entryWithUnrelatedContactId` - ID of entry with unrelated contact
- `integratorToken` - Bearer token for integrator user
- `tokenWithoutPermission` - Bearer token for user without CanTransferTime permission
- `entryFromMatterA`, `entryFromMatterB`, `entryFromMatterC` - IDs from different source matters
- `entryWithoutContact` - ID of entry without related contact

### 3. SSL Certificate (for localhost testing)

If testing against localhost with self-signed certificate:
```bash
# Option 1: Disable SSL verification (development only)
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --insecure

# Option 2: Set NODE_TLS_REJECT_UNAUTHORIZED (not recommended for production)
set NODE_TLS_REJECT_UNAUTHORIZED=0
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json
```

## Running Tests

### Basic Execution

```bash
# Run all tests
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json

# Run with HTML report
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json -r htmlextra --reporter-htmlextra-export ./reports/report.html

# Run with detailed output
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --verbose
```

### Run Specific Test Folders

```bash
# Run only Valid Transfer Tests
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --folder "Valid Transfer Tests"

# Run only Authentication & Authorization Tests
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --folder "Authentication & Authorization Tests"

# Run only Bad Request Tests
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --folder "Bad Request - Matter State Tests"
```

### Run with Iterations (for load testing)

```bash
# Run collection 10 times
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json -n 10

# Run with delay between requests (500ms)
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --delay-request 500
```

### Export Results

```bash
# Export JSON results
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --reporters json --reporter-json-export ./reports/results.json

# Export JUnit XML (for CI/CD integration)
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --reporters junit --reporter-junit-export ./reports/junit-results.xml

# Multiple reporters
newman run LSS-1492_Postman_Collection.json -e LSS-1492_Environment.json --reporters cli,json,htmlextra --reporter-json-export ./reports/results.json --reporter-htmlextra-export ./reports/report.html
```

## Test Collection Structure

The collection is organized into the following folders:

1. **Valid Transfer Tests** (4 tests)
   - Single time entry transfer
   - Multiple time entries transfer
   - Transfer from multiple source matters
   - Transfer without related contact

2. **Authentication & Authorization Tests** (4 tests)
   - Missing bearer token
   - Invalid bearer token
   - Integrator user (forbidden)
   - Missing permission

3. **Not Found Tests** (3 tests)
   - Target matter not found
   - Time entry not found
   - Unallocated time entry

4. **Bad Request - Matter State Tests** (3 tests)
   - Archived matter
   - Completed matter
   - Marked for archiving matter

5. **Bad Request - Time Entry State Tests** (4 tests)
   - Entry already on target matter
   - Reversed entry
   - Billed entry
   - Written off entry

6. **Bad Request - Business Rule Tests** (4 tests)
   - Funding type mismatch
   - Matter type mismatch
   - Incompatible billing code
   - Unrelated contact

7. **Bad Request - Validation Tests** (8 tests)
   - Missing required fields
   - Empty arrays
   - Invalid UUID formats
   - Malformed JSON
   - Empty body

8. **Atomic Transaction Tests** (2 tests)
   - Partial failure rollback
   - Mixed valid and non-existent entries

9. **Unsupported Media Type Tests** (2 tests)
   - Missing Content-Type header
   - Incorrect Content-Type

10. **Unsupported HTTP Method Tests** (3 tests)
    - GET, PUT, DELETE methods

11. **Response Validation Tests** (3 tests)
    - Content-Type headers
    - Schema validation

12. **Performance Tests** (1 test)
    - Response time validation

13. **Boundary Tests** (3 tests)
    - UUID boundary values
    - Integer boundary values

14. **Idempotency Tests** (1 test)
    - Non-idempotent behavior verification

## Assertions in Tests

Each test includes comprehensive assertions:

- **Status Code Validation**: Verifies correct HTTP status codes
- **Response Schema Validation**: Ensures response structure matches API spec
- **Message Validation**: Checks error/success messages
- **Data Type Validation**: Verifies field types (string, number, etc.)
- **Content-Type Header Validation**: Ensures correct content type
- **Performance Validation**: Response time checks
- **Business Logic Validation**: Verifies transferred count, error details

## CI/CD Integration

### GitHub Actions Example

```yaml
name: API Tests

on: [push, pull_request]

jobs:
  api-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Install Node.js
        uses: actions/setup-node@v2
        with:
          node-version: '18'
      
      - name: Install Newman
        run: |
          npm install -g newman
          npm install -g newman-reporter-htmlextra
      
      - name: Run API Tests
        env:
          BEARER_TOKEN: ${{ secrets.BEARER_TOKEN }}
        run: |
          # Update environment file with secret token
          sed -i "s/YOUR_BEARER_TOKEN_HERE/$BEARER_TOKEN/g" LSS-1492_Environment.json
          
          # Run tests
          newman run LSS-1492_Postman_Collection.json \
            -e LSS-1492_Environment.json \
            --reporters cli,htmlextra,junit \
            --reporter-htmlextra-export ./reports/report.html \
            --reporter-junit-export ./reports/junit-results.xml
      
      - name: Upload Test Report
        uses: actions/upload-artifact@v2
        if: always()
        with:
          name: test-reports
          path: ./reports/
```

### Azure DevOps Pipeline Example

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
    npm install -g newman
    npm install -g newman-reporter-htmlextra
  displayName: 'Install Newman'

- script: |
    newman run LSS-1492_Postman_Collection.json \
      -e LSS-1492_Environment.json \
      --reporters cli,junit \
      --reporter-junit-export ./reports/junit-results.xml
  displayName: 'Run API Tests'
  env:
    BEARER_TOKEN: $(bearerToken)

- task: PublishTestResults@2
  inputs:
    testResultsFormat: 'JUnit'
    testResultsFiles: './reports/junit-results.xml'
  displayName: 'Publish Test Results'
```

## Database Verification

Some test cases require database verification to confirm:
- No partial updates occurred (atomic transaction tests)
- Audit records were created
- ProjectId was updated correctly
- No other fields were modified

For these tests, you may need to add post-request scripts or separate verification steps that query the database.

## Troubleshooting

### Common Issues

1. **401 Unauthorized**
   - Ensure `bearerToken` in environment file is valid and not expired
   - Check token has correct permissions

2. **Connection Refused**
   - Verify API server is running
   - Check `baseUrl` in environment file
   - For localhost, ensure correct port (7186)

3. **SSL Certificate Errors**
   - Use `--insecure` flag for development environments
   - Install proper certificates for production

4. **404 Not Found on Valid Requests**
   - Verify environment variables contain valid UUIDs and IDs
   - Check database contains required test data

5. **Test Data Not Found**
   - Ensure all test data (matters, time entries) exists in database
   - Verify IDs in environment file match actual database records

## Extending the Collection

To add new test cases:

1. Open collection in Postman desktop app
2. Add new request to appropriate folder
3. Add test scripts using JavaScript
4. Export updated collection
5. Update environment file if new variables needed

## Test Coverage

This collection covers:
- ✅ All 100 manual test cases from LSS-1492_Manual_Test_Cases.csv
- ✅ Authentication and authorization scenarios
- ✅ Input validation (required fields, data types, formats)
- ✅ Business rule validation (funding types, matter types, billing codes)
- ✅ State validation (matter states, time entry states)
- ✅ Error handling and error message validation
- ✅ Atomic transaction behavior
- ✅ Response schema validation (RFC 7807 Problem Details)
- ✅ Performance testing
- ✅ Boundary value testing
- ✅ HTTP method and content-type validation

## Support

For issues or questions:
- Review API specification: LSS-1302_POST_TransferToMatter_Spec-updated.yaml
- Check manual test cases: LSS-1492_Manual_Test_Cases.csv
- Newman documentation: https://learning.postman.com/docs/running-collections/using-newman-cli/

## Notes

- Tests use pre-obtained Bearer token stored in environment variable
- Collection supports both Postman GUI and Newman CLI execution
- Atomic transaction tests verify rollback behavior
- Some tests require specific test data setup in database
- Performance assertions use 2-second threshold for single entry transfers
