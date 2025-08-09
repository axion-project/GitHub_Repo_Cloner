# GitHub Complete Repository Cloner (PowerShell Edition)

Clone **all** of your GitHub repositories — public, private, and organization-owned — to a local drive for full offline backup.  
This script is designed for **safe, incremental, and high-speed backups**.

## Features

- ✅ Clones **all** personal and organization-owned repositories  
- ✅ Supports **public** and **private** repos  
- ✅ **No token leaks** into `.git/config`  
- ✅ **Incremental updates** (runs `git pull` if repo already exists)  
- ✅ Handles **pagination** (more than 100 repos)  
- ✅ **Parallel cloning** for speed (configurable)  

## Requirements

- **Windows 10+** (PowerShell 5+)
- [Git](https://git-scm.com/) installed and in your PATH
- [GitHub Personal Access Token (PAT)](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/creating-a-personal-access-token)
  - Must have `repo` and `read:org` permissions

## Installation

1. Download `GitHub_Repo_Cloner.ps1` to your local machine.
2. Open **PowerShell**.
3. Allow script execution for the current session:
   ```powershell
   Set-ExecutionPolicy Bypass -Scope Process -Force

$GITHUB_TOKEN   = "YOUR_TOKEN_HERE"
$TARGET_DRIVE   = "E:"
$CLONE_FOLDER   = "GitHub_Complete_Backup"
$PARALLEL_CLONE = $true

# Example Ouput
================================
 GitHub Complete Repository Cloner
================================

GitHub Username: your-username
Total repositories found: 42

Fetching repos for org: MyOrg
Cloned: repo1
Updated: repo2
FAILED: repo3

================================
 CLONING COMPLETE
================================
Repos saved to: E:\GitHub_Complete_Backup
