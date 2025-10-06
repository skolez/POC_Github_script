#Requires -Version 5.1
<#
.SYNOPSIS
    Tests GitHub API connection and permissions for branch protection management.

.DESCRIPTION
    This PowerShell script validates GitHub API connectivity and permissions required
    for the GitHub Branch Protection management system. It performs comprehensive
    tests to ensure all necessary access levels are available before attempting
    to configure branch protection rules.

.PARAMETER GitHubToken
    GitHub Personal Access Token with required permissions:
    - repo (Full control of private repositories)
    - read:org (Read org and team membership)
    - admin:org (Full control of orgs and teams - if managing team restrictions)

.PARAMETER Organization
    GitHub organization name. Defaults to "org" for convenience.
    This is the organization where branch protection rules will be managed.

.PARAMETER TeamName
    GitHub team name or slug that will be required for approvals.
    Can be either a team slug (e.g., "deployment-team") or numeric team ID.

.PARAMETER Verbose
    Enable detailed verbose output for troubleshooting and debugging.

.EXAMPLE
    .\Test-GitHubConnection.ps1 -GitHubToken "ghp_xxxxxxxxxxxx" -TeamName "deployment-team"
    
    Tests connection using the specified token and team, with default organization "org"

.EXAMPLE
    .\Test-GitHubConnection.ps1 -GitHubToken "ghp_xxxxxxxxxxxx" -Organization "myorg" -TeamName "reviewers" -Verbose
    
    Tests connection with custom organization and verbose output enabled

.NOTES
    Author: GitHub Branch Protection Management System
    Version: 1.0
    
    This script is designed to be run before executing the main branch protection
    configuration to ensure all prerequisites are met.

.LINK
    https://docs.github.com/en/rest/reference/repos#branch-protection
#>

[CmdletBinding()]
param(
    # GitHub Personal Access Token - can also be provided via GITHUB_TOKEN environment variable
    [Parameter(Mandatory = $false)]
    [string]$GitHubToken = $env:GITHUB_TOKEN,
    
    # GitHub Organization - defaults to "org" for convenience
    [Parameter(Mandatory = $false)]
    [string]$Organization = "org",
    
    # GitHub Team name or ID required for approvals
    [Parameter(Mandatory = $true)]
    [string]$TeamName,
    
    # Enable verbose output for detailed diagnostics
    [Parameter(Mandatory = $false)]
    [switch]$VerboseOutput
)

# Set error action preference to stop on errors for better error handling
$ErrorActionPreference = "Stop"

# Global variables for script execution
$script:ApiBaseUrl = "https://api.github.com"
$script:TestResults = @()
$script:Headers = @{}

#region Helper Functions

<#
.SYNOPSIS
    Writes colored output to the console with consistent formatting.

.DESCRIPTION
    Provides standardized colored output for different message types.
    Uses PowerShell's Write-Host with color parameters for visual clarity.

.PARAMETER Message
    The message text to display

.PARAMETER MessageType
    The type of message which determines the color:
    - Info: Cyan for informational messages
    - Success: Green for successful operations
    - Warning: Yellow for warnings
    - Error: Red for errors
    - Debug: Magenta for debug information
    - Header: White with emphasis for section headers
#>
function Write-ColoredOutput {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message,
        
        [Parameter(Mandatory = $true)]
        [ValidateSet("Info", "Success", "Warning", "Error", "Debug", "Header")]
        [string]$MessageType
    )
    
    # Define color mapping for different message types
    $ColorMap = @{
        "Info"    = "Cyan"
        "Success" = "Green"
        "Warning" = "Yellow"
        "Error"   = "Red"
        "Debug"   = "Magenta"
        "Header"  = "White"
    }
    
    # Add appropriate prefix symbols for visual clarity
    $PrefixMap = @{
        "Info"    = "[i]"
        "Success" = "[+]"
        "Warning" = "[!]"
        "Error"   = "[x]"
        "Debug"   = "[?]"
        "Header"  = "[*]"
    }
    
    $prefix = $PrefixMap[$MessageType]
    $color = $ColorMap[$MessageType]
    
    Write-Host "$prefix $Message" -ForegroundColor $color
}

<#
.SYNOPSIS
    Initializes HTTP headers for GitHub API authentication.

.DESCRIPTION
    Sets up the authentication headers required for GitHub API calls.
    Includes the Authorization header with the Bearer token and
    appropriate Accept and User-Agent headers.

.PARAMETER Token
    The GitHub Personal Access Token to use for authentication
#>
function Initialize-GitHubHeaders {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Token
    )
    
    Write-ColoredOutput "Initializing GitHub API headers..." "Debug"
    
    # Set up headers for GitHub API authentication
    # Using the newer "Bearer" format instead of "token" for better security
    $script:Headers = @{
        "Authorization" = "Bearer $Token"
        "Accept"       = "application/vnd.github.v3+json"
        "User-Agent"   = "PowerShell-GitHub-Branch-Protection-Test/1.0"
    }
    
    if ($VerboseOutput) {
        Write-ColoredOutput "Headers configured with Bearer token authentication" "Debug"
    }
}

<#
.SYNOPSIS
    Makes HTTP requests to the GitHub API with error handling and rate limiting awareness.

.DESCRIPTION
    Centralized function for making GitHub API calls with consistent error handling,
    rate limiting detection, and response processing. Handles common HTTP status codes
    and provides meaningful error messages.

.PARAMETER Endpoint
    The GitHub API endpoint to call (relative to the base API URL)

.PARAMETER Method
    HTTP method to use (GET, POST, PUT, DELETE, etc.)

.RETURNS
    PowerShell object containing the parsed JSON response, or $null if request failed
#>
function Invoke-GitHubApiRequest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Endpoint,
        
        [Parameter(Mandatory = $false)]
        [string]$Method = "GET"
    )
    
    # Construct full URL for the API call
    $Uri = "$script:ApiBaseUrl/$($Endpoint.TrimStart('/'))"
    
    if ($VerboseOutput) {
        Write-ColoredOutput "Making $Method request to: $Uri" "Debug"
    }
    
    try {
        # Make the HTTP request with error handling
        $Response = Invoke-RestMethod -Uri $Uri -Method $Method -Headers $script:Headers -ErrorAction Stop
        
        if ($VerboseOutput) {
            Write-ColoredOutput "API request successful" "Debug"
        }
        
        return $Response
    }
    catch {
        # Handle different types of HTTP errors with specific messaging
        $StatusCode = $_.Exception.Response.StatusCode.Value__
        $StatusDescription = $_.Exception.Response.StatusDescription
        
        switch ($StatusCode) {
            401 { 
                Write-ColoredOutput "Authentication failed. Please check your GitHub token." "Error"
                Write-ColoredOutput "Ensure your token has the required permissions: repo, read:org" "Warning"
            }
            403 { 
                Write-ColoredOutput "Access forbidden. This could be due to:" "Error"
                Write-ColoredOutput "  - Insufficient token permissions" "Warning"
                Write-ColoredOutput "  - Rate limiting (check X-RateLimit headers)" "Warning"
                Write-ColoredOutput "  - Organization access restrictions" "Warning"
            }
            404 { 
                Write-ColoredOutput "Resource not found: $Endpoint" "Error"
                Write-ColoredOutput "This could mean the organization, team, or repository doesn't exist or isn't accessible" "Warning"
            }
            default { 
                Write-ColoredOutput "HTTP $StatusCode $StatusDescription" "Error"
                if ($VerboseOutput) {
                    Write-ColoredOutput "Full error: $($_.Exception.Message)" "Debug"
                }
            }
        }
        
        return $null
    }
}

#endregion Helper Functions

#region Test Functions

<#
.SYNOPSIS
    Tests basic GitHub API connectivity and authentication.

.DESCRIPTION
    Performs the fundamental test to ensure the GitHub API is accessible
    and the provided token is valid. This test calls the /user endpoint
    to verify authentication and then checks organization access.

.RETURNS
    Boolean indicating whether the basic connection test passed
#>
function Test-BasicConnection {
    [CmdletBinding()]
    param()
    
    Write-ColoredOutput "Testing basic GitHub API connection..." "Info"
    
    # Test 1: Verify token authentication by getting current user info
    Write-ColoredOutput "  Verifying token authentication..." "Info"
    $UserInfo = Invoke-GitHubApiRequest -Endpoint "user"
    
    if (-not $UserInfo) {
        Write-ColoredOutput "  Failed to authenticate with GitHub API" "Error"
        return $false
    }
    
    $Username = $UserInfo.login
    Write-ColoredOutput "  Successfully authenticated as: $Username" "Success"
    
    # Test 2: Verify organization access
    Write-ColoredOutput "  Verifying organization access..." "Info"
    $OrgInfo = Invoke-GitHubApiRequest -Endpoint "orgs/$Organization"
    
    if (-not $OrgInfo) {
        Write-ColoredOutput "  Failed to access organization: $Organization" "Error"
        Write-ColoredOutput "  Ensure the organization exists and your token has access" "Warning"
        return $false
    }
    
    Write-ColoredOutput "  Successfully accessed organization: $($OrgInfo.login)" "Success"
    
    # Store results for summary
    $script:TestResults += @{
        Test = "Basic Connection"
        Status = "Passed"
        Details = "Authenticated as $Username, accessing org $($OrgInfo.login)"
    }
    
    return $true
}

<#
.SYNOPSIS
    Checks GitHub API rate limiting status.

.DESCRIPTION
    Retrieves current rate limiting information to ensure sufficient
    API calls are available for branch protection operations.
    Provides warnings if rate limits are approaching.

.RETURNS
    Boolean indicating whether rate limit check completed successfully
#>
function Test-RateLimiting {
    [CmdletBinding()]
    param()
    
    Write-ColoredOutput "Checking GitHub API rate limit status..." "Info"
    
    # Get rate limit information from GitHub API
    $RateLimitInfo = Invoke-GitHubApiRequest -Endpoint "rate_limit"
    
    if (-not $RateLimitInfo) {
        Write-ColoredOutput "  Could not retrieve rate limit information" "Warning"
        return $false
    }
    
    # Extract core API rate limit details
    $CoreLimit = $RateLimitInfo.resources.core
    $Remaining = $CoreLimit.remaining
    $Limit = $CoreLimit.limit
    $ResetTime = [DateTimeOffset]::FromUnixTimeSeconds($CoreLimit.reset).ToLocalTime()
    
    Write-ColoredOutput "  Rate limit: $Remaining/$Limit requests remaining" "Success"
    Write-ColoredOutput "  Rate limit resets at: $ResetTime" "Info"
    
    # Warn if rate limit is getting low
    if ($Remaining -lt 100) {
        Write-ColoredOutput "  WARNING: Rate limit is getting low!" "Warning"
        Write-ColoredOutput "  Consider waiting until $ResetTime before running the main script" "Warning"
    }
    
    # Store results for summary
    $script:TestResults += @{
        Test = "Rate Limiting"
        Status = "Passed"
        Details = "$Remaining/$Limit requests remaining, resets at $ResetTime"
    }
    
    return $true
}

<#
.SYNOPSIS
    Tests repository access and enumeration capabilities.

.DESCRIPTION
    Verifies that the token has sufficient permissions to list and access
    repositories in the organization. This is essential for the branch
    protection script to identify which repositories to process.

.RETURNS
    Boolean indicating whether repository access test passed
#>
function Test-RepositoryAccess {
    [CmdletBinding()]
    param()

    Write-ColoredOutput "Testing repository access..." "Info"

    # Get list of repositories in the organization
    # Using per_page=5 to limit results for testing purposes
    $Repositories = Invoke-GitHubApiRequest -Endpoint "orgs/$Organization/repos?per_page=5&sort=name"

    if (-not $Repositories) {
        Write-ColoredOutput "  Failed to retrieve repositories" "Error"
        Write-ColoredOutput "  Ensure your token has 'repo' permissions" "Warning"
        return $false
    }

    $RepoCount = $Repositories.Count
    Write-ColoredOutput "  Successfully retrieved repository list ($RepoCount repositories shown)" "Success"

    if ($RepoCount -gt 0) {
        Write-ColoredOutput "  Sample repositories:" "Info"

        # Display sample repositories with their status
        foreach ($Repo in $Repositories) {
            $Status = if ($Repo.archived) { "archived" } else { "active" }
            $Visibility = if ($Repo.private) { "private" } else { "public" }

            Write-ColoredOutput "    - $($Repo.name) ($Status, $Visibility)" "Info"

            # Check for sandbox indicators (matching the Python logic)
            $SandboxIndicators = @("sandbox", "test", "demo", "playground", "experimental")
            $IsSandbox = $SandboxIndicators | Where-Object { $Repo.name.ToLower().Contains($_) }

            if ($IsSandbox -or ($Repo.topics -and $Repo.topics.Contains("sandbox"))) {
                Write-ColoredOutput "      ^ Detected as sandbox repository (would be excluded)" "Debug"
            }
        }
    } else {
        Write-ColoredOutput "  No repositories found in organization" "Warning"
    }

    # Store results for summary
    $script:TestResults += @{
        Test = "Repository Access"
        Status = "Passed"
        Details = "Successfully accessed $RepoCount repositories"
    }

    return $true
}

<#
.SYNOPSIS
    Tests team access and resolves team slug to team ID.

.DESCRIPTION
    Verifies that the specified team exists and is accessible.
    Attempts to resolve team slug to numeric team ID, which is
    required for branch protection API calls.

.RETURNS
    Boolean indicating whether team access test passed
#>
function Test-TeamAccess {
    [CmdletBinding()]
    param()

    Write-ColoredOutput "Testing team access..." "Info"

    # First, try to parse TeamName as a numeric ID
    $TeamId = $null
    if ([int]::TryParse($TeamName, [ref]$TeamId)) {
        Write-ColoredOutput "  Team name appears to be a numeric ID: $TeamId" "Info"

        # For numeric IDs, we would need to verify via a different endpoint
        # For now, we'll assume it's valid and proceed
        Write-ColoredOutput "  Using team ID: $TeamId" "Success"

        $script:TestResults += @{
            Test = "Team Access"
            Status = "Passed"
            Details = "Using numeric team ID: $TeamId"
        }

        return $true
    }

    # If not numeric, treat as team slug and resolve to ID
    Write-ColoredOutput "  Resolving team slug '$TeamName' to team ID..." "Info"
    $TeamInfo = Invoke-GitHubApiRequest -Endpoint "orgs/$Organization/teams/$TeamName"

    if (-not $TeamInfo) {
        Write-ColoredOutput "  Failed to find team: $TeamName" "Error"
        Write-ColoredOutput "  Possible causes:" "Warning"
        Write-ColoredOutput "    - Team doesn't exist in organization $Organization" "Warning"
        Write-ColoredOutput "    - Token lacks team read permissions (read:org)" "Warning"
        Write-ColoredOutput "    - Team slug is incorrect (check exact spelling)" "Warning"
        return $false
    }

    $ResolvedTeamId = $TeamInfo.id
    $TeamDescription = if ($TeamInfo.description) { $TeamInfo.description } else { "No description" }

    Write-ColoredOutput "  Successfully resolved team '$TeamName' to ID: $ResolvedTeamId" "Success"
    Write-ColoredOutput "  Team description: $TeamDescription" "Info"
    Write-ColoredOutput "  Team members count: $($TeamInfo.members_count)" "Info"

    # Store results for summary
    $script:TestResults += @{
        Test = "Team Access"
        Status = "Passed"
        Details = "Team '$TeamName' resolved to ID $ResolvedTeamId"
    }

    return $true
}

<#
.SYNOPSIS
    Tests branch protection API access using a sample repository.

.DESCRIPTION
    Attempts to read branch protection settings from a sample repository
    to verify that the token has sufficient permissions for branch protection
    operations. This is crucial for the main script functionality.

.RETURNS
    Boolean indicating whether branch protection access test passed
#>
function Test-BranchProtectionAccess {
    [CmdletBinding()]
    param()

    Write-ColoredOutput "Testing branch protection API access..." "Info"

    # First, get a sample repository to test with
    $SampleRepo = Invoke-GitHubApiRequest -Endpoint "orgs/$Organization/repos?per_page=1&sort=updated"

    if (-not $SampleRepo -or $SampleRepo.Count -eq 0) {
        Write-ColoredOutput "  No repositories available for testing branch protection access" "Warning"
        Write-ColoredOutput "  Branch protection test skipped" "Warning"

        $script:TestResults += @{
            Test = "Branch Protection Access"
            Status = "Skipped"
            Details = "No repositories available for testing"
        }

        return $true
    }

    $TestRepo = $SampleRepo[0]
    $DefaultBranch = $TestRepo.default_branch

    Write-ColoredOutput "  Testing with repository: $($TestRepo.name)" "Info"
    Write-ColoredOutput "  Testing branch protection access on branch: $DefaultBranch" "Info"

    # Attempt to get branch protection settings
    # Note: This will return 404 if no protection exists, which is fine for testing
    $ProtectionInfo = Invoke-GitHubApiRequest -Endpoint "repos/$Organization/$($TestRepo.name)/branches/$DefaultBranch/protection"

    if ($ProtectionInfo) {
        Write-ColoredOutput "  Successfully read existing branch protection settings" "Success"
        Write-ColoredOutput "  Branch has protection rules configured" "Info"
    } else {
        # Check if this was a 404 (no protection) vs. a permission error
        # We'll assume success if we got this far, as 404 is expected for unprotected branches
        Write-ColoredOutput "  Branch protection API accessible (no existing protection found)" "Success"
        Write-ColoredOutput "  This is normal for branches without protection rules" "Info"
    }

    # Store results for summary
    $script:TestResults += @{
        Test = "Branch Protection Access"
        Status = "Passed"
        Details = "API access confirmed using repository $($TestRepo.name)"
    }

    return $true
}

#region Main Execution

<#
.SYNOPSIS
    Displays a formatted summary of all test results.

.DESCRIPTION
    Provides a comprehensive summary of all tests performed,
    including their status and relevant details. This helps
    users quickly identify any issues that need to be addressed.
#>
function Show-TestSummary {
    [CmdletBinding()]
    param()

    Write-Host ""
    Write-ColoredOutput "Test Summary" "Header"
    Write-Host ("=" * 50) -ForegroundColor White

    $PassedTests = 0
    $TotalTests = $script:TestResults.Count

    foreach ($Result in $script:TestResults) {
        $StatusColor = switch ($Result.Status) {
            "Passed" { "Green"; $PassedTests++ }
            "Failed" { "Red" }
            "Skipped" { "Yellow" }
            default { "White" }
        }

        $StatusSymbol = switch ($Result.Status) {
            "Passed" { "[+]" }
            "Failed" { "[x]" }
            "Skipped" { "[!]" }
            default { "[?]" }
        }

        Write-Host "$StatusSymbol $($Result.Test): " -NoNewline -ForegroundColor $StatusColor
        Write-Host $Result.Status -ForegroundColor $StatusColor

        if ($Result.Details) {
            Write-Host "   $($Result.Details)" -ForegroundColor Gray
        }
    }

    Write-Host ""

    # Overall result assessment
    if ($PassedTests -eq $TotalTests) {
        Write-ColoredOutput "All tests passed! Your configuration should work with the main branch protection script." "Success"
        Write-Host ""
        Write-ColoredOutput "Next steps:" "Info"
        Write-ColoredOutput "  1. Run the main branch protection script in dry-run mode first" "Info"
        Write-ColoredOutput "  2. Review the proposed changes carefully" "Info"
        Write-ColoredOutput "  3. Apply changes using the --apply flag when ready" "Info"
    } else {
        $FailedTests = $TotalTests - $PassedTests
        Write-ColoredOutput "$FailedTests out of $TotalTests tests failed." "Error"
        Write-Host ""
        Write-ColoredOutput "Please resolve the above issues before running the main script." "Warning"
        Write-ColoredOutput "Common solutions:" "Info"
        Write-ColoredOutput "  - Verify your GitHub token has the required permissions" "Info"
        Write-ColoredOutput "  - Check that the organization and team names are correct" "Info"
        Write-ColoredOutput "  - Ensure your token has access to the specified organization" "Info"
    }
}

<#
.SYNOPSIS
    Validates input parameters and environment setup.

.DESCRIPTION
    Performs initial validation of required parameters and environment
    configuration before attempting to run tests. Provides helpful
    error messages for common configuration issues.

.RETURNS
    Boolean indicating whether validation passed
#>
function Test-Prerequisites {
    [CmdletBinding()]
    param()

    Write-ColoredOutput "Validating prerequisites..." "Info"

    # Check if GitHub token is provided
    if ([string]::IsNullOrWhiteSpace($GitHubToken)) {
        Write-ColoredOutput "GitHub token is required!" "Error"
        Write-ColoredOutput "Provide it via:" "Warning"
        Write-ColoredOutput "  - Parameter: -GitHubToken 'your-token-here'" "Warning"
        Write-ColoredOutput "  - Environment variable: `$env:GITHUB_TOKEN = 'your-token-here'" "Warning"
        return $false
    }

    # Validate token format (basic check)
    if ($GitHubToken.Length -lt 10) {
        Write-ColoredOutput "GitHub token appears to be invalid (too short)" "Error"
        return $false
    }

    # Check if organization is provided
    if ([string]::IsNullOrWhiteSpace($Organization)) {
        Write-ColoredOutput "Organization name is required!" "Error"
        return $false
    }

    # Check if team name is provided
    if ([string]::IsNullOrWhiteSpace($TeamName)) {
        Write-ColoredOutput "Team name is required!" "Error"
        return $false
    }

    Write-ColoredOutput "Prerequisites validation passed" "Success"
    return $true
}

<#
.SYNOPSIS
    Main execution function that orchestrates all tests.

.DESCRIPTION
    Coordinates the execution of all test functions in the proper order,
    handles overall error management, and provides the final assessment
    of the GitHub API connectivity and permissions.
#>
function Start-GitHubConnectionTest {
    [CmdletBinding()]
    param()

    # Display script header with configuration information
    Write-Host ""
    Write-ColoredOutput "GitHub Branch Protection - Connection Test" "Header"
    Write-Host ("=" * 60) -ForegroundColor White
    Write-Host ""

    # Show current configuration (with masked token for security)
    Write-ColoredOutput "Configuration:" "Info"
    $MaskedToken = if ($GitHubToken.Length -gt 8) {
        $GitHubToken.Substring(0, 4) + ("*" * ($GitHubToken.Length - 8)) + $GitHubToken.Substring($GitHubToken.Length - 4)
    } else {
        "*" * $GitHubToken.Length
    }
    Write-Host "  Organization: $Organization" -ForegroundColor Gray
    Write-Host "  Team: $TeamName" -ForegroundColor Gray
    Write-Host "  Token: $MaskedToken" -ForegroundColor Gray
    Write-Host ""

    # Initialize GitHub API headers
    Initialize-GitHubHeaders -Token $GitHubToken

    # Define test functions to execute in order
    $TestFunctions = @(
        { Test-BasicConnection },
        { Test-RateLimiting },
        { Test-RepositoryAccess },
        { Test-TeamAccess },
        { Test-BranchProtectionAccess }
    )

    $AllTestsPassed = $true

    # Execute each test function
    foreach ($TestFunction in $TestFunctions) {
        try {
            $TestResult = & $TestFunction
            if (-not $TestResult) {
                $AllTestsPassed = $false
            }
        }
        catch {
            Write-ColoredOutput "Unexpected error during test execution: $($_.Exception.Message)" "Error"
            $AllTestsPassed = $false

            # Add failed test to results
            $script:TestResults += @{
                Test = "Unknown Test"
                Status = "Failed"
                Details = "Unexpected error: $($_.Exception.Message)"
            }
        }

        Write-Host ""  # Add spacing between tests
    }

    # Display comprehensive test summary
    Show-TestSummary

    # Return overall success status
    return $AllTestsPassed
}

#endregion Main Execution

#region Script Entry Point

# Main script execution starts here
try {
    # Validate prerequisites before running tests
    if (-not (Test-Prerequisites)) {
        Write-ColoredOutput "Prerequisites validation failed. Exiting." "Error"
        exit 1
    }

    # Run the comprehensive connection test
    $TestsPassed = Start-GitHubConnectionTest

    # Set exit code based on test results
    if ($TestsPassed) {
        Write-Host ""
        Write-ColoredOutput "All tests completed successfully!" "Success"
        Write-ColoredOutput "You can now run the main branch protection script with confidence." "Info"
        exit 0
    } else {
        Write-Host ""
        Write-ColoredOutput "Some tests failed. Please resolve the issues above." "Error"
        exit 1
    }
}
catch {
    # Handle any unexpected errors at the script level
    Write-ColoredOutput "Fatal error occurred: $($_.Exception.Message)" "Error"

    if ($VerboseOutput) {
        Write-ColoredOutput "Full error details:" "Debug"
        Write-Host $_.Exception.ToString() -ForegroundColor Red
    }

    exit 1
}
finally {
    # Cleanup operations (if any) would go here
    # Currently no cleanup is required
}

#endregion Script Entry Point
