# GitHub Branch Protection PowerShell Scripts

A comprehensive PowerShell solution for testing GitHub API connectivity and permissions required for branch protection management. This repository contains PowerShell scripts designed specifically for Windows environments to validate GitHub API access before implementing branch protection rules.

## Features

- **PowerShell Native**: Built specifically for Windows PowerShell environments
- **GitHub API Testing**: Comprehensive validation of GitHub API connectivity
- **Permission Verification**: Tests all required permissions for branch protection
- **Default Organization**: Pre-configured for "org" organization
- **Team Resolution**: Resolves team slugs to team IDs automatically
- **Rate Limit Monitoring**: Checks and reports GitHub API rate limit status
- **Repository Access**: Validates repository enumeration permissions
- **Comprehensive Logging**: Detailed colored output with clear status indicators
- **Error Handling**: Robust error handling with specific troubleshooting guidance

## Requirements

- Windows PowerShell 5.1+ or PowerShell Core 6.0+
- GitHub Personal Access Token with appropriate permissions:
  - `repo` (Full control of private repositories)
  - `read:org` (Read org and team membership)
  - `admin:org` (if managing team restrictions)
- Access to the target GitHub organization

## Quick Start

No installation required - just run the PowerShell script directly!

## Usage

### Method 1: Direct PowerShell Execution

```powershell
# Basic usage with default organization (org)
.\Test-GitHubConnection.ps1 -GitHubToken "ghp_your_token_here" -TeamName "deployment-team"

# With custom organization
.\Test-GitHubConnection.ps1 -GitHubToken "ghp_your_token_here" -Organization "myorg" -TeamName "reviewers"

# With verbose output for debugging
.\Test-GitHubConnection.ps1 -GitHubToken "ghp_your_token_here" -TeamName "deployment-team" -VerboseOutput
```

### Method 2: Using Environment Variable

```powershell
# Set token as environment variable for security
$env:GITHUB_TOKEN = "ghp_your_token_here"

# Run without specifying token parameter
.\Test-GitHubConnection.ps1 -TeamName "deployment-team"
```

### Method 3: Interactive Batch File

```cmd
# Run the batch file for guided setup
.\test-github-connection.bat

# Or use the simplified runner
.\run.bat test --token ghp_your_token --team deployment-team
```

## What the Script Tests

The PowerShell script performs comprehensive validation of your GitHub setup:

### 1. **Basic GitHub API Connection**
- Validates your GitHub token authentication
- Confirms access to the specified organization
- Tests basic API connectivity

### 2. **Rate Limit Status**
- Checks current GitHub API rate limit usage
- Warns if rate limits are approaching
- Shows when rate limits will reset

### 3. **Repository Access**
- Tests ability to enumerate repositories in the organization
- Identifies sandbox repositories that would be excluded
- Validates repository-level permissions

### 4. **Team Access and Resolution**
- Resolves team slugs to numeric team IDs
- Validates team exists and is accessible
- Confirms team read permissions

### 5. **Branch Protection API Access**
- Tests branch protection API permissions
- Uses sample repository to validate access
- Confirms ability to read protection settings

## PowerShell Parameters

```powershell
-GitHubToken <string>         GitHub Personal Access Token (or use $env:GITHUB_TOKEN)
-Organization <string>        GitHub organization name (defaults to "org")
-TeamName <string>           GitHub team name or ID required for approvals (required)
-VerboseOutput               Enable detailed verbose output for debugging
```

## Files Included

- **`Test-GitHubConnection.ps1`** - Main PowerShell connection test script
- **`test-github-connection.bat`** - Interactive batch file launcher
- **`run.bat`** - Simplified command runner
- **`PowerShell-README.md`** - Detailed PowerShell documentation
- **`PowerShell-Usage-Examples.md`** - Comprehensive usage examples
- **`config.example.yaml`** - Example configuration (for reference)

## GitHub Token Permissions

Your GitHub token needs the following permissions:

- `repo` (Full control of private repositories)
- `read:org` (Read org and team membership)
- `admin:org` (Full control of orgs and teams) - if managing team restrictions

## Sample Output

### Successful Test
```
[*] GitHub Branch Protection - Connection Test
============================================================

[i] Configuration:
  Organization: org
  Team: deployment-team
  Token: ghp_**********************abcd

[i] Testing basic GitHub API connection...
[+]   Successfully authenticated as: username
[+]   Successfully accessed organization: org

[i] Checking GitHub API rate limit status...
[+]   Rate limit: 4999/5000 requests remaining

[i] Testing repository access...
[+]   Successfully retrieved repository list (5 repositories shown)

[i] Testing team access...
[+]   Successfully resolved team 'deployment-team' to ID: 12345

[i] Testing branch protection API access...
[+]   API access confirmed using repository sample-repo

[*] Test Summary
==================================================
[+] All tests passed! Your configuration should work with the main branch protection script.
```

### Failed Test
```
[i] Testing basic GitHub API connection...
[x] Authentication failed. Please check your GitHub token.
[!] Ensure your token has the required permissions: repo, read:org

[*] Test Summary
==================================================
[x] 1 out of 5 tests failed.
[!] Please resolve the above issues before running the main script.
```

## Troubleshooting

### Common Issues

1. **"Authentication failed"**: Check that your GitHub token is valid and has required permissions
2. **"Organization not found"**: Verify organization name and ensure your token has access
3. **"Team not found"**: Confirm team name/slug is correct and token has `read:org` permission
4. **"Rate limit exceeded"**: Wait for rate limit reset (time shown in output)
5. **"Execution Policy"**: Use `-ExecutionPolicy Bypass` or configure PowerShell execution policy

### Debug Mode

Use `-VerboseOutput` parameter for detailed diagnostic information:

```powershell
.\Test-GitHubConnection.ps1 -GitHubToken "token" -TeamName "team" -VerboseOutput
```

### Execution Policy Issues

If you encounter PowerShell execution policy errors:

```powershell
# Temporarily bypass for testing
powershell -ExecutionPolicy Bypass -File "Test-GitHubConnection.ps1" -GitHubToken "token" -TeamName "team"

# Or set policy for current user
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

## Next Steps

After successful testing with this PowerShell script, you can:

1. **Implement the full branch protection system** using the original Python scripts
2. **Use the validated configuration** to set up automated branch protection
3. **Integrate with CI/CD pipelines** for automated repository management
4. **Customize the PowerShell script** for your specific organizational needs

## Documentation

- **`PowerShell-README.md`** - Detailed technical documentation
- **`PowerShell-Usage-Examples.md`** - Comprehensive usage examples
- **`QUICK_START.md`** - Quick start guide for immediate use

## License

This project is provided as-is for educational and operational purposes.
