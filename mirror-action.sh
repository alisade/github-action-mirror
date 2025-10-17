#!/bin/bash

# Script to mirror a GitHub Action from github.com to GitHub Enterprise Server
# Usage: ./mirror-action.sh <source-repo> <destination-repo>
# Example: ./mirror-action.sh amannn/action-semantic-pull-request your-org/action-semantic-pull-request

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check arguments
if [ $# -lt 2 ]; then
    print_error "Usage: $0 <source-repo> <destination-repo> [enterprise-url]"
    echo "Example: $0 amannn/action-semantic-pull-request your-org/action-semantic-pull-request github.enterprise.com"
    exit 1
fi

SOURCE_REPO=$1
DEST_REPO=$2
ENTERPRISE_URL=${3:-"github.enterprise.com"}

# Extract repo name for local directory
REPO_NAME=$(basename "$SOURCE_REPO")
TEMP_DIR="/tmp/mirror-${REPO_NAME}-$$"

print_info "Starting mirror process..."
print_info "Source: https://github.com/${SOURCE_REPO}"
print_info "Destination: https://${ENTERPRISE_URL}/${DEST_REPO}"

# Create temporary directory
mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR"

# Clone the source repository as a mirror
print_info "Cloning source repository (this may take a while)..."
if ! git clone --mirror "https://github.com/${SOURCE_REPO}.git"; then
    print_error "Failed to clone source repository"
    rm -rf "$TEMP_DIR"
    exit 1
fi

cd "${REPO_NAME}.git"

# Show repository stats
print_info "Repository statistics:"
BRANCH_COUNT=$(git branch -a | wc -l | tr -d ' ')
TAG_COUNT=$(git tag | wc -l | tr -d ' ')
echo "  Branches: $BRANCH_COUNT"
echo "  Tags: $TAG_COUNT"

# Add enterprise remote and push
print_info "Setting up enterprise remote..."
git remote set-url origin "https://${ENTERPRISE_URL}/${DEST_REPO}.git"

print_info "Pushing to enterprise server..."
if ! git push --mirror; then
    print_error "Failed to push to enterprise server"
    print_warning "This might be due to:"
    echo "  1. Repository doesn't exist on enterprise server (create it first)"
    echo "  2. Authentication issues (check your credentials)"
    echo "  3. Network connectivity problems"
    cd - > /dev/null
    rm -rf "$TEMP_DIR"
    exit 1
fi

print_info "Verifying push..."
REMOTE_BRANCHES=$(git ls-remote --heads origin | wc -l | tr -d ' ')
REMOTE_TAGS=$(git ls-remote --tags origin | wc -l | tr -d ' ')
echo "  Remote branches: $REMOTE_BRANCHES"
echo "  Remote tags: $REMOTE_TAGS"

# Cleanup
cd - > /dev/null
rm -rf "$TEMP_DIR"

print_info "✓ Mirror completed successfully!"
echo ""
print_info "Next steps:"
echo "  1. Verify the repository at: https://${ENTERPRISE_URL}/${DEST_REPO}"
echo "  2. Update your workflows to use: ${DEST_REPO}@<version>"
echo "  3. Set up automated sync (see sync-action.yml)"
echo ""
print_info "Example workflow usage:"
echo "  - uses: ${DEST_REPO}@v5"

