# Complete Walkthrough Example

This document walks through a complete example of mirroring `amannn/action-semantic-pull-request` to your enterprise server.

## Prerequisites Checklist

- [ ] Access to GitHub Enterprise Server (GHES)
- [ ] Personal Access Token (PAT) with `repo` scope for GHES
- [ ] Git installed locally
- [ ] Admin or org owner privileges (to create repositories)
- [ ] A project repository that uses the action

## Step-by-Step Walkthrough

### Phase 1: Preparation

#### 1.1 Create Organization on GHES (if needed)

Navigate to your GHES instance:
```
https://github.enterprise.com/organizations/new
```

Create organization: `actions-mirror` (or your preferred name)

#### 1.2 Generate Personal Access Token

1. Go to: `https://github.enterprise.com/settings/tokens`
2. Click "Generate new token (classic)"
3. Name: "Action Mirror Token"
4. Scopes: Check `repo` (full control of private repositories)
5. Generate and save the token: `ghp_abc123...`

#### 1.3 Set up Git credentials

```bash
# Option A: Use credential helper (recommended)
git config --global credential.helper osxkeychain

# Option B: Use SSH keys
# Add your SSH key to GHES: https://github.enterprise.com/settings/keys
```

### Phase 2: Mirror the Action

#### 2.1 Create repository on GHES

1. Go to: `https://github.enterprise.com/actions-mirror`
2. Click "New repository"
3. Repository name: `action-semantic-pull-request`
4. Visibility: **Internal** (recommended)
5. Do NOT initialize with README
6. Create repository

#### 2.2 Run the mirror script

```bash
cd ~/github-action-mirror

# Make sure script is executable
chmod +x mirror-action.sh

# Run the mirror
./mirror-action.sh \
  amannn/action-semantic-pull-request \
  actions-mirror/action-semantic-pull-request \
  github.enterprise.com
```

**Expected output**:
```
[INFO] Starting mirror process...
[INFO] Source: https://github.com/amannn/action-semantic-pull-request
[INFO] Destination: https://github.enterprise.com/actions-mirror/action-semantic-pull-request
[INFO] Cloning source repository (this may take a while)...
Cloning into bare repository 'action-semantic-pull-request.git'...
[INFO] Repository statistics:
  Branches: 5
  Tags: 45
[INFO] Setting up enterprise remote...
[INFO] Pushing to enterprise server...
```

You'll be prompted for credentials (use your PAT):
```
Username for 'https://github.enterprise.com': your-username
Password for 'https://your-username@github.enterprise.com': ghp_abc123...
```

#### 2.3 Verify the mirror

Visit: `https://github.enterprise.com/actions-mirror/action-semantic-pull-request`

Check:
- [ ] All branches are present
- [ ] All tags are present (v5, v5.0.2, etc.)
- [ ] Latest commit matches upstream

### Phase 3: Update Your Workflows

#### 3.1 Find workflows using the action

```bash
# Navigate to your project repository
cd ~/projects/your-project

# Find all workflows using the action
grep -r "amannn/action-semantic-pull-request" .github/workflows/
```

**Example output**:
```
.github/workflows/pr-check.yml:      - uses: amannn/action-semantic-pull-request@v5
```

#### 3.2 Update workflow files

**Before** (`.github/workflows/pr-check.yml`):
```yaml
name: PR Check

on:
  pull_request:
    types: [opened, edited, synchronize]

jobs:
  semantic-pr:
    runs-on: ubuntu-latest
    steps:
      - uses: amannn/action-semantic-pull-request@v5
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

**After**:
```yaml
name: PR Check

on:
  pull_request:
    types: [opened, edited, synchronize]

jobs:
  semantic-pr:
    runs-on: ubuntu-latest
    steps:
      - uses: actions-mirror/action-semantic-pull-request@v5
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

Or use the automated script:

```bash
cd ~/projects/your-project

~/github-action-mirror/update-workflows.sh \
  .github/workflows \
  github.enterprise.com \
  actions-mirror
```

#### 3.3 Review and commit changes

```bash
# Review changes
git diff .github/workflows/

# If satisfied, commit
git add .github/workflows/
git commit -m "Use enterprise-hosted semantic PR action"
git push origin main
```

### Phase 4: Set Up Automated Sync

#### 4.1 Create sync token

1. Go to: `https://github.enterprise.com/settings/tokens`
2. Generate new token: "Action Sync Token"
3. Scopes: `repo`
4. Save token

#### 4.2 Add token to repository secrets

1. Go to: `https://github.enterprise.com/actions-mirror/action-semantic-pull-request/settings/secrets/actions`
2. Click "New repository secret"
3. Name: `SYNC_TOKEN`
4. Value: [paste token]
5. Add secret

#### 4.3 Add sync workflow

```bash
# Clone your mirrored action repository
git clone https://github.enterprise.com/actions-mirror/action-semantic-pull-request.git
cd action-semantic-pull-request

# Create workflows directory
mkdir -p .github/workflows

# Copy the sync workflow
cp ~/github-action-mirror/sync-action.yml .github/workflows/

# Edit to customize source repository
nano .github/workflows/sync-action.yml
```

Update the `source_repo` default value:
```yaml
inputs:
  source_repo:
    description: 'Source repository'
    required: true
    default: 'amannn/action-semantic-pull-request'  # Already correct!
```

Commit and push:
```bash
git add .github/workflows/sync-action.yml
git commit -m "Add automated sync workflow"
git push origin main
```

#### 4.4 Test the sync

1. Go to: `https://github.enterprise.com/actions-mirror/action-semantic-pull-request/actions`
2. Click "Sync Action from GitHub.com"
3. Click "Run workflow"
4. Watch it run and verify success

### Phase 5: Testing

#### 5.1 Create a test PR

In your project repository:

```bash
# Create a test branch
git checkout -b test/semantic-pr-action

# Make a small change
echo "# Test" >> README.md
git add README.md
git commit -m "feat: test semantic PR action from enterprise"
git push origin test/semantic-pr-action
```

#### 5.2 Open PR and verify

1. Create PR on GHES
2. Watch the PR check workflow run
3. Verify the semantic PR action runs successfully
4. Check logs to confirm it's using the enterprise-hosted action

#### 5.3 Test invalid PR title

```bash
# Create another test branch with invalid title
git checkout -b another-test
echo "# Test 2" >> README.md
git add README.md
git commit -m "this is not semantic"
git push origin another-test
```

Create PR with title: "this is not semantic"
- Should fail the check ✓

### Phase 6: Bulk Mirror (Optional)

If you want to mirror multiple actions:

#### 6.1 Edit common-actions.txt

```bash
cd ~/github-action-mirror
nano common-actions.txt
```

Add the actions you use:
```
actions/checkout
actions/setup-node
amannn/action-semantic-pull-request
docker/build-push-action
```

#### 6.2 Create repositories on GHES

For each action in the list, create a repository:
- `actions-mirror/checkout`
- `actions-mirror/setup-node`
- `actions-mirror/action-semantic-pull-request` (already exists)
- `actions-mirror/build-push-action`

#### 6.3 Run bulk mirror

```bash
./bulk-mirror.sh \
  common-actions.txt \
  github.enterprise.com \
  actions-mirror
```

Review the logs:
```bash
# Check summary
cat mirror-logs-*/summary.txt

# Check individual logs if any failed
cat mirror-logs-*/setup-node.log
```

## Verification Checklist

- [ ] Action repository exists on GHES
- [ ] All tags are present
- [ ] Workflows updated to use GHES action
- [ ] Test PR validates correctly
- [ ] Automated sync is configured
- [ ] Sync workflow runs successfully

## Maintenance Tasks

### Weekly
- [ ] Check sync workflow runs
- [ ] Review failed syncs

### Monthly
- [ ] Audit action usage
- [ ] Remove unused actions
- [ ] Security scan dependencies

### Quarterly
- [ ] Review access controls
- [ ] Update documentation
- [ ] Test disaster recovery

## Troubleshooting

### Problem: Authentication failed during push

**Solution**: Check your token has correct permissions
```bash
# Test authentication
curl -H "Authorization: token YOUR_TOKEN" \
  https://github.enterprise.com/api/v3/user
```

### Problem: Repository already exists error

**Solution**: The repository must be created (empty) first on GHES before mirroring.

### Problem: Action not found in workflow

**Solution**: Check repository visibility
- Make it "Internal" so all org repos can use it
- Or grant specific access in repository settings

### Problem: Sync workflow not running

**Solution**: Check:
1. Token has correct permissions
2. Token is not expired
3. Workflow file has no syntax errors

## Next Steps

1. Mirror other commonly used actions
2. Document your mirrored actions in a central location
3. Set up monitoring/alerting for sync failures
4. Create policy for reviewing action updates
5. Train team on using enterprise-hosted actions

## Resources

- **Your mirrored action**: `https://github.enterprise.com/actions-mirror/action-semantic-pull-request`
- **GHES Actions docs**: Check your GHES documentation
- **Upstream action**: `https://github.com/amannn/action-semantic-pull-request`

