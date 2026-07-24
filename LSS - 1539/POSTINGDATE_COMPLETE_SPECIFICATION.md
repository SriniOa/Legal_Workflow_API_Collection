# 📋 Complete Specification: postingDate Field

## All Rules and Constraints from YAML

---

## 📖 YAML Specification Summary

**Field Location:** `AllocateAndPostTimeRequest` schema (Line 26094-26100)

**Complete YAML Definition:**
```yaml
postingDate:
  type: string
  format: date-time
  description: 'Date to record as TimePostedToAccounts in ISO 8601 format. 
                This value is written to TimePostedToAccounts for all allocated entries. 
                Must fall within an open accounting period for the relevant branch.'
  example: '2026-06-11T00:00:00Z'
```

---

## ✅ WHAT IT SHOULD BE

### 1. **Required Field**
```yaml
required:
  - postingDate
```
**Meaning:** Field is mandatory, cannot be omitted

**Test:** TC_AP_008 - Missing postingDate should return **400 Bad Request**

---

### 2. **Data Type: String**
```yaml
type: string
```
**Meaning:** Must be sent as a string value (not a number or object)

**Valid:**
```json
"postingDate": "2026-06-11T00:00:00Z"  ✅
```

**Invalid:**
```json
"postingDate": 2026061100000  ❌ (number)
"postingDate": {"date": "2026-06-11"}  ❌ (object)
```

---

### 3. **Format: date-time (ISO 8601)**
```yaml
format: date-time
```

**Meaning:** Must be in ISO 8601 date-time format

#### ✅ **VALID Formats:**

**Standard Format with UTC (Z):**
```json
"postingDate": "2026-06-11T00:00:00Z"  ✅
```

**With Milliseconds:**
```json
"postingDate": "2026-06-11T00:00:00.000Z"  ✅
"postingDate": "2026-06-11T00:00:00.123Z"  ✅
```

**With Timezone Offset (Positive):**
```json
"postingDate": "2026-06-11T14:30:00+05:30"  ✅ (IST)
"postingDate": "2026-06-11T09:00:00+01:00"  ✅ (BST)
```

**With Timezone Offset (Negative):**
```json
"postingDate": "2026-06-11T14:30:00-08:00"  ✅ (PST)
"postingDate": "2026-06-11T14:30:00-05:00"  ✅ (EST)
```

**With Time Components:**
```json
"postingDate": "2026-06-11T14:30:45Z"  ✅
"postingDate": "2026-06-11T23:59:59Z"  ✅
"postingDate": "2026-06-11T00:00:00Z"  ✅
```

---

### 4. **Business Rule: Open Accounting Period**
```yaml
description: 'Must fall within an open accounting period for the relevant branch.'
```

**Meaning:** The date must be within a period that:
- Is currently OPEN (not closed)
- Belongs to the branch associated with the matter
- Is configured to accept financial transactions

**Valid Dates (Example):**
```json
// Assuming April 2026 is open for the branch
"postingDate": "2026-04-01T00:00:00Z"  ✅
"postingDate": "2026-04-15T00:00:00Z"  ✅
"postingDate": "2026-04-30T23:59:59Z"  ✅
```

**Invalid Dates (Example):**
```json
// Assuming January 2026 is CLOSED
"postingDate": "2026-01-15T00:00:00Z"  ❌ 400 Bad Request

// Assuming July 2026 is NOT YET OPEN
"postingDate": "2026-07-15T00:00:00Z"  ❌ 400 Bad Request
```

**Test:** TC_AP_024 - Posting date outside period should return **400 Bad Request**

---

### 5. **Purpose: Records TimePostedToAccounts**
```yaml
description: 'Date to record as TimePostedToAccounts in ISO 8601 format. 
              This value is written to TimePostedToAccounts for all allocated entries.'
```

**Meaning:** 
- This date is stored in the `TimePostedToAccounts` field in the database
- It represents when the time entry was posted to the accounting system
- Used for financial reporting and audit trails

---

## ❌ WHAT IT SHOULD NOT BE

### 1. **NOT Null**
```json
"postingDate": null  ❌ 400 Bad Request
```
**Test:** TC_AP_041 - Null postingDate

---

### 2. **NOT Empty String**
```json
"postingDate": ""  ❌ 400 Bad Request
```
**Test:** TC_AP_043 - Empty string postingDate

---

### 3. **NOT Date-Only Format (Without Time)**
```json
"postingDate": "2026-06-11"  ❌ 400 Bad Request
```
**Reason:** Format is `date-time`, not `date`. Must include time component.

**Note:** While ISO 8601 allows date-only, the YAML specifies `format: date-time`

**Test:** TC_AP_064 - Date without time component

---

### 4. **NOT Non-ISO 8601 Formats**

**Invalid Formats:**
```json
// US Format
"postingDate": "06/11/2026"  ❌

// European Format  
"postingDate": "11/06/2026"  ❌

// Human Readable
"postingDate": "June 11, 2026"  ❌

// Timestamp (Unix)
"postingDate": 1749686400  ❌

// SQL Format (without T)
"postingDate": "2026-06-11 00:00:00"  ❌
```

**Test:** TC_AP_013, TC_AP_065 - Invalid date formats

---

### 5. **NOT Invalid Dates**

**Calendar Invalid:**
```json
"postingDate": "2026-02-30T00:00:00Z"  ❌ Feb 30 doesn't exist
"postingDate": "2026-13-01T00:00:00Z"  ❌ Month 13 doesn't exist
"postingDate": "2026-06-32T00:00:00Z"  ❌ June 32 doesn't exist
```

**Test:** TC_AP_066 - Invalid date (February 30)

---

### 6. **NOT Invalid Time Components**

```json
"postingDate": "2026-06-11T25:00:00Z"  ❌ Hour must be 0-23
"postingDate": "2026-06-11T14:60:00Z"  ❌ Minute must be 0-59
"postingDate": "2026-06-11T14:30:60Z"  ❌ Second must be 0-59
```

**Test:** TC_AP_067 - Invalid hour value

---

### 7. **NOT in Closed Accounting Period**

```json
// Example: January 2020 is definitely closed
"postingDate": "2020-01-01T00:00:00Z"  ❌ 400 Bad Request
```

**Test:** TC_AP_024 - Date outside open accounting period

---

### 8. **NOT Missing (Omitted from Request)**

```json
{
  "unallocatedTimeEntryIds": [101],
  "matterId": "uuid"
  // postingDate missing ❌
}
```

**Result:** 400 Bad Request - Required field missing

**Test:** TC_AP_008 - Missing postingDate

---

## 📊 Complete Validation Rules Summary

| Rule | Constraint | Test Case | Expected Error |
|------|-----------|-----------|----------------|
| **Required** | Must be present | TC_AP_008 | 400 Bad Request |
| **Type** | Must be string | - | 400 Bad Request |
| **Format** | ISO 8601 date-time | TC_AP_013 | 400 Bad Request |
| **Not Null** | Cannot be null | TC_AP_041 | 400 Bad Request |
| **Not Empty** | Cannot be "" | TC_AP_043 | 400 Bad Request |
| **Time Required** | Must include time | TC_AP_064 | 400 Bad Request |
| **Valid Date** | Must be calendar valid | TC_AP_066 | 400 Bad Request |
| **Valid Time** | Hour 0-23, Min/Sec 0-59 | TC_AP_067 | 400 Bad Request |
| **Open Period** | Must be in open period | TC_AP_024 | 400 Bad Request |
| **Branch Specific** | Period for matter's branch | - | 400 Bad Request |

---

## 🎯 Test Coverage Matrix

### ✅ **Positive Tests**

| Scenario | Test Case | Date Example | Expected |
|----------|-----------|--------------|----------|
| Standard UTC format | TC_AP_001 | `2026-06-11T00:00:00Z` | 201 |
| With milliseconds | TC_AP_048 | `2026-06-11T00:00:00.123Z` | 201 |
| Positive timezone | TC_AP_046 | `2026-06-11T14:30:00+05:30` | 201 |
| Negative timezone | TC_AP_047 | `2026-06-11T14:30:00-08:00` | 201 |
| Future valid date | TC_AP_044 | `2027-12-31T00:00:00Z` | 201 |
| Past valid date | TC_AP_045 | `2026-01-01T00:00:00Z` | 201 |

### ❌ **Negative Tests**

| Scenario | Test Case | Date Example | Expected |
|----------|-----------|--------------|----------|
| Missing field | TC_AP_008 | (omitted) | 400 |
| Null value | TC_AP_041 | `null` | 400 |
| Empty string | TC_AP_043 | `""` | 400 |
| Date only | TC_AP_064 | `"2026-06-11"` | 400 |
| Wrong format | TC_AP_065 | `"06/11/2026"` | 400 |
| Invalid date | TC_AP_066 | `"2026-02-30T00:00:00Z"` | 400 |
| Invalid time | TC_AP_067 | `"2026-06-11T25:00:00Z"` | 400 |
| Closed period | TC_AP_024 | `"2020-01-01T00:00:00Z"` | 400 |

---

## 🔍 NOT Specified in YAML

The following are **NOT explicitly specified** (may still be validated by API):

### 1. **Past Date Limits**
- ❓ How far in the past can you post?
- ❓ Is there a minimum date? (e.g., can't post before 2000?)

### 2. **Future Date Limits**
- ❓ How far in the future can you post?
- ❓ Can you post to next year if that period is open?

### 3. **Time Component Requirements**
- ❓ Does the time (hour/minute/second) matter?
- ❓ Or only the date portion matters for period validation?

### 4. **Timezone Handling**
- ❓ Are timezones converted to UTC?
- ❓ Does timezone affect period validation?

### 5. **Leap Seconds**
- ❓ Is `23:59:60` allowed (leap second)?

### 6. **Date Precision**
- ❓ Are microseconds allowed? (`.123456`)
- ❓ What's the maximum precision?

### 7. **Branch Period Configuration**
- ❓ How are periods configured per branch?
- ❓ Who manages open/closed status?
- ❓ Can different branches have different open periods simultaneously?

---

## 📝 Example Values from YAML

**Official Example (Line 12316):**
```yaml
postingDate: '2026-06-11T00:00:00Z'
```

**Official Example (Line 26100):**
```yaml
example: '2026-06-11T00:00:00Z'
```

**Format:** 
- Date: June 11, 2026
- Time: Midnight (00:00:00)
- Timezone: UTC (Z)

---

## 🎓 Key Insights

### 1. **Three-Layer Validation**

**Layer 1: Format Validation (Technical)**
- Must be valid ISO 8601 date-time string
- Must parse correctly as date-time
- Calendar valid (Feb 30 rejected)

**Layer 2: Required Field Validation**
- Cannot be missing
- Cannot be null
- Cannot be empty string

**Layer 3: Business Rule Validation**
- Must fall in open accounting period
- Period is branch-specific
- System validates against financial calendar

### 2. **Error Responses**

All validation failures return **400 Bad Request**

**NOT 404** (that's for matter not found)  
**NOT 422** (unprocessable entity - not used in this API)

### 3. **Branch Context**

The posting date is validated **for the branch** associated with the matter:
- Matter → Branch → Open Periods
- Different branches may have different open periods
- API resolves branch from matterId

---

## ✅ Complete Specification Summary

**postingDate Field:**

**MUST BE:**
- ✅ Present (required field)
- ✅ String data type
- ✅ ISO 8601 date-time format
- ✅ Valid calendar date
- ✅ Valid time (0-23:0-59:0-59)
- ✅ Within an open accounting period
- ✅ For the correct branch

**MUST NOT BE:**
- ❌ Missing/omitted
- ❌ Null
- ❌ Empty string
- ❌ Date-only format
- ❌ Non-ISO 8601 format
- ❌ Invalid date (Feb 30, Month 13, etc.)
- ❌ Invalid time (hour 25, minute 60, etc.)
- ❌ In a closed accounting period
- ❌ In a not-yet-open period

**EXAMPLES:**
```json
// VALID ✅
"postingDate": "2026-06-11T00:00:00Z"
"postingDate": "2026-06-11T14:30:00+05:30"
"postingDate": "2026-06-11T00:00:00.123Z"

// INVALID ❌
"postingDate": "2026-06-11"           // Missing time
"postingDate": "06/11/2026"           // Wrong format
"postingDate": "2026-02-30T00:00:00Z" // Invalid date
"postingDate": "2020-01-01T00:00:00Z" // Closed period
"postingDate": null                   // Null
"postingDate": ""                     // Empty
```

---

**That's EVERYTHING specified in the YAML about postingDate!** ✅