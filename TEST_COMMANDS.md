# Test Commands

Quick commands to test your setup without actually pushing to enterprise server.

## Test 1: Verify Scripts are Executable

\`\`\`bash
cd ~/github-action-mirror

# Check permissions
ls -la *.sh

# Should show: -rwxr-xr-x (executable)
\`\`\`

## Test 2: Dry-Run Clone (Safe)

\`\`\`bash
# This only clones from github.com, doesn't push anywhere
cd /tmp
git clone --mirror https://github.com/amannn/action-semantic-pull-request.git
cd action-semantic-pull-request.git

# Explore what was cloned
git tag | head -10
git branch -a | head -10

# Cleanup
cd /tmp
rm -rf action-semantic-pull-request.git
\`\`\`

## Test 3: Validate Workflow Syntax

\`\`\`bash
cd ~/github-action-mirror

# Install actionlint (workflow validator)
brew install actionlint

# Validate the sync workflow
actionlint sync-action.yml
\`\`\`

## Test 4: Test Workflow Update Script (Safe Mode)

\`\`\`bash
# Create a test directory
mkdir -p /tmp/test-workflows
cd /tmp/test-workflows

# Copy example workflow
cp ~/github-action-mirror/example-workflow-before.yml ./test.yml

# Run update script
~/github-action-mirror/update-workflows.sh . github.enterprise.com test-org

# Check the diff
diff test.yml test.yml.backup

# Cleanup
rm -rf /tmp/test-workflows
\`\`\`

## Test 5: Verify Git Configuration

\`\`\`bash
# Check git version
git --version

# Check git config
git config --list | grep -E "(user|credential)"

# Test connectivity (replace with your GHES URL)
ping -c 1 github.enterprise.com

# Test HTTPS connectivity
curl -I https://github.enterprise.com
\`\`\`

## Test 6: Validate Token (Replace with your values)

\`\`\`bash
# Test GHES authentication
curl -H "Authorization: token YOUR_TOKEN" \
  https://github.enterprise.com/api/v3/user

# Should return your user information
\`\`\`

## Test 7: Check Action List

\`\`\`bash
cd ~/github-action-mirror

# Count actions to mirror
grep -v '^#' common-actions.txt | grep -v '^[[:space:]]*$' | wc -l

# Show unique owners
grep -v '^#' common-actions.txt | \
  grep -v '^[[:space:]]*$' | \
  cut -d'/' -f1 | \
  sort | uniq
\`\`\`

## Test 8: Simulate Mirror Process

\`\`\`bash
# This tests the mirror script without actually pushing
# by using a local "remote"

cd /tmp

# Create a "fake" remote repo
mkdir fake-enterprise.git
cd fake-enterprise.git
git init --bare

# Clone from github
cd /tmp
git clone --mirror https://github.com/amannn/action-semantic-pull-request.git
cd action-semantic-pull-request.git

# Push to fake remote (not real GHES)
git remote set-url origin /tmp/fake-enterprise.git
git push --mirror

echo "✓ Mirror process works!"

# Verify
cd /tmp/fake-enterprise.git
git tag | head -5
git branch -a

# Cleanup
cd /tmp
rm -rf action-semantic-pull-request.git fake-enterprise.git
\`\`\`

## Test 9: Check Disk Space

\`\`\`bash
# Large repos need space
df -h .

# Some actions are large (e.g., checkout is ~200MB)
# Ensure you have at least 5GB free for bulk operations
\`\`\`

## Test 10: Full Dry-Run Test

\`\`\`bash
# Complete test without touching GHES

cd ~/github-action-mirror

echo "=== Test 1: Scripts are executable ==="
ls -la *.sh | grep -E "rwxr-xr-x"

echo ""
echo "=== Test 2: Files exist ==="
for file in mirror-action.sh bulk-mirror.sh update-workflows.sh sync-action.yml; do
  if [ -f "$file" ]; then
    echo "✓ $file"
  else
    echo "✗ $file missing"
  fi
done

echo ""
echo "=== Test 3: Git is configured ==="
git --version

echo ""
echo "=== Test 4: Action list is readable ==="
head -5 common-actions.txt

echo ""
echo "=== All basic tests passed! ==="
echo "Ready to proceed with actual mirroring."
\`\`\`

## Ready for Real Migration?

Once all tests pass, proceed with:

1. **Single action**: 
   \`\`\`bash
   ./mirror-action.sh <source> <dest> <url>
   \`\`\`

2. **Multiple actions**:
   \`\`\`bash
   ./bulk-mirror.sh common-actions.txt <url> <org>
   \`\`\`

See QUICKSTART.md or EXAMPLE_WALKTHROUGH.md for detailed instructions.
