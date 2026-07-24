# Quick Start Guide - Newman API Automation

## ⚡ 5-Minute Setup

### Step 1: Install Prerequisites (2 minutes)

```bash
# Check if Node.js is installed
node --version

# If not installed, download from: https://nodejs.org/

# Install Newman and reporters globally
npm install -g newman newman-reporter-htmlextra
```

### Step 2: Configure Environment (2 minutes)

Edit `POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json`:

```json
{
  "baseUrl": "https://your-api-url.com/v1",
  "bearerToken": "YOUR_ACTUAL_BEARER_TOKEN_HERE"
}
```

**⚠️ IMPORTANT:** Replace these values with your actual API URL and valid Bearer token!

### Step 3: Run Tests (1 minute)

#### Option A: Using Scripts (Easiest)

**Windows:**
```cmd
run-newman-tests.bat
```

**Linux/Mac:**
```bash
chmod +x run-newman-tests.sh
./run-newman-tests.sh
```

#### Option B: Using npm (if package.json is set up)

```bash
# Install dependencies (first time only)
npm install

# Run all tests with HTML report
npm run test:report

# Run specific test categories
npm run test:positive      # Positive test cases only
npm run test:auth          # Authentication tests only
npm run test:smoke         # Smoke tests only
```

#### Option C: Direct Newman Command

```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --reporters cli,htmlextra \
  --reporter-htmlextra-export newman-reports/report.html
```

## 📊 View Results

After test execution:
1. HTML report will open automatically in your browser
2. Or manually open: `newman-reports/test-report-[timestamp].html`

## 🎯 What Gets Tested

- ✅ 50+ automated test scenarios
- ✅ Positive & negative test cases
- ✅ Authentication & authorization
- ✅ Data validation
- ✅ Business rules
- ✅ Error handling
- ✅ Response validation

## 🔧 Common Commands

### Run Specific Test Folder
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --folder "01 - Positive Test Cases"
```

### Run with Delay (Avoid Rate Limiting)
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --delay-request 1000
```

### Stop on First Failure
```bash
newman run POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json \
  --environment POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json \
  --bail
```

## 🐛 Quick Troubleshooting

| Issue | Solution |
|-------|----------|
| **Newman not found** | Run: `npm install -g newman` |
| **401 Unauthorized** | Update `bearerToken` in environment file |
| **Connection refused** | Check `baseUrl` in environment file |
| **Tests timeout** | Add `--timeout-request 60000` to command |
| **Rate limiting (429)** | Add `--delay-request 1000` to command |

## 📁 File Overview

| File | Purpose |
|------|---------|
| `*_Collection.json` | Test collection with all test cases |
| `*_Environment.json` | Environment variables (API URL, tokens, etc.) |
| `*_TestCases.csv` | Manual test case reference |
| `run-newman-tests.*` | Execution scripts for Windows/Linux/Mac |
| `README_NEWMAN_AUTOMATION.md` | Complete documentation |
| `package.json` | npm scripts for easy execution |

## 🚀 Next Steps

1. ✅ Run the tests to verify setup
2. 📖 Read the full [README_NEWMAN_AUTOMATION.md](README_NEWMAN_AUTOMATION.md) for advanced usage
3. 🔄 Integrate with your CI/CD pipeline
4. 📊 Set up automated reporting
5. 🎯 Customize tests for your specific needs

## 💡 Pro Tips

1. **Create Multiple Environments:**
   ```bash
   # Dev environment
   newman run collection.json --environment dev.postman_environment.json
   
   # Test environment
   newman run collection.json --environment test.postman_environment.json
   
   # Production environment
   newman run collection.json --environment prod.postman_environment.json
   ```

2. **Schedule Automated Runs:**
   - Use Windows Task Scheduler (Windows)
   - Use cron jobs (Linux/Mac)
   - Integrate with Jenkins/GitHub Actions/Azure DevOps

3. **Generate Multiple Report Formats:**
   ```bash
   newman run collection.json \
     --environment environment.json \
     --reporters cli,json,junit,htmlextra \
     --reporter-json-export report.json \
     --reporter-junit-export report.xml \
     --reporter-htmlextra-export report.html
   ```

## 🎓 Learning Resources

- **Newman Documentation:** https://www.npmjs.com/package/newman
- **Postman Learning Center:** https://learning.postman.com/
- **Test Script Examples:** https://learning.postman.com/docs/writing-scripts/test-scripts/

---

**Need Help?** Check the full [README_NEWMAN_AUTOMATION.md](README_NEWMAN_AUTOMATION.md) for detailed documentation!

**Ready to Run?** Execute `run-newman-tests.bat` (Windows) or `./run-newman-tests.sh` (Linux/Mac)!