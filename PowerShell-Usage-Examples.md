# PowerShell GitHub Connection Test - Usage Examples

This document provides comprehensive examples for using the `Test-GitHubConnection.ps1` PowerShell script.

## Prerequisites

1. **PowerShell 5.1 or later** (Windows PowerShell or PowerShell Core)
2. **GitHub Personal Access Token** with required permissions:
   - `repo` (Full control of private repositories)
   - `read:org` (Read org and team membership)
   - `admin:org` (if managing team restrictions)
3. **Internet connectivity** to reach GitHub API endpoints

## Basic Usage

### Minimum Required Parameters

The script requires only a GitHub token and team name. The organization defaults to "org":

```powershell
.\Test-GitHubConnection.ps1 -GitHubToken "ghp_your_token_here" -TeamName "deployment-team"
```

### Using Environment Variable for Token

Set the token as an environment variable for security:

```powershell
# Set environment variable
$env:GITHUB_TOKEN = "ghp_your_token_here"

# Run script without token parameter
.\Test-GitHubConnection.ps1 -TeamName "deployment-team"
```

### Custom Organization

Override the default "org" organization:

```powershell
.\Test-GitHubConnection.ps1 -GitHubToken "ghp_your_token_here" -Organization "mycompany" -TeamName "reviewers"
```

### Verbose Output for Debugging

Enable detailed output to troubleshoot issues:

```powershell
.\Test-GitHubConnection.ps1 -GitHubToken "ghp_your_token_here" -TeamName "deployment-team" -VerboseOutput
```

## Advanced Examples

### Using Numeric Team ID

If you know the numeric team ID instead of the team slug:

```powershell
.\Test-GitHubConnection.ps1 -GitHubToken "ghp_your_token_here" -TeamName "12345"
```

### Complete Example with All Parameters

```powershell
.\Test-GitHubConnection.ps1 `
    -GitHubToken "ghp_your_token_here" `
    -Organization "org" `
    -TeamName "deployment-approvers" `
    -VerboseOutput
```

### Running from Different Directory

```powershell
# Navigate to script directory
cd "C:\Path\To\Script\Directory"

# Or run with full path
& "C:\Path\To\Script\Directory\Test-GitHubConnection.ps1" -GitHubToken "ghp_your_token_here" -TeamName "deployment-team"
```

## Execution Policy

If you encounter execution policy errors, you can:

### Temporarily Bypass (Recommended for Testing)

```powershell
powershell -ExecutionPolicy Bypass -File "Test-GitHubConnection.ps1" -GitHubToken "ghp_your_token_here" -TeamName "deployment-team"
```

### Set Execution Policy for Current User

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Unblock Downloaded Script

If the script was downloaded from the internet:

```powershell
Unblock-File -Path "Test-GitHubConnection.ps1"
```

## Understanding the Output

### Successful Test Output

```
[i] Validating prerequisites...
[+] Prerequisites validation passed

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
[i]   Rate limit resets at: 12/15/2023 2:30:45 PM

[i] Testing repository access...
[+]   Successfully retrieved repository list (5 repositories shown)
[i]   Sample repositories:
[i]     - repo1 (active, private)
[i]     - repo2 (active, public)

[i] Testing team access...
[+]   Successfully resolved team 'deployment-team' to ID: 12345
[i]   Team description: Team responsible for deployment approvals
[i]   Team members count: 5

[i] Testing branch protection API access...
[+]   API access confirmed using repository repo1

[*] Test Summary
==================================================
[+] Basic Connection: Passed
   Authenticated as username, accessing org org
[+] Rate Limiting: Passed
   4999/5000 requests remaining, resets at 12/15/2023 2:30:45 PM
[+] Repository Access: Passed
   Successfully accessed 5 repositories
[+] Team Access: Passed
   Team 'deployment-team' resolved to ID 12345
[+] Branch Protection Access: Passed
   API access confirmed using repository repo1

[+] All tests passed! Your configuration should work with the main branch protection script.

[i] Next steps:
[i]   1. Run the main branch protection script in dry-run mode first
[i]   2. Review the proposed changes carefully
[i]   3. Apply changes using the --apply flag when ready

[+] All tests completed successfully!
[i] You can now run the main branch protection script with confidence.
```

### Failed Test Output

```
[i] Validating prerequisites...
[+] Prerequisites validation passed

[*] GitHub Branch Protection - Connection Test
============================================================

[i] Configuration:
  Organization: org
  Team: nonexistent-team
  Token: ghp_**********************abcd

[i] Testing basic GitHub API connection...
[x] Authentication failed. Please check your GitHub token.
[!] Ensure your token has the required permissions: repo, read:org
[x]   Failed to authenticate with GitHub API

[*] Test Summary
==================================================
[x] Basic Connection: Failed
   Authentication failed

[x] 1 out of 1 tests failed.

[!] Please resolve the above issues before running the main script.
[i] Common solutions:
[i]   - Verify your GitHub token has the required permissions
[i]   - Check that the organization and team names are correct
[i]   - Ensure your token has access to the specified organization

[x] Some tests failed. Please resolve the issues above.
```

## Common Issues and Solutions

### "Authentication failed"

**Cause**: Invalid or expired GitHub token
**Solution**: 
- Verify your token is correct
- Check token hasn't expired
- Ensure token has required permissions

### "Organization not found"

**Cause**: Organization doesn't exist or token lacks access
**Solution**:
- Verify organization name spelling
- Ensure your token has access to the organization
- Check if organization is private and requires membership

### "Team not found"

**Cause**: Team doesn't exist or token lacks team read permissions
**Solution**:
- Verify team name/slug is correct
- Ensure token has `read:org` permission
- Check if team exists in the specified organization

### "Rate limit exceeded"

**Cause**: Too many API requests in short time
**Solution**:
- Wait for rate limit to reset (shown in output)
- Use a token with higher rate limits if available

### "Execution Policy" errors

**Cause**: PowerShell execution policy restrictions
**Solution**:
- Use `-ExecutionPolicy Bypass` parameter
- Set execution policy: `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`
- Unblock the script file: `Unblock-File -Path "Test-GitHubConnection.ps1"`

## Integration with Main Script

After successful testing, you can run the main branch protection script:

```powershell
# If using Python version
python github_branch_protection.py --org org --team deployment-team --dry-run

# Or use the batch/shell helpers
.\run.bat dry-run --org org --team deployment-team
```

## Customization

The script can be easily customized by modifying:

1. **Default organization**: Change the default value in the `$Organization` parameter
2. **API endpoints**: Modify the endpoint URLs in the test functions
3. **Output formatting**: Adjust the `Write-ColoredOutput` function
4. **Test logic**: Add or modify test functions as needed

## Security Best Practices

1. **Never hardcode tokens** in scripts or commit them to version control
2. **Use environment variables** for sensitive information
3. **Limit token permissions** to only what's required
4. **Regularly rotate tokens** for security
5. **Use organization secrets** in CI/CD environments
