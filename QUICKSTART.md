# Quick Start Guide

## 5-Minute Setup

### Prerequisites
- Git installed
- Access to GitHub.com
- Write access to your GitHub Enterprise Server
- Personal Access Token (PAT) with `repo` scope for GHES

### Step 1: Create Repository on Enterprise Server
```bash
# On your GHES web interface:
# Navigate to: https://github.enterprise.com/organizations/your-org/repositories/new
# Repository name: action-semantic-pull-request
# Visibility: Internal or Private
# Don't initialize with README
```

### Step 2: Mirror the Action
```bash
# Clone the action from github.com
git clone --mirror https://github.com/amannn/action-semantic-pull-request.git
cd action-semantic-pull-request.git

# Push to your enterprise server
# Replace YOUR_TOKEN and github.enterprise.com with your values
git remote set-url origin https://YOUR_TOKEN@github.enterprise.com/your-org/action-semantic-pull-request.git
git push --mirror

# Cleanup
cd ..
rm -rf action-semantic-pull-request.git
```

### Step 3: Update Your Workflows
Find any workflows using the action:
```bash
cd /path/to/your/repo
grep -r "amannn/action-semantic-pull-request" .github/workflows/
```

Update them:
```yaml
# Before
- uses: amannn/action-semantic-pull-request@v5

# After
- uses: your-org/action-semantic-pull-request@v5
```

### Step 4: Test
Create a test PR to verify the action works from your enterprise server.

## Using the Automation Scripts

### Option A: Use the mirror script
```bash
chmod +x mirror-action.sh
./mirror-action.sh \
  amannn/action-semantic-pull-request \
  your-org/action-semantic-pull-request \
  github.enterprise.com
```

### Option B: Use the workflow update script
```bash
chmod +x update-workflows.sh
cd /path/to/your/repo
/path/to/update-workflows.sh .github/workflows github.enterprise.com your-org
```

## Common Actions to Mirror

Here are popular actions you might want to mirror:

1. **amannn/action-semantic-pull-request** - PR title validation
2. **actions/checkout** - Repository checkout
3. **actions/setup-node** - Node.js setup
4. **actions/setup-python** - Python setup
5. **actions/cache** - Dependency caching
6. **docker/build-push-action** - Docker builds
7. **aws-actions/configure-aws-credentials** - AWS authentication

## Troubleshooting

### Authentication Failed
```bash
# Use SSH instead of HTTPS
git remote set-url origin git@github.enterprise.com:your-org/action-semantic-pull-request.git
git push --mirror
```

### Repository Already Exists Error
The repository must exist on GHES before pushing. Create it via the web interface first.

### Action Not Found in Workflow
- Verify the repository is accessible (not private, or workflow has access)
- Check the organization and repository name are correct
- Ensure tags were pushed (`git ls-remote --tags origin`)

## Security Best Practices

1. **Review Code**: Always review action code before mirroring
   ```bash
   git clone https://github.com/amannn/action-semantic-pull-request.git
   cd action-semantic-pull-request
   # Review action.yml, package.json, and source code
   ```

2. **Pin Versions**: Use specific versions or commit SHAs
   ```yaml
   # Good
   - uses: your-org/action-semantic-pull-request@v5.0.2
   
   # Better (immutable)
   - uses: your-org/action-semantic-pull-request@abc123def456
   ```

3. **Audit Dependencies**: Check for vulnerable dependencies
   ```bash
   cd action-semantic-pull-request
   npm audit
   # or
   pip-audit
   ```

4. **Regular Updates**: Monitor upstream for security patches
   - Set up the automated sync workflow (see `sync-action.yml`)
   - Subscribe to GitHub security advisories
   - Review changelogs before updating

## Next Steps

- Set up automated sync (see `sync-action.yml`)
- Document your mirrored actions
- Create a central registry of approved actions
- Establish an update/review process

