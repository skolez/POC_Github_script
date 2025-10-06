# PowerShell GitHub Connection Test

This document describes the PowerShell version of the GitHub connection test script, designed specifically for Windows/PowerShell environments.

## Overview

The `Test-GitHubConnection.ps1` script is a comprehensive PowerShell rewrite of the original Python `test_connection.py` script. It provides the same functionality while following PowerShell best practices and conventions.

## Key Features

### ✅ **Complete Functionality Port**
- All original Python functionality preserved
- Same comprehensive test suite
- Identical validation logic
- Compatible output and error handling

### ✅ **PowerShell Best Practices**
- Proper parameter declarations with types and validation
- PowerShell-style function names (Verb-Noun format)
- Native PowerShell error handling (try/catch blocks)
- PowerShell output formatting with colors
- Comprehensive help documentation with examples

### ✅ **Enhanced for Windows Environments**
- Native Windows PowerShell compatibility
- No external dependencies required
- Integrated with Windows security model
- Easy execution policy management

### ✅ **Default Organization Setting**
- Organization parameter defaults to "org"
- Users don't need to specify organization every time
- Can still be overridden when needed

### ✅ **Comprehensive Documentation**
- Detailed inline comments throughout the script
- Complete parameter documentation
- Usage examples and troubleshooting guides
- Self-documenting code structure

## Files Included

1. **`Test-GitHubConnection.ps1`** - Main PowerShell script
2. **`test-github-connection.bat`** - Easy-to-use batch file launcher
3. **`PowerShell-Usage-Examples.md`** - Comprehensive usage documentation
4. **`PowerShell-README.md`** - This overview document

## Quick Start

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
test-github-connection.bat
```

## Script Architecture

### Parameter Structure
```powershell
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$GitHubToken = $env:GITHUB_TOKEN,
    
    [Parameter(Mandatory = $false)]
    [string]$Organization = "org",  # Default organization
    
    [Parameter(Mandatory = $true)]
    [string]$TeamName,
    
    [Parameter(Mandatory = $false)]
    [switch]$VerboseOutput
)
```

### Function Organization

#### Helper Functions
- **`Write-ColoredOutput`** - Standardized colored console output
- **`Initialize-GitHubHeaders`** - Sets up API authentication headers
- **`Invoke-GitHubApiRequest`** - Centralized API request handling with error management

#### Test Functions
- **`Test-BasicConnection`** - Validates authentication and organization access
- **`Test-RateLimiting`** - Checks API rate limit status
- **`Test-RepositoryAccess`** - Verifies repository enumeration permissions
- **`Test-TeamAccess`** - Resolves team slug to ID and validates access
- **`Test-BranchProtectionAccess`** - Tests branch protection API permissions

#### Main Execution Functions
- **`Test-Prerequisites`** - Validates input parameters
- **`Start-GitHubConnectionTest`** - Orchestrates all tests
- **`Show-TestSummary`** - Displays comprehensive results

## Detailed Comments and Documentation

The script includes extensive inline comments explaining:

### API Integration
```powershell
<#
.SYNOPSIS
    Makes HTTP requests to the GitHub API with error handling and rate limiting awareness.

.DESCRIPTION
    Centralized function for making GitHub API calls with consistent error handling,
    rate limiting detection, and response processing. Handles common HTTP status codes
    and provides meaningful error messages.
#>
```

### Error Handling
```powershell
# Handle different types of HTTP errors with specific messaging
$StatusCode = $_.Exception.Response.StatusCode.Value__
switch ($StatusCode) {
    401 { 
        Write-ColoredOutput "Authentication failed. Please check your GitHub token." "Error"
        Write-ColoredOutput "Ensure your token has the required permissions: repo, read:org" "Warning"
    }
    403 { 
        Write-ColoredOutput "Access forbidden. This could be due to:" "Error"
        Write-ColoredOutput "  - Insufficient token permissions" "Warning"
        Write-ColoredOutput "  - Rate limiting (check X-RateLimit headers)" "Warning"
    }
    # ... additional error handling
}
```

### Business Logic
```powershell
# Check for sandbox indicators (matching the Python logic)
$SandboxIndicators = @("sandbox", "test", "demo", "playground", "experimental")
$IsSandbox = $SandboxIndicators | Where-Object { $Repo.name.ToLower().Contains($_) }

if ($IsSandbox -or ($Repo.topics -and $Repo.topics.Contains("sandbox"))) {
    Write-ColoredOutput "      ^ Detected as sandbox repository (would be excluded)" "Debug"
}
```

## Advantages Over Python Version

### 1. **Native Windows Integration**
- No Python installation required
- Uses built-in Windows PowerShell
- Integrates with Windows security policies

### 2. **Simplified Deployment**
- Single script file with no dependencies
- No package management required
- Easy to distribute and maintain

### 3. **Enhanced User Experience**
- Interactive batch file for guided setup
- Better Windows-native error messages
- Consistent with Windows administration tools

### 4. **Improved Maintainability**
- Extensive inline documentation
- Clear function separation
- PowerShell-standard naming conventions
- Self-documenting parameter structure

## Security Considerations

### Token Handling
- Supports environment variable for secure token storage
- Masks token in output for security
- Never logs or displays full token values

### Execution Policy
- Designed to work with standard PowerShell execution policies
- Provides guidance for policy configuration
- Supports bypass for testing scenarios

## Customization and Extension

### Adding New Tests
```powershell
function Test-CustomFeature {
    [CmdletBinding()]
    param()
    
    Write-ColoredOutput "Testing custom feature..." "Info"
    
    # Your test logic here
    $TestResult = $true  # or $false based on test outcome
    
    # Store results for summary
    $script:TestResults += @{
        Test = "Custom Feature"
        Status = if ($TestResult) { "Passed" } else { "Failed" }
        Details = "Custom test details"
    }
    
    return $TestResult
}
```

### Modifying Default Organization
Simply change the default value in the parameter declaration:
```powershell
[Parameter(Mandatory = $false)]
[string]$Organization = "your-default-org",
```

### Customizing Output
Modify the `Write-ColoredOutput` function to change formatting:
```powershell
function Write-ColoredOutput {
    # Customize colors, prefixes, or formatting here
}
```

## Troubleshooting

### Common Issues
1. **Execution Policy Errors**: Use `-ExecutionPolicy Bypass` or configure policy
2. **Authentication Failures**: Verify token permissions and validity
3. **Organization Access**: Ensure token has access to specified organization
4. **Team Resolution**: Verify team exists and token has read:org permission

### Debug Mode
Use `-VerboseOutput` parameter for detailed diagnostic information:
```powershell
.\Test-GitHubConnection.ps1 -GitHubToken "token" -TeamName "team" -VerboseOutput
```

## Integration with Main System

After successful testing, the results can be used to configure the main branch protection system:

```powershell
# PowerShell test passed, now run Python main script
python github_branch_protection.py --org org --team deployment-team --dry-run
```

## Conclusion

The PowerShell version provides a robust, well-documented, and maintainable solution for testing GitHub API connectivity in Windows environments. It maintains full compatibility with the original Python functionality while providing enhanced Windows integration and user experience.
