# Newman Quick Reference Card
## PCMS Search Time Entries API Automation

---

## Quick Start

```bash
# 1. Install Newman
npm install -g newman newman-reporter-htmlextra

# 2. Configure environment file (update bearerToken)
# Edit: SearchTimeEntries_Postman_Environment.json

# 3. Run tests
./run_newman_tests.sh  # Linux/Mac
run_newman_tests.bat   # Windows
```

---

## Essential Commands

### Basic Execution
```bash
# Run all tests
newman run SearchTimeEntries_Postman_Collection.json \
    -e SearchTimeEntries_Postman_Environment.json

# Run with HTML report
newman run SearchTimeEntries_Postman_Collection.json \
    -e SearchTimeEntries_Postman_Environment.json \
    -r htmlextra \
    --reporter-htmlextra-export report.html
```

### Run Specific Tests
```bash
# Run specific folder
newman run collection.json -e env.json --folder "Positive Test Cases"

# Run single request
newman run collection.json -e env.json --folder "Positive Test Cases/TC_STE_001"
```

### Override Variables
```bash
# Override environment variable
newman run collection.json -e env.json \
    --env-var "bearerToken=NEW_TOKEN" \
    --env-var "tenant=demo"

# Multiple iterations
newman run collection.json -e env.json -n 5
```

---

## Common Options

| Option | Description | Example |
|--------|-------------|---------|
| `-e` | Environment file | `-e env.json` |
| `-r` | Reporters | `-r cli,json,htmlextra` |
| `--folder` | Run specific folder | `--folder "Pagination Tests"` |
| `-n` | Iterations | `-n 3` |
| `--delay-request` | Delay (ms) | `--delay-request 500` |
| `--timeout-request` | Timeout (ms) | `--timeout-request 10000` |
| `--bail` | Stop on failure | `--bail` |
| `--env-var` | Override variable | `--env-var "key=value"` |
| `--insecure` | Skip SSL verification | `--insecure` |

---

## Reporter Options

### CLI Reporter
```bash
# Minimal output
newman run collection.json -e env.json --reporter-cli-no-summary

# No colors
newman run collection.json -e env.json --color off
```

### JSON Reporter
```bash
newman run collection.json -e env.json \
    -r json \
    --reporter-json-export results.json
```

### HTML Extra Reporter
```bash
newman run collection.json -e env.json \
    -r htmlextra \
    --reporter-htmlextra-export report.html \
    --reporter-htmlextra-darkTheme \
    --reporter-htmlextra-title "API Test Report" \
    --reporter-htmlextra-showOnlyFails false
```

### Multiple Reporters
```bash
newman run collection.json -e env.json \
    -r cli,json,htmlextra \
    --reporter-json-export report.json \
    --reporter-htmlextra-export report.html
```

---

## Test Folders in Collection

| Folder | Tests | Purpose |
|--------|-------|---------|
| Positive Test Cases | 8 | Valid requests with various filters |
| Pagination Tests | 6 | Pagination boundary and logic |
| Negative - Validation | 10 | 400 Bad Request scenarios |
| Negative - Auth | 3 | 401/403 authentication failures |
| Negative - Content Type | 2 | 415 Unsupported Media Type |
| Negative - HTTP Methods | 3 | 405 Method Not Allowed |
| Response Validation | 6 | Structure and format validation |
| Edge Cases | 3 | Business logic edge cases |

---

## Environment Variables

Required variables in `SearchTimeEntries_Postman_Environment.json`:

```json
{
  "tenant": "demo",
  "baseUrl": "https://demo.pcms.oneadvancedlegal.com",
  "bearerToken": "YOUR_JWT_TOKEN_HERE",          // ← REQUIRED
  "integratorToken": "INTEGRATOR_TOKEN_HERE",
  "validFeeEarnerId": "guid-here",               // ← Update with valid GUID
  "validMatterId": "guid-here"                   // ← Update with valid GUID
}
```

---

## Troubleshooting

### Newman Not Found
```bash
npm install -g newman
export PATH="$PATH:$(npm config get prefix)/bin"
```

### 401 Unauthorized
```bash
# Update bearer token in environment file or override:
newman run collection.json -e env.json --env-var "bearerToken=NEW_TOKEN"
```

### SSL Certificate Error
```bash
# Disable SSL verification (dev/test only):
newman run collection.json -e env.json --insecure
```

### Connection Timeout
```bash
# Increase timeout:
newman run collection.json -e env.json --timeout-request 30000
```

### Rate Limiting (429)
```bash
# Add delay between requests:
newman run collection.json -e env.json --delay-request 1000
```

---

## CI/CD Integration Examples

### Jenkins
```groovy
sh "newman run collection.json -e env.json --bail"
```

### GitHub Actions
```yaml
- run: newman run collection.json -e env.json --bail
  env:
    BEARER_TOKEN: ${{ secrets.BEARER_TOKEN }}
```

### GitLab CI
```yaml
script:
  - newman run collection.json -e env.json --bail
```

---

## Analyzing Results

### View HTML Report
```bash
# Windows
start newman-reports/report.html

# Mac
open newman-reports/report.html

# Linux
xdg-open newman-reports/report.html
```

### Parse JSON Report
```bash
# Summary
cat report.json | jq '.run.stats'

# Failed tests
cat report.json | jq '.run.executions[] | select(.assertions[].error != null)'

# Response times
cat report.json | jq '.run.executions[].response.responseTime'
```

---

## Pro Tips

1. **Use --bail flag** in CI/CD to fail fast
2. **Add --delay-request** to avoid rate limiting
3. **Store tokens as secrets** in CI/CD
4. **Generate HTML reports** for better visibility
5. **Use specific folders** to run subset of tests
6. **Archive reports** for compliance and tracking
7. **Set timeouts** based on API SLA
8. **Monitor trends** in test execution time

---

## Key Test Cases

### Must-Pass Tests
- TC_STE_001: Basic search by Fee Earner ID
- TC_STE_027: Missing required fields (400)
- TC_STE_047: Missing authorization (401)
- TC_STE_024: Response structure validation

### Critical Business Logic
- TC_STE_025: Totals aggregation across pages
- TC_STE_116: Units calculation consistency
- TC_STE_017: Pagination hasMore flag

---

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | All tests passed |
| 1 | Test failures or errors |

```bash
# Check exit code
echo $?  # Linux/Mac
echo %errorlevel%  # Windows
```

---

## Support & Resources

- **Newman Docs**: https://www.npmjs.com/package/newman
- **API Spec**: LSS-1302_POST_SearchTimeEntries_Spec.yaml
- **Full Guide**: Newman_Automation_Guide.md

---

**Last Updated:** 2026-07-10
