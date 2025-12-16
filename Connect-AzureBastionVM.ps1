<#
.SYNOPSIS
    Connect to Azure Linux VMs via Azure Bastion with style and simplicity.

.DESCRIPTION
    This script simplifies connecting to Azure Linux VMs using Azure Bastion's native client capability.
    It prompts for necessary information and constructs the appropriate Azure CLI command.

    Prerequisites:
    - Azure CLI installed (az)
    - Azure CLI Bastion extension (az extension add -n bastion)
    - Azure CLI SSH extension (az extension add -n ssh)
    - Bastion host provisioned in same VNet as target VM
    - Bastion configured with "Native Client Support" enabled

.NOTES
    Author: Azure Solutions Architect
    Version: 1.0
    Requires: Azure CLI, Bastion & SSH extensions
#>

#Requires -Version 5.1

# Color scheme for visual appeal
$script:Colors = @{
    Banner = 'Cyan'
    Prompt = 'Yellow'
    Success = 'Green'
    Info = 'White'
    Warning = 'DarkYellow'
    Error = 'Red'
    Highlight = 'Magenta'
}

function Show-Banner {
    Clear-Host
    Write-Host ""
    Write-Host "╔═══════════════════════════════════════════════════════════════════════════╗" -ForegroundColor $Colors.Banner
    Write-Host "║                                                                           ║" -ForegroundColor $Colors.Banner
    Write-Host "║     █████╗ ███████╗██╗   ██╗██████╗ ███████╗                            ║" -ForegroundColor $Colors.Banner
    Write-Host "║    ██╔══██╗╚══███╔╝██║   ██║██╔══██╗██╔════╝                            ║" -ForegroundColor $Colors.Banner
    Write-Host "║    ███████║  ███╔╝ ██║   ██║██████╔╝█████╗                              ║" -ForegroundColor $Colors.Banner
    Write-Host "║    ██╔══██║ ███╔╝  ██║   ██║██╔══██╗██╔══╝                              ║" -ForegroundColor $Colors.Banner
    Write-Host "║    ██║  ██║███████╗╚██████╔╝██║  ██║███████╗                            ║" -ForegroundColor $Colors.Banner
    Write-Host "║    ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═╝  ╚═╝╚══════╝                            ║" -ForegroundColor $Colors.Banner
    Write-Host "║                                                                           ║" -ForegroundColor $Colors.Banner
    Write-Host "║              ██████╗  █████╗ ███████╗████████╗██╗ ██████╗ ███╗   ██╗    ║" -ForegroundColor $Colors.Banner
    Write-Host "║              ██╔══██╗██╔══██╗██╔════╝╚══██╔══╝██║██╔═══██╗████╗  ██║    ║" -ForegroundColor $Colors.Banner
    Write-Host "║              ██████╔╝███████║███████╗   ██║   ██║██║   ██║██╔██╗ ██║    ║" -ForegroundColor $Colors.Banner
    Write-Host "║              ██╔══██╗██╔══██║╚════██║   ██║   ██║██║   ██║██║╚██╗██║    ║" -ForegroundColor $Colors.Banner
    Write-Host "║              ██████╔╝██║  ██║███████║   ██║   ██║╚██████╔╝██║ ╚████║    ║" -ForegroundColor $Colors.Banner
    Write-Host "║              ╚═════╝ ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝ ╚═════╝ ╚═╝  ╚═══╝    ║" -ForegroundColor $Colors.Banner
    Write-Host "║                                                                           ║" -ForegroundColor $Colors.Banner
    Write-Host "║                      Native Client SSH Connection Tool                   ║" -ForegroundColor $Colors.Banner
    Write-Host "║                                                                           ║" -ForegroundColor $Colors.Banner
    Write-Host "╚═══════════════════════════════════════════════════════════════════════════╝" -ForegroundColor $Colors.Banner
    Write-Host ""
}

function Write-StepHeader {
    param([string]$Step, [string]$Title)
    Write-Host ""
    Write-Host "┌─────────────────────────────────────────────────────────────────────────┐" -ForegroundColor $Colors.Info
    Write-Host "│ " -NoNewline -ForegroundColor $Colors.Info
    Write-Host "STEP $Step" -NoNewline -ForegroundColor $Colors.Highlight
    Write-Host ": $Title" -NoNewline -ForegroundColor $Colors.Info
    $padding = 68 - $Title.Length - $Step.Length - 7
    Write-Host (" " * $padding) -NoNewline
    Write-Host "│" -ForegroundColor $Colors.Info
    Write-Host "└─────────────────────────────────────────────────────────────────────────┘" -ForegroundColor $Colors.Info
    Write-Host ""
}

function Test-AzureCLI {
    Write-Host "  🔍 Checking Azure CLI installation..." -ForegroundColor $Colors.Info

    try {
        $azVersion = az version --output json 2>$null | ConvertFrom-Json
        if ($azVersion) {
            Write-Host "  ✓ Azure CLI detected: " -NoNewline -ForegroundColor $Colors.Success
            Write-Host "v$($azVersion.'azure-cli')" -ForegroundColor $Colors.Highlight
            return $true
        }
    }
    catch {
        Write-Host "  ✗ Azure CLI not found or not properly configured" -ForegroundColor $Colors.Error
        Write-Host "  Please install Azure CLI: https://aka.ms/InstallAzureCLI" -ForegroundColor $Colors.Warning
        return $false
    }
}

function Test-AzureExtensions {
    Write-Host "  🔍 Checking required Azure CLI extensions..." -ForegroundColor $Colors.Info

    $extensions = az extension list 2>$null | ConvertFrom-Json
    $bastionExt = $extensions | Where-Object { $_.name -eq 'bastion' }
    $sshExt = $extensions | Where-Object { $_.name -eq 'ssh' }

    $allGood = $true

    if ($bastionExt) {
        Write-Host "  ✓ Bastion extension installed" -ForegroundColor $Colors.Success
    } else {
        Write-Host "  ✗ Bastion extension missing" -ForegroundColor $Colors.Error
        Write-Host "    Install with: az extension add -n bastion" -ForegroundColor $Colors.Warning
        $allGood = $false
    }

    if ($sshExt) {
        Write-Host "  ✓ SSH extension installed" -ForegroundColor $Colors.Success
    } else {
        Write-Host "  ✗ SSH extension missing" -ForegroundColor $Colors.Error
        Write-Host "    Install with: az extension add -n ssh" -ForegroundColor $Colors.Warning
        $allGood = $false
    }

    return $allGood
}

function Get-UserInput {
    param(
        [string]$Prompt,
        [string]$DefaultValue = "",
        [switch]$Required
    )

    do {
        Write-Host "  ➤ " -NoNewline -ForegroundColor $Colors.Prompt
        Write-Host $Prompt -NoNewline -ForegroundColor $Colors.Info

        if ($DefaultValue) {
            Write-Host " [" -NoNewline -ForegroundColor $Colors.Info
            Write-Host $DefaultValue -NoNewline -ForegroundColor $Colors.Highlight
            Write-Host "]" -NoNewline -ForegroundColor $Colors.Info
        }

        Write-Host ": " -NoNewline -ForegroundColor $Colors.Info
        $input = Read-Host

        if ([string]::IsNullOrWhiteSpace($input) -and $DefaultValue) {
            $input = $DefaultValue
        }

        if ($Required -and [string]::IsNullOrWhiteSpace($input)) {
            Write-Host "  ⚠ This field is required!" -ForegroundColor $Colors.Warning
        }
    } while ($Required -and [string]::IsNullOrWhiteSpace($input))

    return $input.Trim()
}

function Get-VMResourceId {
    param(
        [string]$VMNameOrIP,
        [string]$VMResourceGroup
    )

    Write-Host "  🔍 Resolving VM resource ID..." -ForegroundColor $Colors.Info

    # Check if input looks like an IP address
    if ($VMNameOrIP -match '^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$') {
        Write-Host "  ⚠ IP address detected. Searching for VM by IP..." -ForegroundColor $Colors.Warning

        # Try to find VM by IP (this searches network interfaces)
        $vms = az vm list --query "[].{Name:name, RG:resourceGroup, Id:id}" -o json | ConvertFrom-Json

        foreach ($vm in $vms) {
            $nicIds = az vm show --ids $vm.Id --query "networkProfile.networkInterfaces[].id" -o json | ConvertFrom-Json
            foreach ($nicId in $nicIds) {
                $ipConfigs = az network nic show --ids $nicId --query "ipConfigurations[].privateIPAddress" -o json | ConvertFrom-Json
                if ($ipConfigs -contains $VMNameOrIP) {
                    Write-Host "  ✓ Found VM: " -NoNewline -ForegroundColor $Colors.Success
                    Write-Host "$($vm.Name)" -ForegroundColor $Colors.Highlight
                    return $vm.Id
                }
            }
        }

        Write-Host "  ✗ Could not find VM with IP: $VMNameOrIP" -ForegroundColor $Colors.Error
        return $null
    }
    else {
        # Assume it's a VM name
        if ([string]::IsNullOrWhiteSpace($VMResourceGroup)) {
            Write-Host "  ⚠ No resource group specified. Searching all subscriptions..." -ForegroundColor $Colors.Warning
            $vmId = az vm show --name $VMNameOrIP --query id -o tsv 2>$null
        }
        else {
            $vmId = az vm show --name $VMNameOrIP --resource-group $VMResourceGroup --query id -o tsv 2>$null
        }

        if ($vmId) {
            Write-Host "  ✓ VM Resource ID resolved" -ForegroundColor $Colors.Success
            return $vmId
        }
        else {
            Write-Host "  ✗ Could not find VM: $VMNameOrIP" -ForegroundColor $Colors.Error
            return $null
        }
    }
}

function Test-SSHKeyPath {
    param([string]$KeyPath)

    Write-Host "  🔍 Validating SSH key..." -ForegroundColor $Colors.Info

    if (-not (Test-Path $KeyPath)) {
        Write-Host "  ✗ SSH key file not found: $KeyPath" -ForegroundColor $Colors.Error
        return $false
    }

    # Check file permissions (on Unix-like systems)
    if ($PSVersionTable.Platform -eq 'Unix') {
        $permissions = (Get-Item $KeyPath).UnixMode
        if ($permissions -match 'rw-r--r--' -or $permissions -match 'rw-rw-rw-') {
            Write-Host "  ⚠ SSH key has overly permissive permissions" -ForegroundColor $Colors.Warning
            Write-Host "    Fixing with: chmod 600 $KeyPath" -ForegroundColor $Colors.Info
            chmod 600 $KeyPath
        }
    }

    Write-Host "  ✓ SSH key validated" -ForegroundColor $Colors.Success
    return $true
}

function Show-Summary {
    param(
        [hashtable]$Config
    )

    Write-Host ""
    Write-Host "╔═══════════════════════════════════════════════════════════════════════════╗" -ForegroundColor $Colors.Highlight
    Write-Host "║                         CONNECTION SUMMARY                                ║" -ForegroundColor $Colors.Highlight
    Write-Host "╚═══════════════════════════════════════════════════════════════════════════╝" -ForegroundColor $Colors.Highlight
    Write-Host ""
    Write-Host "  Bastion Name         : " -NoNewline -ForegroundColor $Colors.Info
    Write-Host $Config.BastionName -ForegroundColor $Colors.Highlight
    Write-Host "  Bastion RG           : " -NoNewline -ForegroundColor $Colors.Info
    Write-Host $Config.BastionResourceGroup -ForegroundColor $Colors.Highlight
    Write-Host "  Target VM            : " -NoNewline -ForegroundColor $Colors.Info
    Write-Host $Config.VMName -ForegroundColor $Colors.Highlight
    Write-Host "  VM Resource ID       : " -NoNewline -ForegroundColor $Colors.Info
    Write-Host $Config.VMResourceId -ForegroundColor $Colors.Highlight
    Write-Host "  SSH Username         : " -NoNewline -ForegroundColor $Colors.Info
    Write-Host $Config.Username -ForegroundColor $Colors.Highlight
    Write-Host "  SSH Key Path         : " -NoNewline -ForegroundColor $Colors.Info
    Write-Host $Config.SSHKeyPath -ForegroundColor $Colors.Highlight
    Write-Host ""
}

function Connect-BastionVM {
    param([hashtable]$Config)

    Write-Host "╔═══════════════════════════════════════════════════════════════════════════╗" -ForegroundColor $Colors.Success
    Write-Host "║                      INITIATING BASTION CONNECTION                        ║" -ForegroundColor $Colors.Success
    Write-Host "╚═══════════════════════════════════════════════════════════════════════════╝" -ForegroundColor $Colors.Success
    Write-Host ""
    Write-Host "  🚀 Establishing secure tunnel through Azure Bastion..." -ForegroundColor $Colors.Info
    Write-Host ""

    # Save current PYTHONWARNINGS value
    $originalPythonWarnings = $env:PYTHONWARNINGS

    # Suppress Python warnings silently (pkg_resources deprecation warnings from Azure CLI)
    $env:PYTHONWARNINGS = "ignore::UserWarning"

    try {
        # Build the Azure CLI command
        $arguments = @(
            "network", "bastion", "ssh",
            "--name", $Config.BastionName,
            "--resource-group", $Config.BastionResourceGroup,
            "--target-resource-id", $Config.VMResourceId,
            "--auth-type", "ssh-key",
            "--username", $Config.Username,
            "--ssh-key", $Config.SSHKeyPath
        )

        # Create a temporary file to capture and filter stderr
        $stderrFile = [System.IO.Path]::GetTempFileName()

        try {
            # Execute command with stderr redirected to temp file
            # This hides Python deprecation warnings while preserving stdout for SSH interaction
            & az @arguments 2>$stderrFile

            # Check if there were any real errors (not just warnings)
            if ($LASTEXITCODE -ne 0 -and (Test-Path $stderrFile)) {
                $stderrContent = Get-Content $stderrFile -Raw
                # Only show errors that aren't Python warnings
                if ($stderrContent -and $stderrContent -notmatch 'UserWarning|pkg_resources|deprecated') {
                    Write-Host ""
                    Write-Host "  ⚠ Error output:" -ForegroundColor $Colors.Warning
                    Write-Host $stderrContent -ForegroundColor $Colors.Error
                }
            }
        }
        finally {
            # Clean up temp file
            if (Test-Path $stderrFile) {
                Remove-Item $stderrFile -Force -ErrorAction SilentlyContinue
            }
        }
    }
    finally {
        # Restore original PYTHONWARNINGS value
        if ($originalPythonWarnings) {
            $env:PYTHONWARNINGS = $originalPythonWarnings
        }
        else {
            Remove-Item Env:\PYTHONWARNINGS -ErrorAction SilentlyContinue
        }
    }
}

# ============================================================================
# MAIN SCRIPT EXECUTION
# ============================================================================

try {
    Show-Banner

    # STEP 1: Prerequisites Check
    Write-StepHeader "1" "Prerequisites Check"

    if (-not (Test-AzureCLI)) {
        throw "Azure CLI is required but not found"
    }

    if (-not (Test-AzureExtensions)) {
        throw "Required Azure CLI extensions are missing"
    }

    # STEP 2: Gather Bastion Information
    Write-StepHeader "2" "Bastion Configuration"

    Write-Host "  💡 Tip: Use 'az network bastion list -o table' to discover Bastion hosts" -ForegroundColor $Colors.Info
    Write-Host ""

    $bastionRG = Get-UserInput -Prompt "Bastion Resource Group Name" -Required
    $bastionName = Get-UserInput -Prompt "Bastion Host Name" -Required

    # STEP 3: Gather VM Information
    Write-StepHeader "3" "Target VM Configuration"

    Write-Host "  💡 Tip: Use 'az vm list -o table' to list available VMs" -ForegroundColor $Colors.Info
    Write-Host ""

    $vmNameOrIP = Get-UserInput -Prompt "VM Name or Private IP Address" -Required
    $vmRG = Get-UserInput -Prompt "VM Resource Group (leave blank to search all)" -DefaultValue ""

    # STEP 4: Resolve VM Resource ID
    Write-StepHeader "4" "Resolving VM Identity"

    $vmResourceId = Get-VMResourceId -VMNameOrIP $vmNameOrIP -VMResourceGroup $vmRG

    if (-not $vmResourceId) {
        throw "Unable to resolve VM resource ID"
    }

    # STEP 5: SSH Configuration
    Write-StepHeader "5" "SSH Authentication Setup"

    $username = Get-UserInput -Prompt "SSH Username" -DefaultValue "azureuser"
    $sshKeyPath = Get-UserInput -Prompt "SSH Private Key Path" -Required

    # Expand path if it contains ~ or environment variables
    $sshKeyPath = $ExecutionContext.InvokeCommand.ExpandString($sshKeyPath)
    if ($sshKeyPath -match '^~') {
        $sshKeyPath = $sshKeyPath -replace '^~', $HOME
    }

    if (-not (Test-SSHKeyPath -KeyPath $sshKeyPath)) {
        throw "SSH key validation failed"
    }

    # STEP 6: Review and Connect
    Write-StepHeader "6" "Ready to Connect"

    $config = @{
        BastionName = $bastionName
        BastionResourceGroup = $bastionRG
        VMName = $vmNameOrIP
        VMResourceId = $vmResourceId
        Username = $username
        SSHKeyPath = $sshKeyPath
    }

    Show-Summary -Config $config

    Write-Host "  ⚡ Press any key to initiate connection or Ctrl+C to cancel..." -ForegroundColor $Colors.Prompt
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    Write-Host ""

    # Connect!
    Connect-BastionVM -Config $config

    Write-Host ""
    Write-Host "╔═══════════════════════════════════════════════════════════════════════════╗" -ForegroundColor $Colors.Success
    Write-Host "║                      CONNECTION TERMINATED                                ║" -ForegroundColor $Colors.Success
    Write-Host "╚═══════════════════════════════════════════════════════════════════════════╝" -ForegroundColor $Colors.Success
    Write-Host ""
}
catch {
    Write-Host ""
    Write-Host "╔═══════════════════════════════════════════════════════════════════════════╗" -ForegroundColor $Colors.Error
    Write-Host "║                              ERROR                                        ║" -ForegroundColor $Colors.Error
    Write-Host "╚═══════════════════════════════════════════════════════════════════════════╝" -ForegroundColor $Colors.Error
    Write-Host ""
    Write-Host "  ✗ $($_.Exception.Message)" -ForegroundColor $Colors.Error
    Write-Host ""
    exit 1
}
