<#
.SYNOPSIS
    WSL Bootstrap Controller
    
#>

$BackupDir = "$PSScriptRoot\..\backups"
$InstallPath = "C:\WSL" 
$SetupScriptPath = "$PSScriptRoot\setup-user.sh"

# --- PART 1: CHOOSE WSL Distro ---
Write-Host "--- 1. AVAILABLE WSL DISTROS ---" -ForegroundColor Cyan
wsl --list --online
Write-Host "----------------------------------" -ForegroundColor Cyan

$BaseDistro = Read-Host "Enter the NAME of the distro you want to clone (e.g. Ubuntu, AlmaLinux-9)"

if ([string]::IsNullOrWhiteSpace($BaseDistro)) {
    Write-Error "No flavor selected. Exiting."
    exit
}

# --- PART 2: ENSURE BASE DISTRO EXISTS ---

Write-Host "Checking status of '$BaseDistro'..."

# Get list of installed distros
$LocalDistros = wsl --list --quiet

if ($LocalDistros -contains $BaseDistro) {
    # CASE A: Distro ALREADY EXISTS
    Write-Host "Base distro '$BaseDistro' is already installed." -ForegroundColor Green
    Write-Host "Moving directly to Export step..."
} else {
    # CASE B: Distro IS MISSING -> Install it
    Write-Host "Base distro '$BaseDistro' is NOT installed." -ForegroundColor Yellow
    Write-Host "----------------------------------------------------------------" -ForegroundColor Cyan
    Write-Host "ACTION REQUIRED:" -ForegroundColor Cyan
    Write-Host "1. A new window (or prompt) will open to set up $BaseDistro."
    Write-Host "2. Create a temporary user (e.g. 'temp') and password."
    Write-Host "3. Once you see the command prompt ($), type 'exit' to return here."
    Write-Host "----------------------------------------------------------------" -ForegroundColor Cyan
    Pause

    Write-Host "Installing it now..."
    
    wsl --install -d $BaseDistro
    
    # Initialize file system (Run once then close)
    Write-Host "Initializing file system..."
    Start-Process wsl -ArgumentList "-d", $BaseDistro, "-u", "root", "ls" -Wait -NoNewWindow
        
    Write-Host "Installation complete. Moving to Export step..."
}

# --- PART 3: EXPORT BASE IMAGE (If needed) ---
# Create backup directory if missing
if (!(Test-Path -Path $BackupDir)) { New-Item -ItemType Directory -Path $BackupDir | Out-Null }

$TarFile = "$BackupDir\$BaseDistro-base.tar"

if (!(Test-Path -Path $TarFile)) {
    Write-Host "`n--- 2. CREATING BASE IMAGE ---" -ForegroundColor Cyan
    Write-Host "Exporting $BaseDistro to $TarFile..."
    Write-Host "(This happens only once. Future runs will be instant.)" -ForegroundColor Yellow
    
    wsl --terminate $BaseDistro
    wsl --export $BaseDistro $TarFile
    Write-Host "Export Complete!" -ForegroundColor Green
} else {
    Write-Host "`n--- 2. BASE IMAGE FOUND ---" -ForegroundColor Green
    Write-Host "Skipping export step."
}

# --- PART 4: CREATE NEW INSTANCE ---
$NewName = Read-Host "`n--- 3. NEW INSTANCE DETAILS ---`nEnter a UNIQUE name for your new instance (e.g. Project-Gemini)"

if ([string]::IsNullOrWhiteSpace($NewName)) { Write-Error "Name cannot be empty."; exit }

# Check for Conflicts
if (Test-Path -Path "$InstallPath\$NewName") {
    Write-Error "Folder '$InstallPath\$NewName' already exists. Please delete it first."
    exit
}
if ((wsl --list --quiet) -match "\b$NewName\b") {
    Write-Error "WSL Distro '$NewName' is already registered. Run 'wsl --unregister $NewName' first."
    exit
}

Write-Host "Creating '$NewName' from base image..."
New-Item -ItemType Directory -Path "$InstallPath\$NewName" | Out-Null
wsl --import $NewName "$InstallPath\$NewName" $TarFile

# --- PART 5: CONFIGURE USER ---
$NewUser = Read-Host "Enter the USERNAME for the new instance"
Write-Host "Configuring user '$NewUser'..."

# 1. Copy the setup script to Linux
Get-Content $SetupScriptPath | wsl -d $NewName -u root sh -c "cat > /tmp/setup-user.sh"

# 2. Install dos2unix
# We run this as a direct command string so it doesn't suffer from file formatting issues.
Write-Host "   Installing format tools (dos2unix)..."
$FixerCommand = "if command -v dnf > /dev/null; then dnf install -y dos2unix; elif command -v apt-get > /dev/null; then apt-get update && apt-get install -y dos2unix; elif command -v yum > /dev/null; then yum install -y dos2unix; fi"

# Execute the installation logic
wsl -d $NewName -u root bash -c $FixerCommand

# 3. RUN THE FIX & EXECUTE
Write-Host "   Fixing line endings and running setup..."
wsl -d $NewName -u root dos2unix /tmp/setup-user.sh
wsl -d $NewName -u root chmod +x /tmp/setup-user.sh
wsl -d $NewName -u root bash /tmp/setup-user.sh $NewUser $NewName # $newname will be accepted as 2nd argument in the bash script

# --- PART 6: LAUNCH ---
Write-Host "`n--- DONE! ---" -ForegroundColor Green
Write-Host "Launching Terminal..."
Write-Host "Restarting instance to apply settings..."
wsl --terminate $NewName

Start-Sleep -Seconds 5
Start-Process wsl -ArgumentList "-d", $NewName