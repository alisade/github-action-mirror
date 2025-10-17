#!/bin/bash

# Script to bulk mirror multiple GitHub Actions
# Usage: ./bulk-mirror.sh <actions-list-file> <enterprise-url> <org-name>
# Example: ./bulk-mirror.sh common-actions.txt github.enterprise.com my-org

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

# Check arguments
if [ $# -lt 3 ]; then
    echo "Usage: $0 <actions-list-file> <enterprise-url> <org-name>"
    echo "Example: $0 common-actions.txt github.enterprise.com my-org"
    exit 1
fi

ACTIONS_FILE=$1
ENTERPRISE_URL=$2
ORG_NAME=$3

# Verify file exists
if [ ! -f "$ACTIONS_FILE" ]; then
    print_error "File not found: $ACTIONS_FILE"
    exit 1
fi

# Create log directory
LOG_DIR="./mirror-logs-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$LOG_DIR"

print_header "Bulk Mirror GitHub Actions"
print_info "Enterprise URL: $ENTERPRISE_URL"
print_info "Organization: $ORG_NAME"
print_info "Actions file: $ACTIONS_FILE"
print_info "Log directory: $LOG_DIR"
echo ""

# Count actions to mirror (excluding comments and empty lines)
TOTAL_ACTIONS=$(grep -v '^#' "$ACTIONS_FILE" | grep -v '^[[:space:]]*$' | wc -l | tr -d ' ')
print_info "Total actions to mirror: $TOTAL_ACTIONS"
echo ""

# Initialize counters
SUCCESS_COUNT=0
FAILED_COUNT=0
SKIPPED_COUNT=0

# Read file and process each action
while IFS= read -r line; do
    # Skip comments and empty lines
    [[ "$line" =~ ^#.*$ ]] && continue
    [[ -z "$line" ]] && continue
    
    SOURCE_REPO=$(echo "$line" | xargs) # trim whitespace
    REPO_NAME=$(basename "$SOURCE_REPO")
    DEST_REPO="${ORG_NAME}/${REPO_NAME}"
    
    print_header "Mirroring: $SOURCE_REPO"
    
    # Log file for this action
    LOG_FILE="${LOG_DIR}/${REPO_NAME}.log"
    
    # Run mirror script
    if ./mirror-action.sh "$SOURCE_REPO" "$DEST_REPO" "$ENTERPRISE_URL" &> "$LOG_FILE"; then
        print_info "✓ Successfully mirrored $SOURCE_REPO"
        ((SUCCESS_COUNT++))
    else
        print_error "✗ Failed to mirror $SOURCE_REPO"
        print_warning "Check log: $LOG_FILE"
        ((FAILED_COUNT++))
    fi
    
    echo ""
    
    # Small delay to avoid rate limiting
    sleep 2
    
done < "$ACTIONS_FILE"

# Print summary
print_header "Summary"
echo "Total actions: $TOTAL_ACTIONS"
echo -e "${GREEN}Successful: $SUCCESS_COUNT${NC}"
echo -e "${RED}Failed: $FAILED_COUNT${NC}"
echo -e "${YELLOW}Skipped: $SKIPPED_COUNT${NC}"
echo ""
print_info "Logs saved to: $LOG_DIR"

# Create summary file
SUMMARY_FILE="${LOG_DIR}/summary.txt"
{
    echo "Bulk Mirror Summary"
    echo "==================="
    echo "Date: $(date)"
    echo "Enterprise URL: $ENTERPRISE_URL"
    echo "Organization: $ORG_NAME"
    echo ""
    echo "Results:"
    echo "  Total: $TOTAL_ACTIONS"
    echo "  Successful: $SUCCESS_COUNT"
    echo "  Failed: $FAILED_COUNT"
    echo "  Skipped: $SKIPPED_COUNT"
    echo ""
    
    if [ $FAILED_COUNT -gt 0 ]; then
        echo "Failed actions:"
        grep -l "Failed" ${LOG_DIR}/*.log | while read -r log; do
            basename "$log" .log
        done
    fi
} > "$SUMMARY_FILE"

print_info "Summary saved to: $SUMMARY_FILE"

# Exit with error if any failed
if [ $FAILED_COUNT -gt 0 ]; then
    exit 1
fi

exit 0

