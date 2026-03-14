# BC Container Helper UI

A Windows Forms graphical interface for managing Business Central containers using the **BcContainerHelper** PowerShell module.

## Overview

This application provides an easy-to-use GUI for:
- **Container Management**: Start, stop, restart, and remove Business Central containers
- **User Management**: Create users and manage container accounts
- **Monitoring**: Real-time status and information about containers
- **Activity Logging**: Track all operations with detailed logs

## Features

✅ **Container Lifecycle Management**
- Start/Stop containers
- Restart service tiers
- Remove containers
- View container status and details

✅ **User Management**
- Create individual BC users
- Setup predefined test users
- Manage user accounts in containers

✅ **Real-time Information**
- Container status display
- Version information
- Container image details
- Activity logging

✅ **User-Friendly Interface**
- Tabbed interface for easy navigation
- One-click operations
- Confirmation dialogs for destructive actions
- Comprehensive activity log

## Requirements

- **PowerShell 5.1+** (PowerShell Core 7.0+ compatible)
- **Windows operating system** (Windows Forms requirement)
- **Administrator privileges**
- **BcContainerHelper module** installed in any standard PowerShell module location
  - The app auto-detects the module, no path configuration needed!

Optional:
- Docker/Hyper-V for running containers
- Business Central environment available

## Installation

1. **Download or Clone** the BChelperUI project from GitHub
   - Download as ZIP and extract
   - Or: `git clone <repository-url>`

2. **Install BcContainerHelper** (if not already installed):
   ```powershell
   Install-Module -Name BcContainerHelper -Force
   ```

3. **Set PowerShell Execution Policy** (one-time setup):
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

4. **Done!** The app will automatically find and load BcContainerHelper from any standard module location

## Quick Start

### Easiest Method: Using the Batch File
1. Extract the BChelperUI folder to your desired location
2. Double-click `Run-BcHelperUI.bat`
3. Select "Run as Administrator" when prompted
4. The UI opens and auto-scans for BcContainerHelper
5. **Done!** No configuration needed

### Alternative Method 1: Using the Launcher
1. Open PowerShell as Administrator
2. Navigate to the BChelperUI folder
3. Run the launcher:
   ```powershell
   .\Launch-BcHelperUI.ps1
   ```

### Alternative Method 2: Direct Execution
1. Open PowerShell as Administrator
2. Navigate to the BChelperUI folder
3. Run the UI script:
   ```powershell
   .\BcHelperUI.ps1
   ```

## Usage Guide

### Container Management Tab

#### Selecting a Container
1. Click the **"Select Container"** dropdown
2. Choose a container from the list
3. Click **"Refresh"** to reload the container list if needed

#### Starting a Container
1. Select a container
2. Click the **"Start"** button (green)
3. Wait for the operation to complete
4. Check the Activity Log for confirmation

#### Stopping a Container
1. Select a container
2. Click the **"Stop"** button (red)
3. Confirm the action in the dialog
4. Wait for the operation to complete

#### Restarting a Container
1. Select a container
2. Click the **"Restart"** button (yellow)
3. This restarts the service tier without removing the container
4. Check the Activity Log

#### Removing a Container
1. Select a container
2. Click the **"Remove"** button
3. **WARNING**: This will delete the container and all its data
4. Confirm the action in the warning dialog
5. The container list will automatically refresh

#### Viewing Container Information
- Container information is displayed in the **"Container Information"** panel
- Shows status (Running/Stopped), image name, BC version, and more
- Updates automatically when you select a container

### User Management Tab

#### Viewing Users
1. Switch to the **User Management** tab
2. Select a container from the dropdown
3. **Current users automatically display** in the panel below
4. The list updates automatically when you:
   - Change the selected container
   - Create a new user
   - Run "Setup Test Users"

#### Creating a New User
1. Select a container from the dropdown
2. Click **"Create User"** (blue button)
3. Enter user details:
   - **Username**: The user's login name
   - **Password**: Initial password (required)
   - **Email**: The user's email address
   - **Full Name**: The user's full name
4. Click **"Create"** to add the user
5. The user list updates automatically
6. Check the Activity Log for operation status

#### Adding Test Users
1. Select a container from the dropdown
2. Click **"Setup Test Users"** (blue button)
3. The system will create predefined test users with various roles
4. Test users are created instantly
5. The user list updates automatically
6. Check the Activity Log for completion status

### Information Tab

View comprehensive documentation about:
- Quick start guide
- Feature overview
- Best practices
- Troubleshooting tips
- Supported operations
- Module information

## Tabs Overview

### 1. Container Management
Main tab for container operations
- Container selection and refresh
- Start, Stop, Restart, Remove buttons
- Container information display
- Activity log with color-coded messages

### 2. User Management
Manage users in containers
- Container selection
- Create individual users
- Setup test users
- User management operations guide

### 3. Information & Help
Documentation and reference
- Quick start guide
- Feature overview
- Troubleshooting guide
- Supported operations list
- Best practices

## Activity Log

The Activity Log shows all operations with timestamps and status:
- **[INFO]** - General information messages
- **[SUCCESS]** - Successfully completed operations
- **[ERROR]** - Failed operations with error details
- **[WARNING]** - Warning messages

Clear the log using the "Clear Log" button when needed.

## Best Practices

1. **Before Operations**
   - Verify the container is selected correctly
   - Check if the container is running (for stop operations)
   - Ensure you have admin privileges

2. **Container Management**
   - Use "Refresh" regularly to get the latest container list
   - Don't remove containers unless absolutely necessary
   - Stop containers gracefully before removing them when possible

3. **User Management**
   - Test users are for development environments only
   - Always provide a valid email when creating users
   - Document created users for team reference

4. **Monitoring**
   - Check the Activity Log after each operation
   - Review container information to verify status
   - Pay attention to error messages

## Troubleshooting

### Issue: Container List is Empty
**Solution:**
1. Click the "Refresh" button
2. Ensure containers are actually created in your system
3. Check if BcContainerHelper is properly installed

### Issue: "Failed to load BcContainerHelper module" Error
**Solution:**
1. Verify the module path is correct
2. Check that BcContainerHelper is installed:
   ```powershell
   Get-Module -ListAvailable | Where-Object Name -eq BcContainerHelper
   ```
3. Update the module path in `BcHelperUI.ps1` if needed

### Issue: "Access Denied" or Permission Errors
**Solution:**
1. Run PowerShell as Administrator
2. Check your Azure AD or Windows authentication
3. Verify user has appropriate permissions in the container

### Issue: Operations Hanging or Timing Out
**Solution:**
1. Check container status with Docker
2. Verify network connectivity
3. Restart the UI application
4. Check BcContainerHelper logs for details

### Issue: User Creation Fails
**Solution:**
1. Verify container is running
2. Ensure you're providing all required information
3. Check if the username already exists
4. Verify email format is valid

## Configuration

### Automatic Module Detection (No Configuration Needed!)

The app automatically scans common module locations to find BcContainerHelper:
- User PowerShell Modules folder
- System PowerShell Modules folder  
- Program Files PowerShell modules
- Any location in `$env:PSModulePath`

**No manual path configuration is required.** Just ensure BcContainerHelper is installed in a standard location.

### Override Module Path (Optional)

If you want to specify a custom module path, run:
```powershell
.\BcHelperUI.ps1 -ModulePath "C:\path\to\BcContainerHelper"
```

## Known Limitations

- Requires Windows Forms support (Windows only)
- Operations run sequentially (no parallel multi-container operations)
- No scheduling or automation features
- Limited to operations exposed by the launcher UI

## Supported BcContainerHelper Versions

- **BcContainerHelper 6.0+** (tested with 6.1.11)
- Compatible with Business Central 2023 and later
- Works with any modern version in standard module locations
- Auto-detection works across all compatible versions

## File Structure

```
BChelperUI/
├── BcHelperUI.ps1           # Main UI application
├── Launch-BcHelperUI.ps1    # Launcher script
├── README.md                # This file
└── Run-BcHelperUI.bat       # Windows batch launcher (optional)
```

## Advanced Usage

### Running from Command Line

```powershell
# With specific module path
.\BcHelperUI.ps1 -ModulePath "C:\path\to\BcContainerHelper"

# Running hidden
Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command '& `"[Path-to-BChelperUI-folder]\BcHelperUI.ps1`"'" -WindowStyle Normal
```

### Creating a Scheduled Task

You can create a scheduled task to launch the UI at startup:

```powershell
$action = New-ScheduledTaskAction -Execute 'PowerShell' -Argument "-NoProfile -ExecutionPolicy Bypass -Command '& `"[Path-to-BChelperUI-folder]\Launch-BcHelperUI.ps1`"'"
$trigger = New-ScheduledTaskTrigger -AtLogOn
Register-ScheduledTask -TaskName "BC Helper UI" -Action $action -Trigger $trigger -RunLevel Highest
```

## Contributing

To extend this UI with additional features:

1. Add new tabs by creating additional TabPage objects
2. Implement new functions in the **HELPER FUNCTIONS** section
3. Add corresponding event handlers in the **EVENT HANDLERS** section
4. Update documentation in the Information tab

## License

This UI wrapper for BcContainerHelper is provided as-is. BcContainerHelper is maintained by Microsoft.

## Support

For issues with:
- **BcContainerHelper**: https://github.com/microsoft/BCContainerHelper
- **Business Central**: https://docs.microsoft.com/dynamics365/business-central/
- **This UI**: Check the Troubleshooting section above

## Version History

### v1.0 (March 2026)
- Initial release
- Container management features
- User management features
- Activity logging
- Comprehensive documentation

## Tips & Tricks

### Keyboard Shortcuts
- **Tab**: Move between controls
- **Enter**: Activate focused button
- **Alt+F4**: Close application
- **Ctrl+A**: Select all in text boxes

### Performance Tips
1. Refresh container list only when needed
2. Close unused tabs to reduce memory usage
3. Clear Activity Log regularly to maintain performance

### Security Notes
1. Always run as Administrator only when needed
2. Be careful with "Remove Container" - it's permanent
3. Don't share container credentials through logs
4. Ensure proper access controls on container data

---

**Created for: Business Central Container Management**  
**Version: 1.0**  
**Last Updated: March 2026**
