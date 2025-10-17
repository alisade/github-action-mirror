# Mirroring GitHub Actions to Enterprise Server

This guide shows you how to mirror GitHub Actions from github.com to your GitHub Enterprise Server (GHES).

## Overview

When using GitHub Enterprise Server, you may want to:
- Host actions internally for security/compliance
- Ensure availability independent of github.com
- Review and control action versions
- Reduce external dependencies

## Method 1: Manual Repository Mirror

### Step 1: Clone the Action from GitHub.com

```bash
# Clone the action you want to mirror
git clone --mirror https://github.com/amannn/action-semantic-pull-request.git
cd action-semantic-pull-request.git
```

### Step 2: Push to Your Enterprise Server

```bash
# Add your enterprise server as a remote
# Replace with your actual GHES URL
git remote set-url origin https://github.enterprise.com/your-org/action-semantic-pull-request.git

# Push all branches and tags
git push --mirror
```

### Step 3: Update Workflows to Use Enterprise Action

Before:
```yaml
- uses: amannn/action-semantic-pull-request@v5
  env:
    GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

After:
```yaml
- uses: your-org/action-semantic-pull-request@v5
  env:
    GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

## Method 2: Automated Sync with GitHub Actions

Create a workflow that automatically syncs the action from github.com to your enterprise server.

See `sync-action.yml` for a complete example.

## Method 3: Using Git Submodules (Not Recommended)

While possible, using submodules is not recommended as GitHub Actions don't handle them well.

## Best Practices

1. **Version Pinning**: Always pin to specific versions or commit SHAs
   ```yaml
   - uses: your-org/action-semantic-pull-request@v5.0.2
   # or
   - uses: your-org/action-semantic-pull-request@abc123def456
   ```

2. **Security Review**: Review action code before mirroring
   ```bash
   git clone https://github.com/amannn/action-semantic-pull-request.git
   cd action-semantic-pull-request
   # Review the code, especially action.yml and source files
   ```

3. **Regular Updates**: Set up automated sync or manual review process for updates

4. **Documentation**: Document which actions are mirrored and their update schedule

5. **Access Control**: Restrict who can update mirrored actions

## Bulk Migration Script

See `mirror-action.sh` for a script that automates the mirroring process.

## Troubleshooting

### Issue: Action not found
- Verify the repository exists on your GHES
- Check repository visibility (public/internal/private)
- Ensure workflows have access to the repository

### Issue: Action version not found
- Ensure tags were pushed with `--mirror` or `--tags`
- Verify the tag exists: `git tag -l`

### Issue: Permission denied
- Check your authentication (PAT token or SSH key)
- Verify you have write access to the destination repository

## Security Considerations

- **Code Review**: Always review action code before mirroring
- **Secrets**: Ensure secrets are not exposed in action code
- **Dependencies**: Review npm/pip dependencies for vulnerabilities
- **Updates**: Monitor upstream for security patches

