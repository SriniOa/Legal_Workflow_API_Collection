# Deregister Custom Field Usage - Postman/Newman Suite

Generated from `Deregister_CustomField_Usage_TestCases.xlsx` (42 test cases, TC-DCFU-001..042),
cross-checked against `AdvancedComputerSoft-udf-api-1.0.6.yaml` for base URL, auth scheme, and
path-parameter conventions (`workplaceRef`, field id as UUID, RFC 7807 error bodies).

Files:
- `Deregister_CustomField_Usage.postman_collection.json` - 63 requests in 12 folders (one folder per
  spreadsheet category). Multi-step test cases (e.g. GET baseline -> DELETE -> GET verify) are split
  into sequential requests suffixed `a`, `b`, `c`... within the same folder, using collection variables
  to pass state between them (e.g. `consumerCountBefore`).
- `Deregister_CustomField_Usage.postman_environment.json` - environment with `baseUrl`, `workplaceRef`,
  `fieldId`, and other test-data placeholders. `bearerToken` and `readOnlyToken` are left blank (type
  `secret`) - populate at run time, never commit real tokens into this file.

## Authentication

The collection auth is set at the collection level to `Bearer {{bearerToken}}`. This is a
**pre-obtained token** (OAuth 2.0 Client Credentials) - the collection does not fetch or refresh it.
Supply it via an environment variable at run time.

## Running with Newman

```bash
npm install -g newman

# Token from your shell's env var (recommended - keeps the secret out of any file)
newman run Deregister_CustomField_Usage.postman_collection.json \
  -e Deregister_CustomField_Usage.postman_environment.json \
  --env-var "bearerToken=$BEARER_TOKEN" \
  --env-var "readOnlyToken=$READ_ONLY_BEARER_TOKEN"
```

Set `BEARER_TOKEN` (and `READ_ONLY_BEARER_TOKEN` for the one 403-scope test, TC-DCFU-008) in your CI
secrets store or local shell before running.

### Running a single folder

```bash
newman run Deregister_CustomField_Usage.postman_collection.json \
  -e Deregister_CustomField_Usage.postman_environment.json \
  --env-var "bearerToken=$BEARER_TOKEN" \
  --folder "Path Param - fieldId"
```

### Rate limiting test (TC-DCFU-024)

This test needs many rapid requests to actually trigger a 429; a single run will typically see
204/404. Run its folder alone with a high iteration count and no delay:

```bash
newman run Deregister_CustomField_Usage.postman_collection.json \
  -e Deregister_CustomField_Usage.postman_environment.json \
  --env-var "bearerToken=$BEARER_TOKEN" \
  --folder "Rate Limiting" \
  -n 150 --delay-request 0
```

## Known gaps / assumptions to confirm before CI wiring

1. **The `/usages` sub-resource is not yet in `AdvancedComputerSoft-udf-api-1.0.6.yaml`.** The spec
   (v1.0.5) only documents `/custom-fields` and `/custom-fields/{id}`. Paths used in this collection
   (`DELETE .../custom-fields/{fieldId}/usages/{consumerId}`, `GET .../custom-fields/{fieldId}/usages`,
   `GET .../custom-fields/usages?consumerId=...`) were inferred from the "Test Steps" column in the
   spreadsheet. **Confirm these paths against the finalized spec once the Deregister Usage endpoint is
   published**, and update the request URLs if they differ.
2. **Test data setup is not automated.** Cases assume pre-existing fixtures (a field with N consumer
   usages, a Draft-status field, a field in a second workplace ORG456/ORG999, etc.). Populate the
   environment variables (`fieldId1`-`fieldId5`, `fieldIdInOrg999`, `fieldIdInOrg456`) and seed the
   corresponding records in the target environment before each run, or add setup requests once the
   POST/registration endpoint for usages is available.
3. **TC-DCFU-025 (500 error)** requires fault injection (e.g. toggling a DB-unavailable flag in the
   test environment) that can't be triggered by request shape alone - it's stubbed with the expected
   assertions but needs an environment-specific trigger step added.
4. **TC-DCFU-013 (empty workplaceRef)** uses a URL-encoded single space (`%20`) since a truly empty
   path segment collapses the route before it reaches the server in most HTTP clients; this exercises
   the `minLength: 1` boundary as closely as an HTTP client allows.
