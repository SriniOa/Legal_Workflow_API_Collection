# Critical Fixes Required - Action Items

## 🚨 BEFORE RUNNING ANY TESTS - READ THIS FIRST! 🚨

---

## Critical Issue #1: Content-Type Header

### ❌ CURRENT PROBLEM
The YAML specification uses `application\json` (with **backslash**), but the Postman collection uses `application/json` (standard format).

### ⚠️ THIS WILL CAUSE ALL TESTS TO FAIL WITH 415 ERROR

### ✅ RESOLUTION STEPS

**Option A: Verify with API Team (RECOMMENDED)**
1. Contact the API development team
2. Ask: "Does the API actually require `application\json` with a backslash?"
3. Most likely answer: **NO** - this is a YAML escaping artifact
4. **IF YES:** Proceed to Option B
5. **IF NO:** The API accepts standard `application/json` - no changes needed

**Option B: If Backslash is Required**

You need to update EVERY request in the Postman collection:

Current (Line 69-71 in collection):
```json
"header": [
  {
    "key": "Content-Type",
    "value": "application/json"
  }
]
```

Change to:
```json
"header": [
  {
    "key": "Content-Type",
    "value": "application\\json"
  }
]
```

**Files to Update:**
- `POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json`
- All 35+ requests need this change
- Search and replace: `"value": "application/json"` → `"value": "application\\json"`

---

## Critical Issue #2: Missing TC_AP_004

### ❌ PROBLEM
Test case TC_AP_004 (Already Allocated and Posted Entry) is **completely missing** from the Postman collection.

### ✅ QUICK FIX

Add this test case to the Postman collection in the "01 - Positive Test Cases" folder:

```json
{
  "name": "TC_AP_004 - Partial Success - Already Allocated and Posted Entry",
  "event": [
    {
      "listen": "test",
      "script": {
        "exec": [
          "pm.test(\"Status code is 201\", function () {",
          "    pm.response.to.have.status(201);",
          "});",
          "",
          "pm.test(\"Allocated count is 1\", function () {",
          "    var jsonData = pm.response.json();",
          "    pm.expect(jsonData.allocatedCount).to.eql(1);",
          "});",
          "",
          "pm.test(\"Skipped count is 1\", function () {",
          "    var jsonData = pm.response.json();",
          "    pm.expect(jsonData.skippedCount).to.eql(1);",
          "});",
          "",
          "pm.test(\"Skipped reason is 'Already allocated and posted'\", function () {",
          "    var jsonData = pm.response.json();",
          "    pm.expect(jsonData.skipped[0].reason).to.eql('Already allocated and posted');",
          "});"
        ],
        "type": "text/javascript"
      }
    }
  ],
  "request": {
    "method": "POST",
    "header": [
      {
        "key": "Content-Type",
        "value": "application/json"
      }
    ],
    "body": {
      "mode": "raw",
      "raw": "{\n  \"unallocatedTimeEntryIds\": [{{validTimeEntryId1}}, {{alreadyPostedEntryId}}],\n  \"matterId\": \"{{validMatterId}}\",\n  \"postingDate\": \"{{validPostingDate}}\"\n}"
    },
    "url": {
      "raw": "{{baseUrl}}/time-entries/allocate-and-post",
      "host": ["{{baseUrl}}"],
      "path": ["time-entries", "allocate-and-post"]
    }
  }
}
```

**Insert this in the collection between TC_AP_003 and TC_AP_005**

---

## Critical Issue #3: Test Data Setup

### ❌ PROBLEM
Tests assume specific test data exists but there's no documentation on how to create it.

### ✅ REQUIRED TEST DATA

Before running tests, ensure you have:

1. **Unallocated Time Entries** (in dbo.TimeUnAlloc):
   - Entry ID 101 (valid, not posted)
   - Entry ID 102 (valid, not posted)
   - Entry ID 103 (valid, not posted)

2. **Already Posted Time Entry**:
   - Entry ID 200 (has TimePostedToAccounts set)

3. **Active Matter**:
   - Matter with UUID stored in environment variable `validMatterId`
   - Must be active (not archived, not completed, not marked for archiving)

4. **Archived Matter**:
   - Matter with UUID stored in environment variable `archivedMatterId`
   - Must be in archived state

5. **Valid Posting Date**:
   - Date that falls within an open accounting period
   - Stored in `validPostingDate` environment variable

### 📝 How to Set Up Test Data

**Option 1: Manual Database Insert** (If you have DB access)
```sql
-- Insert unallocated time entries
INSERT INTO dbo.TimeUnAlloc (TimeId, FeeEarnerId, TimeDate, ...) 
VALUES (101, ...), (102, ...), (103, ...);

-- Insert already posted entry
INSERT INTO dbo.Time (TimeId, ProjectId, TimePostedToAccounts, ...) 
VALUES (200, '...', '2026-01-01', ...);
```

**Option 2: Use Existing Test Data**
- Find existing unallocated entries in your test environment
- Update environment variables with actual IDs
- Update `validMatterId` with an existing active matter

**Option 3: Create via API** (If available)
- Use POST /time-entries endpoint to create unallocated entries
- Use existing matter IDs from your system

---

## Before Running Tests - Checklist

### ✅ Pre-Flight Checklist

- [ ] **Content-Type verified** - Confirmed with API team or tested manually
- [ ] **TC_AP_004 added** - Test case inserted in collection
- [ ] **Environment variables configured:**
  - [ ] `baseUrl` set to your API URL
  - [ ] `bearerToken` set to valid, non-expired token
  - [ ] `validMatterId` set to existing active matter UUID
  - [ ] `validPostingDate` set to date in open accounting period
  - [ ] `validTimeEntryId1` set to existing unallocated entry (101)
  - [ ] `validTimeEntryId2` set to existing unallocated entry (102)
  - [ ] `validTimeEntryId3` set to existing unallocated entry (103)
  - [ ] `alreadyPostedEntryId` set to posted entry (200)
  - [ ] `archivedMatterId` set to archived matter UUID
- [ ] **Test data exists** - Verified in database or via API
- [ ] **Network access** - Can reach API endpoint
- [ ] **Newman installed** - Run `newman --version` to verify

---

## Quick Test to Verify Setup

### Test #1: Verify Content-Type Acceptance

Run this curl command (replace with your values):

```bash
curl -X POST "https://your-api-url.com/v1/time-entries/allocate-and-post" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "unallocatedTimeEntryIds": [101],
    "matterId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "postingDate": "2026-06-11T00:00:00Z"
  }'
```

**Expected:** 
- ✅ Status 201 = Content-Type is correct, proceed with tests
- ❌ Status 415 = API requires backslash format, update collection

### Test #2: Verify Test Data Exists

Run this test in Postman first (TC_AP_001):
- If returns 201 with allocatedCount = 1: ✅ Test data is good
- If returns 201 with skippedCount = 1: ❌ Entry 101 doesn't exist
- If returns 404: ❌ Matter ID not found
- If returns 401: ❌ Token invalid or expired

---

## Once Fixes Are Applied

### ✅ Verification Steps

1. **Run TC_AP_001** - Should return 201 with allocatedCount = 1
2. **Run TC_AP_003** - Should return 201 with partial success
3. **Run TC_AP_004** - Should return 201 with "Already allocated and posted"
4. **Run TC_AP_025** - Should return 401 (no auth)
5. **Run TC_AP_029** - Should return 415 (no Content-Type)

If all 5 pass, your setup is correct! ✅

---

## Common Issues and Solutions

### Issue: All tests return 415
**Cause:** Content-Type mismatch  
**Solution:** Check Issue #1 above

### Issue: Tests return 404 or "skipped"
**Cause:** Test data doesn't exist  
**Solution:** Check Issue #3 above, create test data

### Issue: Tests return 401
**Cause:** Invalid or expired bearer token  
**Solution:** Update `bearerToken` in environment file

### Issue: Tests timeout
**Cause:** Wrong baseUrl or network issue  
**Solution:** Verify `baseUrl` is correct and accessible

### Issue: TC_AP_004 not found in collection
**Cause:** Test case not added  
**Solution:** Check Issue #2 above, manually add test case

---

## Need Help?

1. Review the full REVIEW_REPORT.md for detailed findings
2. Check README_NEWMAN_AUTOMATION.md for setup instructions
3. See QUICK_START_GUIDE.md for basic usage
4. Contact your API development team for Content-Type clarification
5. Contact your QA team for test data setup assistance

---

## Summary

**CRITICAL BLOCKERS:**
- ❌ Content-Type format unclear (verify with API team)
- ❌ TC_AP_004 missing from Postman
- ❌ Test data may not exist

**TIME TO FIX:** 2-3 hours

**AFTER FIXES:** Tests should run successfully

---

**Last Updated:** July 17, 2026  
**Status:** 🔴 CRITICAL FIXES REQUIRED BEFORE USE