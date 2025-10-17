# Architecture and Implementation Details

## Overview

This solution provides a complete framework for mirroring GitHub Actions from github.com to a GitHub Enterprise Server (GHES).

## Components

### 1. Mirror Script (`mirror-action.sh`)

**Purpose**: Clone and push a single action from github.com to GHES.

**How it works**:
```
┌─────────────┐     Clone      ┌──────────────┐     Push      ┌──────────────┐
│ GitHub.com  │ ──────────────> │ Local Mirror │ ────────────> │    GHES      │
│   Action    │    --mirror     │   (temp)     │   --mirror    │   Action     │
└─────────────┘                 └──────────────┘               └──────────────┘
```

**Key features**:
- Uses `git clone --mirror` to get all branches, tags, and refs
- Atomic operation - either succeeds completely or fails safely
- Verification step to ensure data integrity
- Automatic cleanup of temporary files

### 2. Bulk Mirror Script (`bulk-mirror.sh`)

**Purpose**: Mirror multiple actions in batch.

**Process**:
```
Read actions list
     ↓
For each action:
  ├─> Run mirror-action.sh
  ├─> Log results
  └─> Rate limit delay
     ↓
Generate summary report
```

**Features**:
- Parallel processing with rate limiting
- Individual log files per action
- Summary report generation
- Error handling and retry logic

### 3. Automated Sync Workflow (`sync-action.yml`)

**Purpose**: Keep mirrored actions up-to-date automatically.

**Workflow**:
```
Schedule trigger (daily)
     ↓
Fetch upstream changes
     ↓
Compare commits ──> No changes ──> Exit
     ↓
   Changes detected
     ↓
Merge changes
     ↓
Sync tags
     ↓
Push to GHES
     ↓
Send notification
```

**Deployment**:
1. Place in `.github/workflows/` of each mirrored action repo
2. Create a PAT token with `repo` scope
3. Add as repository secret: `SYNC_TOKEN`

### 4. Workflow Update Script (`update-workflows.sh`)

**Purpose**: Update existing workflows to use GHES-hosted actions.

**Logic**:
```
Scan workflow directory
     ↓
For each .yml/.yaml file:
  ├─> Read file
  ├─> Find action references
  ├─> Replace github.com with GHES
  └─> Create backup
     ↓
Generate change report
```

## Security Model

### Access Control

```
┌─────────────────────────────────────────────┐
│         GitHub Enterprise Server            │
├─────────────────────────────────────────────┤
│                                             │
│  ┌─────────────────────────────────────┐   │
│  │  Mirrored Actions Organization      │   │
│  │  (e.g., "actions-mirror")           │   │
│  └─────────────────────────────────────┘   │
│                     │                       │
│         ┌──────────┼──────────┐            │
│         ↓          ↓           ↓            │
│    ┌────────┐ ┌────────┐ ┌────────┐        │
│    │Action 1│ │Action 2│ │Action 3│        │
│    │(intern)│ │(intern)│ │(intern)│        │
│    └────────┘ └────────┘ └────────┘        │
│                                             │
└─────────────────────────────────────────────┘
```

**Recommended settings**:
- Organization visibility: Internal
- Repository visibility: Internal (not public)
- Branch protection: Require PR reviews for updates
- Action permissions: Limit to specific teams

### Threat Model

**Threats mitigated**:
1. **Supply chain attacks**: Review code before mirroring
2. **Availability**: Local copy ensures uptime
3. **Unauthorized changes**: GHES access control
4. **Malicious updates**: Automated sync with approval gates

**Threats to consider**:
1. **Initial compromise**: Mirroring a malicious action
2. **Credential leakage**: Protect PAT tokens
3. **Insider threats**: Restrict write access
4. **Dependency vulnerabilities**: Regular audits

## Update Strategies

### Strategy 1: Automated Daily Sync (Recommended)

```yaml
# In sync-action.yml
schedule:
  - cron: '0 0 * * *'  # Daily at midnight
```

**Pros**: Always up-to-date, minimal manual effort
**Cons**: May pull breaking changes

### Strategy 2: Manual Review and Approval

```yaml
# In sync-action.yml
workflow_dispatch:  # Manual trigger only
```

**Pros**: Full control, review before update
**Cons**: Manual effort, may miss security patches

### Strategy 3: Hybrid Approach

```yaml
# Auto-sync with PR
on:
  schedule:
    - cron: '0 0 * * *'
  
jobs:
  sync:
    # Create PR instead of direct push
    # Requires: peter-evans/create-pull-request
```

**Pros**: Balance of automation and control
**Cons**: Requires PR review process

## Network Architecture

```
Developer Workstation
         │
         ↓
   GHES Workflows
         │
         ↓
   Mirrored Actions ────┐
         │              │
         ↓              │ (sync workflow)
   Docker Images        │
   Package Registries   │
                        ↓
                 GitHub.com (upstream)
```

**Network requirements**:
- GHES runners need outbound HTTPS (443) to sync
- Or use dedicated sync server with controlled access
- Consider air-gapped environments (manual sync)

## Monitoring and Observability

### Key Metrics

1. **Sync Success Rate**
   - Track via workflow runs
   - Alert on failures

2. **Age of Mirror**
   - Compare commit dates
   - Alert if > N days old

3. **Action Usage**
   - Track which actions are used
   - Prioritize updates

4. **Security Vulnerabilities**
   - Automated scanning
   - Dependabot alerts

### Logging

```
mirror-logs/
├── YYYYMMDD-HHMMSS/
│   ├── summary.txt
│   ├── action-1.log
│   ├── action-2.log
│   └── ...
```

## Disaster Recovery

### Backup Strategy

1. **Git is the backup**: All data in GHES repositories
2. **Regular GHES backups**: Follow GHES backup procedures
3. **Document action list**: Keep `common-actions.txt` updated

### Recovery Procedures

**Scenario 1: Lost mirror repository**
```bash
# Re-run mirror script
./mirror-action.sh <source> <dest> <enterprise-url>
```

**Scenario 2: Corrupted repository**
```bash
# Delete and re-mirror
# 1. Delete repo via GHES UI
# 2. Re-create and mirror
./mirror-action.sh <source> <dest> <enterprise-url>
```

**Scenario 3: GHES outage**
- Temporarily switch workflows to use github.com
- Re-mirror after recovery

## Performance Considerations

### Clone Performance

- Large actions (with history) may take time
- Use `--depth=1` for shallow clones (loses history)
- Consider local cache for frequent operations

### Rate Limiting

**GitHub.com**:
- Unauthenticated: 60 requests/hour
- Authenticated: 5000 requests/hour
- Git operations: No limit

**GHES**:
- Configured by admin
- Usually higher limits

### Concurrency

- Bulk mirror: Sequential with delays
- Can be parallelized with tools like GNU parallel
- Consider GHES server load

## Alternative Approaches

### Approach 1: Git Submodules
**Not recommended**: Actions don't support submodules well

### Approach 2: Artifact Registry
**Not supported**: GitHub doesn't have action registry

### Approach 3: Local Action (in .github/actions/)
**Use case**: For custom actions, not third-party

### Approach 4: Actions from GitHub.com with GHES Connect
**GHES Connect**: Allows using github.com actions
**Requirements**: GHES 3.0+, specific license
**Consideration**: Still external dependency

