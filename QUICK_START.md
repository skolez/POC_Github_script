# Quick Start Guide

This guide will help you get started with the GitHub Branch Protection Script quickly.

## Prerequisites

1. **Python 3.7+** installed on your system
2. **GitHub API Token** with appropriate permissions:
   - `repo` (Full control of private repositories)
   - `read:org` (Read org and team membership)
   - `admin:org` (if managing team restrictions)
3. **Access to GitHub Organization** where you want to configure branch protection

## Installation

1. **Clone or download** this repository
2. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

## Quick Setup

### Option 1: Environment Variables (Recommended)

Set these environment variables:

```bash
# Windows (PowerShell)
$env:GITHUB_TOKEN="your-github-token-here"
$env:GITHUB_ORG="your-organization-name"
$env:REQUIRED_TEAM="deployment-team"

# Linux/Mac (Bash)
export GITHUB_TOKEN="your-github-token-here"
export GITHUB_ORG="your-organization-name"
export REQUIRED_TEAM="deployment-team"
```

### Option 2: Configuration File

1. Copy `config.example.yaml` to `config.yaml`
2. Edit `config.yaml` with your settings:

```yaml
github_org: "your-organization-name"
github_token: "your-github-token-here"
required_team: "deployment-team"
```

## Quick Test

Test your configuration:

```bash
python test_connection.py
```

This will verify:
- ✅ GitHub API connection
- ✅ Organization access
- ✅ Team permissions
- ✅ Repository access
- ✅ Branch protection permissions

## Basic Usage

### 1. Preview Changes (Dry Run - Default)

See what would be changed without making any modifications:

```bash
python github_branch_protection.py --org myorg --team deployment-team
```

### 2. Apply Changes

Actually apply the branch protection rules:

```bash
python github_branch_protection.py --org myorg --team deployment-team --apply
```

### 3. Use Configuration File

```bash
python github_branch_protection.py --config config.yaml
```

## Common Use Cases

### Protect Specific Repositories Only

```bash
python github_branch_protection.py \
  --org myorg \
  --team deployment-team \
  --include-repos "critical-app,important-service,main-website"
```

### Exclude Test/Sandbox Repositories

```bash
python github_branch_protection.py \
  --org myorg \
  --team deployment-team \
  --exclude-repos "sandbox-repo,test-app,experimental-project"
```

### Custom Branches and Settings

```bash
python github_branch_protection.py \
  --org myorg \
  --team deployment-team \
  --branches "main,staging,prod" \
  --reviewers 2 \
  --require-code-owner-reviews
```

### Verbose Output for Debugging

```bash
python github_branch_protection.py \
  --org myorg \
  --team deployment-team \
  --verbose
```

## Easy Scripts

### Windows Users

Use the provided batch file:

```cmd
# Test connection
run.bat test

# Dry run
run.bat dry-run --org myorg --team deployment-team

# Apply changes
run.bat apply --org myorg --team deployment-team
```

### Linux/Mac Users

Use the provided shell script:

```bash
# Make executable (first time only)
chmod +x run.sh

# Test connection
./run.sh test

# Dry run
./run.sh dry-run --org myorg --team deployment-team

# Apply changes
./run.sh apply --org myorg --team deployment-team
```

## What the Script Does

The script will:

1. **Scan repositories** in your organization
2. **Filter out** archived and sandbox repositories
3. **Check branches**: `uat`, `train`, `production`, `validation` (by default)
4. **Configure protection** to require approvals from your specified team
5. **Show summary** of what was changed or would be changed

## Default Branch Protection Settings

- ✅ **Required Reviews**: 1 approving review (configurable)
- ✅ **Team Restrictions**: Only specified team can approve
- ✅ **Dismiss Stale Reviews**: When new commits are pushed
- ❌ **Code Owner Reviews**: Disabled (can be enabled)
- ❌ **Status Checks**: None required (can be configured)
- ❌ **Admin Enforcement**: Disabled (can be enabled)
- ❌ **Force Pushes**: Blocked
- ❌ **Branch Deletion**: Blocked

## Safety Features

- 🔒 **Dry-run by default**: Never makes changes unless you use `--apply`
- 🔍 **Preview mode**: Shows exactly what would be changed
- ⚠️ **Confirmation prompts**: When using the helper scripts
- 📝 **Comprehensive logging**: See exactly what's happening
- 🛡️ **Error handling**: Graceful handling of API errors and rate limits

## Troubleshooting

### "Organization not found"
- Check your `GITHUB_ORG` setting
- Ensure your token has access to the organization

### "Team not found"
- Verify the team name/slug is correct
- Check that your token has team read permissions

### "Rate limit exceeded"
- The script handles this automatically
- Wait a few minutes and try again

### "Insufficient permissions"
- Ensure your token has `repo` and `read:org` permissions
- For team restrictions, you may need `admin:org`

## Getting Help

- Run `python github_branch_protection.py --help` for all options
- Check `README.md` for detailed documentation
- Run `python example_usage.py` to see usage examples
- Use `--verbose` flag for detailed debug output

## Next Steps

1. **Test first**: Always run `python test_connection.py`
2. **Preview changes**: Use dry-run mode to see what would happen
3. **Start small**: Test with a few repositories first using `--include-repos`
4. **Apply gradually**: Apply to all repositories once you're confident
5. **Monitor**: Check that the protection rules work as expected

Happy protecting! 🛡️
