#!/bin/bash
# =============================================================================
# Newman Test Execution Script for POST /time-entries/allocate-and-post API
# =============================================================================
#
# This script runs the Postman collection using Newman CLI
#
# Prerequisites:
#   1. Node.js installed
#   2. Newman installed: npm install -g newman
#   3. Newman HTML Reporter (optional): npm install -g newman-reporter-html
#   4. Newman HTML Reporter Extra (optional): npm install -g newman-reporter-htmlextra
#
# Usage:
#   chmod +x run-newman-tests.sh
#   ./run-newman-tests.sh
#
# =============================================================================

echo "===================================================================="
echo "Running POST Time Entries - Allocate and Post API Tests with Newman"
echo "===================================================================="
echo ""

# Set variables
COLLECTION="POST_TimeEntries_AllocateAndPost_Collection.postman_collection.json"
ENVIRONMENT="POST_TimeEntries_AllocateAndPost_Environment.postman_environment.json"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_DIR="newman-reports"
REPORT_FILE="${REPORT_DIR}/test-report-${TIMESTAMP}"

# Create reports directory if it doesn't exist
mkdir -p "${REPORT_DIR}"

echo "Collection: ${COLLECTION}"
echo "Environment: ${ENVIRONMENT}"
echo "Report Directory: ${REPORT_DIR}"
echo ""

# Check if Newman is installed
if ! command -v newman &> /dev/null
then
    echo "ERROR: Newman is not installed!"
    echo "Please install Newman: npm install -g newman"
    echo ""
    exit 1
fi

echo "Newman version:"
newman --version
echo ""

# Run Newman with multiple reporters
echo "Starting test execution..."
echo ""

newman run "${COLLECTION}" \
    --environment "${ENVIRONMENT}" \
    --reporters cli,json,junit,htmlextra \
    --reporter-json-export "${REPORT_FILE}.json" \
    --reporter-junit-export "${REPORT_FILE}.xml" \
    --reporter-htmlextra-export "${REPORT_FILE}.html" \
    --reporter-htmlextra-darkTheme \
    --reporter-htmlextra-title "POST Time Entries API Test Report" \
    --reporter-htmlextra-showOnlyFails false \
    --timeout-request 30000 \
    --delay-request 500 \
    --bail false \
    --color on \
    --verbose

# Check exit code
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo ""
    echo "===================================================================="
    echo "Test execution completed successfully!"
    echo "===================================================================="
    echo ""
    echo "Test Report Generated:"
    echo "  HTML: ${REPORT_FILE}.html"
    echo "  JSON: ${REPORT_FILE}.json"
    echo "  JUnit XML: ${REPORT_FILE}.xml"
    echo ""

    # Try to open HTML report in default browser (Linux/Mac)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        open "${REPORT_FILE}.html"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        xdg-open "${REPORT_FILE}.html" 2>/dev/null || echo "Please open ${REPORT_FILE}.html manually"
    fi
else
    echo ""
    echo "===================================================================="
    echo "Test execution completed with failures!"
    echo "===================================================================="
    echo ""
    echo "Check the reports for details:"
    echo "  HTML: ${REPORT_FILE}.html"
    echo "  JSON: ${REPORT_FILE}.json"
    echo "  JUnit XML: ${REPORT_FILE}.xml"
    echo ""
fi

exit $EXIT_CODE