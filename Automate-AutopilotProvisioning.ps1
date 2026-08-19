<#
.SYNOPSIS
Automates the assignment of Windows devices to an Intune Autopilot Deployment Group.

.DESCRIPTION
This script interacts with the Microsoft Graph API to search for uploaded Windows Autopilot 
device identities based on their Group Tag (OrderID). It then automatically adds these 
devices to a designated Entra ID (Azure AD) Security Group. 

Since Intune Autopilot Deployment Profiles are assigned to Entra ID groups, this script 
fully automates the zero-touch provisioning pipeline, significantly reducing new device 
setup time.

.PARAMETER GroupTag
The Group Tag (OrderID) assigned to the hardware hashes you want to target.

.PARAMETER TargetGroupId
The Object ID of the Entra ID Security Group that has the Autopilot Profile assigned.

.EXAMPLE
.\Automate-AutopilotProvisioning.ps1 -GroupTag "Engineering-Q3" -TargetGroupId "12345678-abcd-1234-abcd-1234567890ab"
#>

param (
    [Parameter(Mandatory=$true)]
    [string]$GroupTag,

    [Parameter(Mandatory=$true)]
    [string]$TargetGroupId
)

# Check and install the required Microsoft Graph modules if missing
$requiredModules = @("Microsoft.Graph.DeviceManagement.Enrollment", "Microsoft.Graph.Groups")
foreach ($module in $requiredModules) {
    if (-not (Get-Module -ListAvailable -Name $module)) {
        Write-Host "Installing $module..." -ForegroundColor Yellow
        Install-Module -Name $module -Force -AllowClobber -Scope CurrentUser
    }
}

# Connect to Microsoft Graph
Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Cyan
Connect-MgGraph -Scopes "DeviceManagementServiceConfig.ReadWrite.All", "GroupMember.ReadWrite.All"

# Fetch Autopilot devices matching the Group Tag
Write-Host "Fetching Autopilot devices with Group Tag: '$GroupTag'..." -ForegroundColor Cyan
$devices = Get-MgDeviceManagementWindowsAutopilotDeviceIdentity -Filter "groupTag eq '$GroupTag'"

if (-not $devices) {
    Write-Warning "No Autopilot devices found with Group Tag '$GroupTag'. Exiting."
    Disconnect-MgGraph
    return
}

Write-Host "Found $($devices.Count) devices. Initiating group assignment pipeline..." -ForegroundColor Green

foreach ($device in $devices) {
    Write-Host "Processing Device Serial Number: $($device.SerialNumber)"
    
    try {
        # Autopilot devices appear as devices in Entra ID. We need the Azure AD Device ID to add to the group.
        # We retrieve the associated Entra ID device using the AzureActiveDirectoryDeviceId property.
        
        $entraDeviceId = $device.AzureActiveDirectoryDeviceId
        
        if ($entraDeviceId) {
            # Add the device to the Autopilot deployment group
            New-MgGroupMember -GroupId $TargetGroupId -DirectoryObjectId $entraDeviceId
            Write-Host "  [SUCCESS] Added device $($device.SerialNumber) to Autopilot Group." -ForegroundColor Green
        } else {
            Write-Warning "  [SKIPPED] Device $($device.SerialNumber) does not have an associated Entra ID Device ID yet. It may still be syncing."
        }
    } catch {
        Write-Error "  [FAILED] Could not add device $($device.SerialNumber) to group. Error: $_"
    }
}

Write-Host "Autopilot provisioning automation complete." -ForegroundColor Cyan
Disconnect-MgGraph
