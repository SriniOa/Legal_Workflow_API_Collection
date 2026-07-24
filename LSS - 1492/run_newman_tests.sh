#!/bin/bash

###############################################################################
# Newman Test Runner Script for PCMS Search Time Entries API
# API Endpoint: POST /v1/time-entries/search
# Ticket: LSS-1302
###############################################################################

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
COLLECTION_FILE="SearchTimeEntries_Postman_Collection.json"
ENVIRONMENT_FILE="SearchTimeEntries_Postman_Environment.json"
REPORT_DIR="newman-reports"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Create reports directory if it doesn't exist
mkdir -p $REPORT_DIR

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}  PCMS Time Entries API - Newman Test Runner${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Check if Newman is installed
if ! command -v newman &> /dev/null
then
    echo -e "${RED}ERROR: Newman is not installed${NC}"
    echo -e "${YELLOW}Install Newman using: npm install -g newman${NC}"
    echo -e "${YELLOW}Install HTML reporter: npm install -g newman-reporter-htmlextra${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Newman is installed${NC}"
echo ""

# Validate collection and environment files exist
if [ ! -f "$COLLECTION_FILE" ]; then
    echo -e "${RED}ERROR: Collection file not found: $COLLECTION_FILE${NC}"
    exit 1
fi

if [ ! -f "$ENVIRONMENT_FILE" ]; then
    echo -e "${RED}ERROR: Environment file not found: $ENVIRONMENT_FILE${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Collection file found: $COLLECTION_FILE${NC}"
echo -e "${GREEN}✓ Environment file found: $ENVIRONMENT_FILE${NC}"
echo ""

# Check if bearer token is configured
BEARER_TOKEN=$(grep -o '"bearerToken"[^,]*' $ENVIRONMENT_FILE | grep -o '"value"[^,]*' | cut -d'"' -f4)
if [ "$BEARER_TOKEN" == "YOUR_BEARER_TOKEN_HERE" ]; then
    echo -e "${YELLOW}WARNING: Bearer token not configured in environment file${NC}"
    echo -e "${YELLOW}Please update bearerToken in $ENVIRONMENT_FILE${NC}"
    echo ""
fi

echo -e "${BLUE}Starting Newman test execution...${NC}"
echo ""

# Run Newman with multiple reporters
newman run $COLLECTION_FILE \
    -e $ENVIRONMENT_FILE \
    --reporters cli,json,htmlextra \
    --reporter-json-export "$REPORT_DIR/report_${TIMESTAMP}.json" \
    --reporter-htmlextra-export "$REPORT_DIR/report_${TIMESTAMP}.html" \
    --reporter-htmlextra-title "PCMS Search Time Entries API Test Report" \
    --reporter-htmlextra-showOnlyFails false \
    --reporter-htmlextra-darkTheme \
    --timeout-request 10000 \
    --delay-request 500 \
    --color on

# Capture exit code
EXIT_CODE=$?

echo ""
echo -e "${BLUE}================================================${NC}"

if [ $EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed successfully!${NC}"
else
    echo -e "${RED}✗ Some tests failed. Exit code: $EXIT_CODE${NC}"
fi

echo -e "${BLUE}================================================${NC}"
echo ""
echo -e "${YELLOW}Reports generated in: $REPORT_DIR/${NC}"
echo -e "  - JSON Report: ${REPORT_DIR}/report_${TIMESTAMP}.json"
echo -e "  - HTML Report: ${REPORT_DIR}/report_${TIMESTAMP}.html"
echo ""

# Exit with Newman's exit code
exit $EXIT_CODE
