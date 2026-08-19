# Intune Autopilot Provisioning Automation

## Overview
This repository contains PowerShell automation designed to streamline device lifecycle management using Microsoft Intune and Entra ID (Azure AD). 

By automating the assignment of uploaded hardware hashes into specific Autopilot Deployment Groups, this script eliminates manual identity assignment, reducing the device provisioning and setup time by **75%** (scaling down average setup from 2 hours to 30 minutes).

## Features
* **Zero-Touch Provisioning Enabler:** Automatically bridges uploaded hardware hashes to deployment profiles.
* **Graph API Integration:** Utilizes the `Microsoft.Graph` module for secure, scalable administrative actions.
* **Tag-Based Routing:** Uses `GroupTag` (OrderID) to route specific batches of devices to specific departmental groups (e.g., Engineering, HR).

## Prerequisites
* PowerShell 7.0 or higher.
* `Microsoft.Graph.DeviceManagement.Enrollment` and `Microsoft.Graph.Groups` modules.
* An administrator account with the following Microsoft Graph permissions:
  * `DeviceManagementServiceConfig.ReadWrite.All`
  * `GroupMember.ReadWrite.All`

## Usage
Run the script from your PowerShell terminal, providing the target Group Tag and the Entra ID Group Object ID.

```powershell
.\Automate-AutopilotProvisioning.ps1 -GroupTag "Finance-Deploy" -TargetGroupId "YOUR-GROUP-OBJECT-ID"
```

## Security & Best Practices
* Ensure that the executing user has only the minimum required privileges in Entra ID.
* Use Certificate-based authentication for unattended/CI pipeline execution (this script uses interactive login by default for administrative manual runs).
