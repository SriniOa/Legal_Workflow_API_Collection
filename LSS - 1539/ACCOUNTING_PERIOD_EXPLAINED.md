# 📅 Accounting Period Validation - Explained

## What is "Posting Date Outside of Accounting Period"?

---

## 📖 Definition from YAML Specification

**Location in YAML:** Line 26097

```yaml
postingDate:
  type: string
  format: date-time
  description: 'Date to record as TimePostedToAccounts in ISO 8601 format. 
                This value is written to TimePostedToAccounts for all allocated entries. 
                Must fall within an open accounting period for the relevant branch.'
```

---

## 🎯 What Does This Mean?

### Simple Explanation:

**An "accounting period"** is a time range (like a month or quarter) during which financial transactions can be posted to the accounting system.

**"Open accounting period"** = A period that is still accepting new transactions  
**"Closed accounting period"** = A period that has been finalized and locked (no more transactions allowed)

### Real-World Example:

Imagine your company's accounting system:
- **January 2026** = CLOSED (already finalized, audited, reports sent)
- **February 2026** = CLOSED (month-end process completed)
- **March 2026** = OPEN (currently accepting transactions)
- **April 2026** = OPEN (current month)
- **May 2026** = FUTURE (not yet open)

---

## 🔍 What the API Validates

When you send a `postingDate` in your request, the API checks:

### ✅ Valid Scenarios (Date IS in Open Period):

```json
{
  "postingDate": "2026-04-15T00:00:00Z"  ✅ April is OPEN
}
```
**Result:** Time entry posts successfully to accounts

### ❌ Invalid Scenarios (Date NOT in Open Period):

**Scenario 1: Posting to a CLOSED period (past)**
```json
{
  "postingDate": "2026-01-15T00:00:00Z"  ❌ January is CLOSED
}
```
**Result:** 400 Bad Request - "Posting date outside open accounting period"

**Scenario 2: Posting to a FUTURE period (not yet opened)**
```json
{
  "postingDate": "2026-07-15T00:00:00Z"  ❌ July not yet open
}
```
**Result:** 400 Bad Request - "Posting date outside open accounting period"

---

## 🏢 Branch-Specific Periods

**Important Detail from YAML:**
> "Must fall within an open accounting period **for the relevant branch**"

This means:
- **Different branches** may have **different open periods**
- London branch might have April open
- Manchester branch might have March-April open
- The API checks the period for the **branch associated with the matter**

---

## 🔧 How is This Configured?

The YAML doesn't specify HOW periods are configured, but typically:

**In the Database/System:**
- Accounting periods are defined by administrators
- Each period has: Start Date, End Date, Status (Open/Closed)
- Periods are often monthly or quarterly
- Periods can be branch-specific

**Example Configuration:**
```
Branch: London Office
- Jan 2026: CLOSED (locked on Feb 5)
- Feb 2026: CLOSED (locked on Mar 5)  
- Mar 2026: OPEN (can post until Apr 5)
- Apr 2026: OPEN (current period)
```

---

## 📋 Test Case TC_AP_024 Explained

**Test Case:** TC_AP_024 - PostingDate Outside Open Accounting Period

**What it tests:**
```json
{
  "unallocatedTimeEntryIds": [101],
  "matterId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
  "postingDate": "2020-01-01T00:00:00Z"  ← Past date, definitely closed
}
```

**Expected Result:**
- **Status Code:** 400 Bad Request
- **Error Message:** Something like "Posting date outside open accounting period" or "Invalid posting date for accounting period"

**Why it fails:**
- January 2020 is definitely a closed period (6 years ago)
- API will reject posting to closed periods
- This protects financial data integrity

---

## 🎓 Why Does This Validation Exist?

### Business Reasons:

1. **Financial Compliance**
   - Can't change past financial reports after they're filed
   - Audited periods must remain locked
   - Regulatory requirements (SOX, tax laws)

2. **Data Integrity**
   - Prevents backdating transactions
   - Ensures accurate month-end reports
   - Maintains audit trails

3. **Business Process**
   - Supports period-close procedures
   - Prevents mistakes (posting to wrong period)
   - Aligns with accounting workflows

---

## 🧪 How to Test This Scenario

### Test Setup:

**You need to know:**
1. Which accounting periods are currently OPEN in your test environment
2. Which branch your test matter belongs to
3. What date ranges are considered closed

### Test Execution:

**Positive Test (Should Pass):**
```bash
# Use a date in the current open period
curl -X POST "https://api/time-entries/allocate-and-post" \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "unallocatedTimeEntryIds": [101],
    "matterId": "uuid",
    "postingDate": "2026-04-15T00:00:00Z"  ← Current/Open period
  }'
```
**Expected:** 201 Created ✅

**Negative Test (Should Fail):**
```bash
# Use a date in a closed period
curl -X POST "https://api/time-entries/allocate-and-post" \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "unallocatedTimeEntryIds": [101],
    "matterId": "uuid",
    "postingDate": "2020-01-01T00:00:00Z"  ← Definitely closed
  }'
```
**Expected:** 400 Bad Request ❌

---

## 📊 Where is Period Configuration?

**The YAML doesn't define period configuration.** This is typically:

### Option 1: Separate API Endpoint
```
GET /accounting-periods
GET /branches/{branchId}/accounting-periods
```

### Option 2: Database Tables
```sql
-- Hypothetical table structure
AccountingPeriods:
  - PeriodId
  - BranchId
  - StartDate
  - EndDate
  - Status (Open/Closed)
  - ClosedBy
  - ClosedDate
```

### Option 3: System Configuration
- Configured by system administrators
- Part of financial setup
- Not exposed via this API

**For testing, you need to:**
- Ask your accounting/finance team what periods are open
- Check with system administrators
- Or query the database directly (if you have access)

---

## 🎯 Practical Testing Approach

### For TC_AP_024:

**Don't guess dates!** Instead:

**Step 1: Find Out Open Periods**
Ask your team or check:
```sql
-- If you have DB access
SELECT * FROM AccountingPeriods 
WHERE Status = 'Open' 
  AND BranchId = 'your-test-branch-id';
```

**Step 2: Choose Test Dates**
- **Valid date:** Use a date from Step 1 (within open period)
- **Invalid date:** Use 2020-01-01 (definitely closed)

**Step 3: Update Environment Variables**
```json
{
  "validPostingDate": "2026-04-15T00:00:00Z",  // From Step 1
  "closedPeriodDate": "2020-01-01T00:00:00Z"   // For negative test
}
```

---

## ⚠️ Common Mistakes

### Mistake 1: Using Future Dates
```json
"postingDate": "2099-12-31T00:00:00Z"  ❌
```
**Problem:** Future periods aren't open yet!

### Mistake 2: Assuming "Recent" = "Open"
```json
"postingDate": "2026-02-01T00:00:00Z"  ❌ Might be closed!
```
**Problem:** Last month might already be closed

### Mistake 3: Ignoring Branch Context
```json
// Matter is in Branch A (April open)
// But using a date that's only open in Branch B
```
**Problem:** Periods are branch-specific

---

## 📝 Summary

### What is it?
**"Accounting period"** = A time window when financial transactions can be posted

### Why does it matter?
- Protects closed financial periods from changes
- Ensures financial compliance
- Maintains data integrity

### Where is it specified?
- **YAML Line 26097:** "Must fall within an open accounting period for the relevant branch"
- **YAML Line 12040:** Related validation for timeDate field

### How to test it?
1. Find out which periods are open in your environment
2. Use valid date for positive tests
3. Use old date (e.g., 2020-01-01) for negative tests
4. Expect 400 Bad Request when date is outside open period

### Where is period configuration?
- **Not in this YAML** - it's a separate system configuration
- Contact your accounting/finance team or system admin
- May be in database, separate API, or admin console

---

## ✅ Key Takeaway

**The API is protecting financial data integrity** by ensuring time entries can only be posted to periods that are currently accepting transactions.

**For testing:** You need to know which periods are open in your test environment, or use obviously closed dates (like 2020-01-01) for negative testing.

---

**Need Help?**
- Check with your accounting team about open periods
- Ask system administrators for period configuration
- Use very old dates (2020) for negative tests to be safe

**Questions?**
- What periods are currently open? → Ask finance team
- How to find open periods? → Check system config or DB
- Can I test with any future date? → No, only if that period is already open