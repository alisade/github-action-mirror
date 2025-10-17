# GitHub Action Mirror - Complete Toolkit

A comprehensive solution for mirroring GitHub Actions from github.com to GitHub Enterprise Server.

## 📁 What's Included

### 📖 Documentation

| File | Purpose | Start Here If... |
|------|---------|------------------|
| **QUICKSTART.md** | 5-minute setup guide | You want to mirror one action quickly |
| **EXAMPLE_WALKTHROUGH.md** | Complete step-by-step example | You want detailed instructions with a real example |
| **README.md** | Overview and methods | You want to understand the options available |
| **ARCHITECTURE.md** | Technical deep dive | You want to understand how it works |
| **INDEX.md** | This file - navigation guide | You're not sure where to start |

### 🛠️ Scripts

| File | Purpose | Usage |
|------|---------|-------|
| **mirror-action.sh** | Mirror a single action | `./mirror-action.sh <source> <dest> <url>` |
| **bulk-mirror.sh** | Mirror multiple actions | `./bulk-mirror.sh common-actions.txt <url> <org>` |
| **update-workflows.sh** | Update workflow files | `./update-workflows.sh .github/workflows <url> <org>` |

### 📋 Configuration Files

| File | Purpose |
|------|---------|
| **.env.example** | Environment configuration template |
| **common-actions.txt** | List of popular actions to mirror |
| **sync-action.yml** | GitHub workflow for automated sync |

### 📝 Examples

| File | Purpose |
|------|---------|
| **example-workflow-before.yml** | Workflow using github.com actions |
| **example-workflow-after.yml** | Workflow using enterprise actions |

## 🚀 Quick Start Paths

### Path 1: Mirror One Action (Fastest)

```bash
cd ~/github-action-mirror

# 1. Create repo on GHES first (via web UI)
# 2. Run mirror script
./mirror-action.sh \
  amannn/action-semantic-pull-request \
  your-org/action-semantic-pull-request \
  github.enterprise.com

# 3. Update your workflows
# Change: uses: amannn/action-semantic-pull-request@v5
# To:     uses: your-org/action-semantic-pull-request@v5
```

**Read**: QUICKSTART.md

### Path 2: Complete Implementation (Recommended)

Follow the detailed walkthrough with a real example.

**Read**: EXAMPLE_WALKTHROUGH.md (start to finish)

### Path 3: Bulk Mirror Multiple Actions

```bash
cd ~/github-action-mirror

# 1. Edit common-actions.txt with actions you need
# 2. Create repos on GHES for each action
# 3. Run bulk mirror
./bulk-mirror.sh \
  common-actions.txt \
  github.enterprise.com \
  your-org
```

**Read**: 
1. common-actions.txt (edit this first)
2. QUICKSTART.md (section: "Bulk Migration Script")

### Path 4: Set Up Automated Sync

For keeping actions up-to-date automatically.

**Read**: 
1. sync-action.yml (the workflow)
2. EXAMPLE_WALKTHROUGH.md (Phase 4: Set Up Automated Sync)

## 📊 Decision Matrix

Choose your approach:

| Scenario | Use | Read |
|----------|-----|------|
| I need to mirror 1 action right now | mirror-action.sh | QUICKSTART.md |
| I'm new and want step-by-step help | Follow the example | EXAMPLE_WALKTHROUGH.md |
| I need to mirror 10+ actions | bulk-mirror.sh | README.md + QUICKSTART.md |
| I want to understand the architecture | Read the design docs | ARCHITECTURE.md |
| I want to automate updates | Set up sync workflow | sync-action.yml + EXAMPLE_WALKTHROUGH.md |
| I need to update many workflows | update-workflows.sh | QUICKSTART.md |

## 🎯 Common Tasks

### Task: Mirror a specific action

```bash
# 1. Create empty repo on GHES
# 2. Run:
./mirror-action.sh <github-repo> <enterprise-repo> <enterprise-url>
```

### Task: Update workflows to use enterprise actions

```bash
./update-workflows.sh /path/to/.github/workflows github.enterprise.com your-org
# Then review, test, and commit
```

### Task: Keep actions synchronized

1. Add `sync-action.yml` to each mirrored repo's `.github/workflows/`
2. Create `SYNC_TOKEN` secret in repository settings
3. Workflow runs daily automatically

### Task: Find which actions you're using

```bash
# In your project repo:
grep -rh "uses:" .github/workflows/ | \
  grep -v "^#" | \
  sort | uniq
```

## 🔧 Prerequisites

Before you start, ensure you have:

- [ ] GitHub Enterprise Server access
- [ ] Personal Access Token (PAT) with `repo` scope for GHES
- [ ] Git installed (`git --version`)
- [ ] Bash shell
- [ ] Permission to create repositories on GHES
- [ ] (Optional) Admin access for automated sync setup

## 🎓 Learning Path

### Level 1: Beginner
1. Read QUICKSTART.md
2. Mirror one action manually
3. Update one workflow file
4. Test it works

### Level 2: Intermediate  
1. Read EXAMPLE_WALKTHROUGH.md
2. Complete the full walkthrough
3. Set up automated sync
4. Mirror 3-5 commonly used actions

### Level 3: Advanced
1. Read ARCHITECTURE.md
2. Set up bulk mirroring for your org
3. Implement monitoring and alerting
4. Create custom sync strategies

## 📞 Support & Troubleshooting

### Common Issues

1. **"Authentication failed"**
   - Check your PAT token has `repo` scope
   - Verify token hasn't expired
   - Try SSH instead of HTTPS

2. **"Repository already exists"**
   - Create the repo on GHES before mirroring
   - Use `--mirror` which requires empty repo

3. **"Action not found in workflow"**
   - Check repo visibility (should be Internal)
   - Verify organization name is correct
   - Ensure tags were pushed

4. **"Sync workflow not running"**
   - Verify `SYNC_TOKEN` secret exists
   - Check token permissions
   - Review workflow syntax

See EXAMPLE_WALKTHROUGH.md (Troubleshooting section) for more.

## 📈 Next Steps After Setup

1. **Document your mirrored actions**
   - Create a registry/catalog
   - Document version pinning strategy
   - Share with your team

2. **Set up monitoring**
   - Alert on sync failures
   - Track action usage
   - Monitor for security updates

3. **Create policies**
   - Action approval process
   - Update review procedures
   - Security scanning requirements

4. **Train your team**
   - How to use enterprise-hosted actions
   - When to request new actions
   - How to report issues

## 🔐 Security Best Practices

1. **Review before mirroring**: Always review action code
2. **Pin versions**: Use specific versions or commit SHAs
3. **Audit regularly**: Scan for vulnerabilities
4. **Control access**: Limit who can update mirrors
5. **Monitor upstream**: Watch for security advisories

See ARCHITECTURE.md (Security Model section) for details.

## 📚 File Reference

### Documentation Files
- **INDEX.md** (this file): Navigation and quick reference
- **README.md**: Overview, methods, and best practices
- **QUICKSTART.md**: Fast setup guide
- **EXAMPLE_WALKTHROUGH.md**: Complete step-by-step example
- **ARCHITECTURE.md**: Technical implementation details

### Executable Scripts
- **mirror-action.sh**: Core mirroring script
- **bulk-mirror.sh**: Batch mirroring script
- **update-workflows.sh**: Workflow update automation

### Configuration
- **.env.example**: Environment variables template
- **common-actions.txt**: List of actions to mirror
- **sync-action.yml**: Automated sync workflow

### Examples
- **example-workflow-before.yml**: Before migration
- **example-workflow-after.yml**: After migration

## 🤝 Contributing

To add more actions to mirror:
1. Edit `common-actions.txt`
2. Add the action in format: `owner/repo-name`
3. Run bulk-mirror.sh

## 📄 License

This toolkit is provided as-is for use in enterprise environments.

## 🆘 Getting Help

1. Check the documentation in this directory
2. Review EXAMPLE_WALKTHROUGH.md troubleshooting section
3. Consult your GHES documentation
4. Check upstream action documentation

---

**Ready to start?**

→ For quickest start: Read **QUICKSTART.md**  
→ For guided tutorial: Read **EXAMPLE_WALKTHROUGH.md**  
→ For understanding: Read **ARCHITECTURE.md**

