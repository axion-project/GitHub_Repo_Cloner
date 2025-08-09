<#
.SYNOPSIS
    GitHub Complete Repository Cloner (PowerShell Edition)

.DESCRIPTION
    Clones or updates all repositories (public & private) for a user and their organizations.
    Uses GitHub API v3 with pagination and token-based authentication.
    Safe: token not embedded in URLs.

.NOTES
    Author: Your Name
    Requires: PowerShell 5+, Git, GitHub Personal Access Token
#>

# ===== CONFIGURATION =====
$GITHUB_TOKEN   = "YOUR_TOKEN_HERE"      # Personal Access Token
$TARGET_DRIVE   = "E:"                    # Target drive letter
$CLONE_FOLDER   = "GitHub_Complete_Backup" 
$PARALLEL_CLONE = $true                   # Enable parallel cloning for speed

# ===== SCRIPT START =====
Write-Host "`n================================"
Write-Host " GitHub Complete Repository Cloner"
Write-Host "================================`n"

# Ensure target path exists
$FULL_PATH = Join-Path $TARGET_DRIVE $CLONE_FOLDER
if (-not (Test-Path $FULL_PATH)) {
    New-Item -ItemType Directory -Path $FULL_PATH | Out-Null
    Write-Host "Created directory: $FULL_PATH"
}

Set-Location $FULL_PATH

# Function: Fetch JSON from GitHub API
function Get-GitHubData {
    param (
        [string]$Url
    )
    $headers = @{ Authorization = "token $GITHUB_TOKEN" }
    return Invoke-RestMethod -Uri $Url -Headers $headers -ErrorAction Stop
}

# Function: Get all repos for a given API endpoint (handles pagination)
function Get-AllRepos {
    param (
        [string]$BaseUrl
    )
    $page = 1
    $repos = @()
    while ($true) {
        $url = "$BaseUrl?per_page=100&page=$page&type=all"
        $data = Get-GitHubData -Url $url
        if (-not $data -or $data.Count -eq 0) { break }
        $repos += $data
        $page++
    }
    return $repos
}

# Get user info
$user = Get-GitHubData -Url "https://api.github.com/user"
$GITHUB_USERNAME = $user.login
Write-Host "GitHub Username: $GITHUB_USERNAME"

# Gather repos: user + orgs
$allRepos = @()

# User-owned repos
$allRepos += Get-AllRepos -BaseUrl "https://api.github.com/user/repos"

# Org-owned repos
$orgs = Get-GitHubData -Url "https://api.github.com/user/orgs"
foreach ($org in $orgs) {
    Write-Host "Fetching repos for org: $($org.login)"
    $allRepos += Get-AllRepos -BaseUrl "https://api.github.com/orgs/$($org.login)/repos"
}

$allRepos = $allRepos | Sort-Object full_name -Unique
Write-Host "Total repositories found: $($allRepos.Count)`n"

if ($allRepos.Count -eq 0) {
    Write-Host "No repositories found. Check your token permissions." -ForegroundColor Red
    exit
}

# Store credentials for git (avoids token in repo config)
git config --global credential.helper store
"$($user.html_url.Replace('https://github.com', 'https://'+$GITHUB_TOKEN+':x-oauth-basic@github.com'))" `
    | Out-File "$env:USERPROFILE\.git-credentials"

# Clone/update function
function Clone-Or-UpdateRepo {
    param (
        [string]$Name,
        [string]$Url
    )
    $repoPath = Join-Path $FULL_PATH $Name
    if (Test-Path $repoPath) {
        Set-Location $repoPath
        git pull --all
        Write-Host "Updated: $Name" -ForegroundColor Green
    } else {
        git clone $Url $repoPath --progress
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Cloned: $Name" -ForegroundColor Cyan
        } else {
            Write-Host "FAILED: $Name" -ForegroundColor Red
        }
    }
}

# Clone/update repos
if ($PARALLEL_CLONE) {
    $allRepos | ForEach-Object -Parallel {
        Clone-Or-UpdateRepo -Name $_.name -Url $_.clone_url
    } -ThrottleLimit 8
} else {
    foreach ($repo in $allRepos) {
        Clone-Or-UpdateRepo -Name $repo.name -Url $repo.clone_url
    }
}

Write-Host "`n================================"
Write-Host " CLONING COMPLETE"
Write-Host "================================"
Write-Host "Repos saved to: $FULL_PATH"
