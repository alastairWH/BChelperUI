# BC Container Helper UI - Installation & Troubleshooting Guide

## Pre-Installation Checklist

- [ ] Windows 10/11 or Windows Server 2016+
- [ ] PowerShell 5.1 or higher
- [ ] Administrator access on the computer
- [ ] BcContainerHelper module installed
- [ ] .NET Framework 4.5+
- [ ] 2GB minimum free disk space

### Check Your System

Run these commands in PowerShell to verify requirements:

```powershell
# Check Windows version
[System.Environment]::OSVersion

# Check PowerShell version
$PSVersionTable.PSVersion

# Check .NET Framework version
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -Name Release

# Verify BcContainerHelper is installed
Get-Module -ListAvailable | Where-Object Name -eq BcContainerHelper
```

## Installation Steps

### Step 1: Install BcContainerHelper

The UI auto-detects BcContainerHelper from any standard module location. Install it first:

```powershell
# Install from PowerShell Gallery
Install-Module -Name BcContainerHelper -Force

# Or update if already installed
Update-Module -Name BcContainerHelper
```

**That's it!** The app will automatically find it. No path configuration needed.

### Step 2: Extract/Copy UI Files

1. Download the BC Container Helper UI project
2. Extract to your desired location (e.g., `C:\Tools\BChelperUI` or `D:\BChelperUI`)
3. Keep all files together:
   - BcHelperUI.ps1 (main application - auto-detects module)
   - Launch-BcHelperUI.ps1 (launcher)
   - Run-BcHelperUI.bat (batch launcher)
   - README.md (documentation)

### Step 3: Configure PowerShell Execution Policy

```powershell
# Set execution policy for current user
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

# Verify the change
Get-ExecutionPolicy -Scope CurrentUser
```

### Step 4: Launch the Application

**Option A: Using the Batch File (Easiest - Recommended)**
1. Right-click `Run-BcHelperUI.bat`
2. Select "Run as Administrator"
3. The UI opens and auto-scans for BcContainerHelper
4. Done! No configuration needed

**Option B: Using PowerShell**
```powershell
# Navigate to the BChelperUI folder (wherever you extracted it)
cd [Path-to-BChelperUI-folder]

# Run as Administrator (required)
.\Launch-BcHelperUI.ps1
```

**Option C: Create a Desktop Shortcut**
1. Right-click on desktop → New → Shortcut
2. Target: `cmd.exe /c "[Path-to-BChelperUI-folder]\Run-BcHelperUI.bat"`
3. Name: "BC Helper UI"
4. Advanced: Check "Run as Administrator"
5. Apply and save

## Troubleshooting Guide

### Issue: "BcContainerHelper module not found"

**Symptoms:**
- Error message when starting the UI
- Cannot find BcContainerHelper

**Solutions:**

1. Verify BcContainerHelper is installed:
   ```powershell
   Get-Module -ListAvailable BcContainerHelper
   ```

2. If not installed, install it now:
   ```powershell
   Install-Module -Name BcContainerHelper -Force
   ```

3. Check module locations:
   ```powershell
   # Show all module paths the app searches
   $env:PSModulePath -split ';'
   ```

4. If installed in a non-standard location, specify the path:
   ```powershell
   .\\BcHelperUI.ps1 -ModulePath "C:\\path\\to\\BcContainerHelper"
   ```

5. Verify the module can be imported:
   ```powershell
   Import-Module -Name BcContainerHelper -Verbose
   ```

---

### Issue: "Access Denied" or Permission Errors

**Symptoms:**
- Cannot start/stop containers
- Cannot create users
- Operations fail with permission errors

**Solutions:**

1. **Run as Administrator** (most common solution)
   - Right-click Run-BcHelperUI.bat → Run as Administrator
   - Or right-click PowerShell → Run as Administrator

2. Verify user has required permissions:
   ```powershell
   # Check current user
   [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
   
   # Check if running as admin
   [System.Security.Principal.WindowsBuiltInRole]::Administrator | ForEach-Object { [System.Security.Principal.WindowsPrincipal]::new([System.Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole($_) }
   ```

3. Grant necessary permissions:
   ```powershell
   # Use Windows Task Scheduler to run as SYSTEM
   # Or manually grant permissions to your user account
   ```

---

### Issue: Port Already in Use

**Symptoms:**
- Container fails to start
- Port conflict errors
- "Address already in use"

**Solutions:**

```powershell
# Find process using the port
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue | Select-Object OwningProcess

# Get process details
Get-Process -Id (Get-NetTCPConnection -LocalPort 8080).OwningProcess

# Stop the container gracefully first
Stop-BcContainer -containerName "containername"

# Or remove the container and recreate with different port
```

---

### Issue: Container List is Empty

**Symptoms:**
- Dropdown shows no containers
- "No container selected" message
- Refresh button shows no results

**Solutions:**

1. Click the "Refresh" button in the UI

2. Verify containers exist:
   ```powershell
   Get-BcContainers
   ```

3. If no containers exist, create one:
   ```powershell
   New-BcContainer -containerName "mycontainer" -imageName "myimage"
   ```

4. Check Docker/Hyper-V:
   ```powershell
   # List Docker containers
   docker ps -a
   
   # Or check Hyper-V VMs
   Get-VM
   ```

5. Restart Docker or container service:
   ```powershell
   # Restart Docker
   Restart-Service docker
   
   # Or restart Hyper-V
   Restart-Service vmms
   ```

---

### Issue: Operations Hang or Timeout

**Symptoms:**
- Start/Stop buttons don't respond
- Operations stuck in progress
- No Activity Log updates

**Solutions:**

1. **Wait longer** - Some operations take 5-10 minutes
   - Check Activity Log for progress

2. Close and restart the UI
   - Press Alt+F4 to force close
   - Reopen the application

3. Check container status manually:
   ```powershell
   Test-BcContainer -containerName "containername"
   ```

4. Increase timeout values in Config.ps1:
   ```powershell
   Timeouts = @{
       ContainerStartTimeout = 600  # Increase to 10 minutes
       ContainerStopTimeout = 120   # Increase to 2 minutes
   }
   ```

5. Check system resources:
   - Open Task Manager
   - Check CPU and memory usage
   - Close unnecessary applications

---

### Issue: "Cannot find path" Error

**Symptoms:**
- File not found errors
- Script path errors
- Module path not recognized

**Solutions:**

1. Verify file structure:
   ```powershell
   ls [Path-to-BChelperUI-folder]
   ```

2. Check if running from correct directory:
   ```powershell
   Get-Location
   cd [Path-to-BChelperUI-folder]
   ```

3. Update script paths if moved:
   - Edit the $ModulePath variable
   - Update launcher script paths
   - Verify all relative paths are correct

---

### Issue: UI Window Won't Open

**Symptoms:**
- Batch file runs but nothing happens
- No error message
- Process closes immediately

**Solutions:**

1. Run PowerShell directly with verbose output:
   ```powershell
   .\BcHelperUI.ps1 -Verbose
   ```

2. Check PowerShell execution policy:
   ```powershell
   Get-ExecutionPolicy -List
   ```

3. Enable script execution:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

4. Check for syntax errors:
   ```powershell
   Test-Path "[Path-to-BChelperUI-folder]\BcHelperUI.ps1"
   . "[Path-to-BChelperUI-folder]\BcHelperUI.ps1"
   ```

5. Try running with explicit path:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "[Path-to-BChelperUI-folder]\BcHelperUI.ps1"
   ```

---

### Issue: User Creation Fails

**Symptoms:**
- Error when creating user
- User not found after creation
- Permission denied

**Solutions:**

1. Verify container is running:
   ```powershell
   Test-BcContainer -containerName "containername"
   ```

2. Check username format:
   - Use valid username (no spaces or special characters)
   - Keep username under 30 characters

3. Verify email format:
   - Must be valid email format: user@domain.com

4. Create user manually to test:
   ```powershell
   New-BcContainerBcUser -containerName "containername" `
       -username "testuser" `
       -email "testuser@example.com"
   ```

5. Check container credentials:
   ```powershell
   (Get-BcContainerImageName -containerName "containername")
   ```

---

## Advanced Troubleshooting

### Enable Debug Logging

Create a Config.ps1 file from template:
```powershell
cp Config.ps1.template Config.ps1
```

Edit Config.ps1 and set:
```powershell
$Config.Advanced.DebugMode = $true
$Config.Advanced.VerboseMode = $true
```

### Check PowerShell Event Logs

```powershell
# View PowerShell errors
Get-EventLog -LogName "Windows PowerShell" -Newest 20

# Or use Event Viewer:
# Windows Logs -> Application -> Source: PowerShell
```

### View BcContainerHelper Logs

```powershell
# Get logs from container
Get-BcContainerPath -containerName "containername" | Get-ChildItem -Recurse -Filter "*log*"
```

### Reset Everything

If all else fails:

```powershell
# Remove module and reimport
Remove-Module BcContainerHelper -Force -ErrorAction SilentlyContinue
Get-Module BcContainerHelper -ListAvailable | Uninstall-Module -Force

# Reinstall
Install-Module -Name BcContainerHelper -Force -Scope CurrentUser

# Clear cached modules
Remove-Item -Path $PROFILE\Modules -Recurse -Force -ErrorAction SilentlyContinue
```

---

## Performance Optimization

### Clear Activity Log Regularly
```powershell
# Use the "Clear Log" button in the UI
# Or set MaxLogLines in Config.ps1
```

### Disable Auto-Refresh
In Config.ps1:
```powershell
$Config.UI.AutoRefreshInterval = 0  # Disable
```

### Increase Resource Limits
```powershell
# Allow more memory for PowerShell
$Host.UI.RawUI.BufferSize = New-Object System.Management.Automation.Host.Size(200, 50)
```

---

## Getting Help

If you're still stuck:

1. **Check the README.md** - Full documentation
2. **BcContainerHelper GitHub**: https://github.com/microsoft/BCContainerHelper/issues
3. **Business Central Support**: https://dynamics.microsoft.com/en-us/business-central/

---

## Key Features & Improvements

### Auto-Detection of BcContainerHelper Module

✅ **No Manual Configuration Required**
- The app automatically scans all standard PowerShell module locations
- Works on any machine with BcContainerHelper installed
- Searches in:
  - User PowerShell Modules folder
  - System PowerShell Modules folder
  - Program Files PowerShell modules
  - Any path in `$env:PSModulePath`

**Benefit**: Install the app on any computer and it just works!

### Automatic User Display in User Management Tab

✅ **Real-Time User Listing**
- Select a container and users automatically display
- No button clicks needed - information is instant
- User list updates immediately after:
  - Creating a new user
  - Running "Setup Test Users"
  - Changing containers

✅ **Shows User Information**
- Username
- Full Name
- Email Address
- Account State
- Clear formatting for easy reading

**Benefit**: Always know who has access to each container!

---

## Version Information

- **UI Version**: 1.0
- **BcContainerHelper**: 6.0+ (auto-detected, tested with 6.1.11)
- **PowerShell**: 5.1 or higher
- **Windows**: 10/11 or Server 2016+
- **Last Updated**: March 2026

---

**For additional help, check the README.md file or visit the BcContainerHelper repository.**
