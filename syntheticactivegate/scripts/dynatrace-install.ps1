# Dynatrace ActiveGate Installation Script for Windows
# This script downloads and installs the Dynatrace ActiveGate on Windows machines

param(
    [Parameter(Mandatory=$true)]
    [string]$dynatrace_environment_id,
    
    [Parameter(Mandatory=$true)]
    [string]$dynatrace_api_token,
    
    [Parameter(Mandatory=$true)]
    [string]$vm_role
)

# Set execution policy
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force

# Create log directory
$logDir = "C:\DynatraceInstall"
if (!(Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force
}

# Log function
function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] $Message"
    Write-Output $logMessage
    Add-Content -Path "$logDir\install.log" -Value $logMessage
}

try {
    Write-Log "Starting Dynatrace ActiveGate installation for $vm_role"
    Write-Log "Environment ID: $dynatrace_environment_id"

    # Dynatrace environment URL
    $environmentUrl = "https://$dynatrace_environment_id.live.dynatrace.com"
    Write-Log "Environment URL: $environmentUrl"

    # Download URL for ActiveGate
    $downloadUrl = "$environmentUrl/api/v1/deployment/installer/gateway/windows/latest?Api-Token=$dynatrace_api_token"
    $installerPath = "$logDir\Dynatrace-ActiveGate-Windows.exe"

    Write-Log "Downloading ActiveGate installer..."
    
    # Download the installer
    try {
        Invoke-WebRequest -Uri $downloadUrl -OutFile $installerPath -UseBasicParsing
        Write-Log "ActiveGate installer downloaded successfully"
    }
    catch {
        Write-Log "Error downloading ActiveGate installer: $($_.Exception.Message)"
        throw
    }

    # Verify the installer was downloaded
    if (!(Test-Path $installerPath)) {
        throw "ActiveGate installer not found at $installerPath"
    }

    Write-Log "Starting ActiveGate installation..."
    
    # Install ActiveGate silently
    $installArgs = @(
        "/quiet",
        "SERVER=$environmentUrl",
        "API_TOKEN=$dynatrace_api_token",
        "INSTALL_PATH=C:\Program Files\dynatrace\gateway",
        "--set-host-tag=Role=$vm_role",
        "--set-host-tag=Environment=Azure",
        "--set-host-tag=InstallMethod=CustomData"
    )

    $process = Start-Process -FilePath $installerPath -ArgumentList $installArgs -Wait -PassThru -NoNewWindow
    
    if ($process.ExitCode -eq 0) {
        Write-Log "ActiveGate installation completed successfully"
    }
    else {
        Write-Log "ActiveGate installation failed with exit code: $($process.ExitCode)"
        throw "Installation failed"
    }

    # Verify ActiveGate service is running
    Start-Sleep -Seconds 30
    $service = Get-Service -Name "Dynatrace ActiveGate" -ErrorAction SilentlyContinue
    
    if ($service -and $service.Status -eq "Running") {
        Write-Log "Dynatrace ActiveGate service is running successfully"
    }
    else {
        Write-Log "Warning: Dynatrace ActiveGate service is not running"
    }

    # Clean up installer
    Remove-Item -Path $installerPath -Force -ErrorAction SilentlyContinue
    Write-Log "Installation cleanup completed"

    Write-Log "Dynatrace ActiveGate installation process completed for $vm_role"
}
catch {
    Write-Log "Error during ActiveGate installation: $($_.Exception.Message)"
    Write-Log "Stack trace: $($_.ScriptStackTrace)"
    exit 1
}

# Additional configuration for Synthetic ActiveGate monitoring
if ($vm_role -eq "syntheticactivegate") {
    Write-Log "Configuring additional settings for Synthetic ActiveGate monitoring..."
    
    try {
        # Configure Windows for synthetic activegate monitoring
        Write-Log "Setting up synthetic activegate monitoring prerequisites..."
        
        # Enable necessary Windows features for ActiveGate
        Enable-WindowsOptionalFeature -Online -FeatureName IIS-WebServerRole -All -NoRestart
        Enable-WindowsOptionalFeature -Online -FeatureName IIS-WebServer -All -NoRestart
        Enable-WindowsOptionalFeature -Online -FeatureName IIS-CommonHttpFeatures -All -NoRestart
        Enable-WindowsOptionalFeature -Online -FeatureName IIS-HttpErrors -All -NoRestart
        Enable-WindowsOptionalFeature -Online -FeatureName IIS-HttpLogging -All -NoRestart
        
        # Configure firewall rules for ActiveGate
        New-NetFirewallRule -DisplayName "Dynatrace ActiveGate HTTPS" -Direction Inbound -Protocol TCP -LocalPort 9999 -Action Allow
        New-NetFirewallRule -DisplayName "Dynatrace ActiveGate Management" -Direction Inbound -Protocol TCP -LocalPort 8443 -Action Allow
        
        Write-Log "Synthetic ActiveGate monitoring configuration completed"
    }
    catch {
        Write-Log "Warning: Error configuring synthetic activegate monitoring features: $($_.Exception.Message)"
    }
}

Write-Log "Script execution completed"
