#!/bin/bash

# Script to update workflow files to use enterprise-hosted actions
# Usage: ./update-workflows.sh <workflow-directory> <enterprise-url>
# Example: ./update-workflows.sh .github/workflows github.enterprise.com

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_action() {
    echo -e "${BLUE}[ACTION]${NC} $1"
}

# Check arguments
if [ $# -lt 2 ]; then
    echo "Usage: $0 <workflow-directory> <enterprise-url> [org-name]"
    echo "Example: $0 .github/workflows github.enterprise.com my-org"
    exit 1
fi

WORKFLOW_DIR=$1
ENTERPRISE_URL=$2
ORG_NAME=${3:-"your-org"}

# Verify directory exists
if [ ! -d "$WORKFLOW_DIR" ]; then
    print_warning "Directory $WORKFLOW_DIR does not exist"
    exit 1
fi

print_info "Scanning workflow files in $WORKFLOW_DIR"

# Define actions to replace (add more as needed)
declare -A ACTION_MAP=(
    ["amannn/action-semantic-pull-request"]="${ORG_NAME}/action-semantic-pull-request"
    ["actions/checkout"]="${ORG_NAME}/checkout"
    ["actions/setup-node"]="${ORG_NAME}/setup-node"
    ["actions/setup-python"]="${ORG_NAME}/setup-python"
    # Add more mappings here
)

# Find all YAML workflow files
WORKFLOW_FILES=$(find "$WORKFLOW_DIR" -type f \( -name "*.yml" -o -name "*.yaml" \))

if [ -z "$WORKFLOW_FILES" ]; then
    print_warning "No workflow files found in $WORKFLOW_DIR"
    exit 0
fi

print_info "Found $(echo "$WORKFLOW_FILES" | wc -l | tr -d ' ') workflow files"
echo ""

# Process each file
for file in $WORKFLOW_FILES; do
    print_action "Processing: $file"
    modified=false
    
    # Create backup
    cp "$file" "${file}.backup"
    
    # Check and replace each action
    for github_action in "${!ACTION_MAP[@]}"; do
        enterprise_action="${ACTION_MAP[$github_action]}"
        
        if grep -q "uses: $github_action@" "$file"; then
            print_info "  Found: $github_action"
            print_info "  Replacing with: $enterprise_action"
            
            # Replace the action reference
            sed -i.tmp "s|uses: $github_action@|uses: $enterprise_action@|g" "$file"
            rm -f "${file}.tmp"
            modified=true
        fi
    done
    
    if [ "$modified" = true ]; then
        echo "  ✓ Modified"
    else
        echo "  - No changes needed"
        rm -f "${file}.backup"
    fi
    echo ""
done

print_info "Summary of changes:"
echo "  Backup files: *.backup (review and delete if satisfied)"
echo ""
print_info "Next steps:"
echo "  1. Review the changes: git diff $WORKFLOW_DIR"
echo "  2. Test the workflows"
echo "  3. Commit the changes: git add $WORKFLOW_DIR && git commit -m 'Update to enterprise-hosted actions'"
echo "  4. Delete backups: rm -f ${WORKFLOW_DIR}/*.backup"

