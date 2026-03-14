#requires -Version 5.1

<#
.SYNOPSIS
    Windows Forms UI for BcContainerHelper PowerShell Module
.DESCRIPTION
    Provides a graphical interface for managing Business Central containers, users, and related operations.
.AUTHOR
    Generated UI for BcContainerHelper v6.1.11
#>

param(
    [string]$ModulePath
)

# ==================== AUTO-DETECT MODULE PATH ====================

function Find-BcContainerHelperModule {
    <#
    .SYNOPSIS
        Auto-scans common PowerShell module locations to find BcContainerHelper
    #>
    
    # If path is provided, use it
    if (-not [string]::IsNullOrEmpty($ModulePath)) {
        if (Test-Path $ModulePath) {
            return $ModulePath
        }
    }
    
    # Search in common module locations
    $searchPaths = @(
        "$PSHome\Modules",
        "$env:USERPROFILE\Documents\PowerShell\Modules",
        "$env:USERPROFILE\Documents\WindowsPowerShell\Modules",
        "C:\Program Files\PowerShell\Modules",
        "C:\Windows\System32\WindowsPowerShell\v1.0\Modules"
    )
    
    # Add user profile modules path if available
    if ($PROFILE) {
        $profileModules = Join-Path (Split-Path $PROFILE) "Modules"
        $searchPaths = @($profileModules) + $searchPaths
    }
    
    foreach ($searchPath in $searchPaths) {
        if (-not (Test-Path $searchPath)) { continue }
        
        $moduleDir = Get-ChildItem -Path $searchPath -Filter "BcContainerHelper" -Directory -ErrorAction SilentlyContinue | 
            Sort-Object { [version]((Get-ChildItem -Path $_.FullName -Filter "*.psd1" | Select-Object -First 1).BaseName) } -Descending |
            Select-Object -First 1
        
        if ($moduleDir) {
            return $moduleDir.FullName
        }
    }
    
    # If still not found, try Get-Module
    $module = Get-Module -ListAvailable -Name "BcContainerHelper" | Select-Object -First 1
    if ($module) {
        return $module.ModuleBase
    }
    
    return $null
}

# Find and import the module
$resolvedModulePath = Find-BcContainerHelperModule
if ($null -eq $resolvedModulePath) {
    [System.Windows.Forms.MessageBox]::Show("BcContainerHelper module not found. Please ensure it is installed in your PowerShell modules folder.", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    exit
}

try {
    Import-Module -Name $resolvedModulePath -ErrorAction Stop
} catch {
    [System.Windows.Forms.MessageBox]::Show("Failed to load BcContainerHelper module: $_", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    exit
}

# Global variables
$global:ContainerList = @()
$global:CurrentContainer = $null
$global:IsOperationRunning = $false
$global:rtbUserInfo = $null  # Reference to user info control

# ==================== HELPER FUNCTIONS ====================

function Refresh-ContainerList {
    <#
    .SYNOPSIS
        Fetches and refreshes the list of containers
    #>
    try {
        $global:ContainerList = @(Get-BcContainers)
        Update-ContainerComboBox
        return $true
    } catch {
        Show-Error "Failed to refresh containers: $_"
        return $false
    }
}

function Refresh-UserDisplay {
    <#
    .SYNOPSIS
        Refreshes the user display in the User Management tab
    #>
    if ($null -eq $global:rtbUserInfo) { return }
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        $global:rtbUserInfo.Text = "Please select a container to view users."
        return
    }
    
    try {
        $users = @(Get-BcContainerBcUser -containerName $global:CurrentContainer -tenant "default" -ErrorAction SilentlyContinue)
        
        if ($users.Count -eq 0) {
            $global:rtbUserInfo.Text = "No users found in container: $global:CurrentContainer`n`nUse the buttons above to create or import users."
        } else {
            $userDisplay = "Users in Container: $global:CurrentContainer`n"
            $userDisplay += "=" * 60 + "`n`n"
            
            foreach ($user in $users) {
                $userDisplay += "User Name: $($user.UserName)`n"
                $userDisplay += "Full Name: $($user.FullName)`n"
                $userDisplay += "Email: $($user.Email)`n"
                $userDisplay += "State: $($user.State)`n"
                $userDisplay += "-" * 60 + "`n"
            }
            
            $global:rtbUserInfo.Text = $userDisplay
        }
    } catch {
        $global:rtbUserInfo.Text = "Error retrieving users from container: $global:CurrentContainer`n`nMake sure the container is running and has a default tenant."
    }
}

function Update-ContainerComboBox {
    <#
    .SYNOPSIS
        Updates the container selection combobox with current containers
    #>
    $script:cbContainerName.Items.Clear()
    
    foreach ($container in $global:ContainerList) {
        $script:cbContainerName.Items.Add($container) | Out-Null
    }
    
    if ($script:cbContainerName.Items.Count -gt 0) {
        $script:cbContainerName.SelectedIndex = 0
        $global:CurrentContainer = $script:cbContainerName.SelectedItem
        Update-ContainerInfo
    }
}

function Update-ContainerInfo {
    <#
    .SYNOPSIS
        Displays information about the selected container
    #>
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        $script:rtbContainerInfo.Text = "No container selected"
        return
    }
    
    $info = "Container: $global:CurrentContainer`n"
    $info += "========================================`n"
    
    try {
        if (Test-BcContainer -containerName $global:CurrentContainer) {
            $info += "Status: RUNNING`n"
            $imageName = Get-BcContainerImageName -containerName $global:CurrentContainer
            $info += "Image: $imageName`n"
            
            $version = Get-BcContainerNavVersion -containerName $global:CurrentContainer
            $info += "BC Version: $version`n"
        } else {
            $info += "Status: STOPPED`n"
        }
    } catch {
        $info += "Status: UNKNOWN`n"
        $info += "Error: $_`n"
    }
    
    $script:rtbContainerInfo.Text = $info
}

function Show-Error {
    param([string]$Message)
    [System.Windows.Forms.MessageBox]::Show($Message, "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
}

function Show-Success {
    param([string]$Message)
    [System.Windows.Forms.MessageBox]::Show($Message, "Success", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
}

function Show-Info {
    param([string]$Message)
    [System.Windows.Forms.MessageBox]::Show($Message, "Information", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
}

function Log-Activity {
    param(
        [string]$Message,
        [ValidateSet("INFO", "SUCCESS", "ERROR", "WARNING")]
        [string]$Type = "INFO"
    )
    
    $timestamp = Get-Date -Format "HH:mm:ss"
    $logEntry = "[$timestamp] [$Type] $Message"
    
    $script:rtbLog.AppendText("$logEntry`n")
    $script:rtbLog.ScrollToCaret()
}

# ==================== EVENT HANDLERS ====================

function OnContainerSelectionChanged {
    if ([string]::IsNullOrEmpty($this.SelectedItem)) { return }
    $global:CurrentContainer = $this.SelectedItem
    Update-ContainerInfo
    Log-Activity "Selected container: $global:CurrentContainer" "INFO"
}

function OnStartContainer {
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        Show-Error "Please select a container"
        return
    }
    
    if ($global:IsOperationRunning) {
        Show-Error "Another operation is already running"
        return
    }
    
    $global:IsOperationRunning = $true
    $script:btnStart.Enabled = $false
    Log-Activity "Starting container: $global:CurrentContainer" "INFO"
    
    try {
        Start-BcContainer -containerName $global:CurrentContainer
        Log-Activity "Successfully started container: $global:CurrentContainer" "SUCCESS"
        Update-ContainerInfo
        Show-Success "Container started successfully!"
    } catch {
        Log-Activity "Failed to start container: $_" "ERROR"
        Show-Error "Failed to start container: $_"
    } finally {
        $global:IsOperationRunning = $false
        $script:btnStart.Enabled = $true
    }
}

function OnStopContainer {
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        Show-Error "Please select a container"
        return
    }
    
    if ($global:IsOperationRunning) {
        Show-Error "Another operation is already running"
        return
    }
    
    $confirm = [System.Windows.Forms.MessageBox]::Show("Are you sure you want to stop $global:CurrentContainer`?", "Confirm", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) {
        return
    }
    
    $global:IsOperationRunning = $true
    $script:btnStop.Enabled = $false
    Log-Activity "Stopping container: $global:CurrentContainer" "INFO"
    
    try {
        Stop-BcContainer -containerName $global:CurrentContainer
        Log-Activity "Successfully stopped container: $global:CurrentContainer" "SUCCESS"
        Update-ContainerInfo
        Show-Success "Container stopped successfully!"
    } catch {
        Log-Activity "Failed to stop container: $_" "ERROR"
        Show-Error "Failed to stop container: $_"
    } finally {
        $global:IsOperationRunning = $false
        $script:btnStop.Enabled = $true
    }
}

function OnRestartContainer {
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        Show-Error "Please select a container"
        return
    }
    
    if ($global:IsOperationRunning) {
        Show-Error "Another operation is already running"
        return
    }
    
    $global:IsOperationRunning = $true
    $script:btnRestart.Enabled = $false
    Log-Activity "Restarting container: $global:CurrentContainer" "INFO"
    
    try {
        Restart-BcContainer -containerName $global:CurrentContainer
        Log-Activity "Successfully restarted container: $global:CurrentContainer" "SUCCESS"
        Update-ContainerInfo
        Show-Success "Container restarted successfully!"
    } catch {
        Log-Activity "Failed to restart container: $_" "ERROR"
        Show-Error "Failed to restart container: $_"
    } finally {
        $global:IsOperationRunning = $false
        $script:btnRestart.Enabled = $true
    }
}

function OnRemoveContainer {
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        Show-Error "Please select a container"
        return
    }
    
    $confirm = [System.Windows.Forms.MessageBox]::Show("WARNING: This will delete the container $global:CurrentContainer and all its data. Continue?", "Confirm Deletion", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)
    if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) {
        return
    }
    
    if ($global:IsOperationRunning) {
        Show-Error "Another operation is already running"
        return
    }
    
    $global:IsOperationRunning = $true
    $script:btnRemove.Enabled = $false
    Log-Activity "Removing container: $global:CurrentContainer" "INFO"
    
    try {
        Remove-BcContainer -containerName $global:CurrentContainer
        Log-Activity "Successfully removed container: $global:CurrentContainer" "SUCCESS"
        Refresh-ContainerList
        Show-Success "Container removed successfully!"
    } catch {
        Log-Activity "Failed to remove container: $_" "ERROR"
        Show-Error "Failed to remove container: $_"
    } finally {
        $global:IsOperationRunning = $false
        $script:btnRemove.Enabled = $true
    }
}

function OnRefreshContainers {
    Log-Activity "Refreshing container list..." "INFO"
    if (Refresh-ContainerList) {
        Log-Activity "Container list refreshed" "SUCCESS"
    }
}

function OnCreateUser {
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        Show-Error "Please select a container"
        return
    }
    
    # Create a dialog for user creation
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "Create New User"
    $form.Width = 400
    $form.Height = 280
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterParent
    
    # Username label and textbox
    $lblUsername = New-Object System.Windows.Forms.Label
    $lblUsername.Text = "Username:"
    $lblUsername.Location = New-Object System.Drawing.Point(20, 20)
    $lblUsername.Size = New-Object System.Drawing.Size(100, 20)
    
    $txtUsername = New-Object System.Windows.Forms.TextBox
    $txtUsername.Location = New-Object System.Drawing.Point(130, 20)
    $txtUsername.Size = New-Object System.Drawing.Size(240, 20)
    
    # Password label and textbox
    $lblPassword = New-Object System.Windows.Forms.Label
    $lblPassword.Text = "Password:"
    $lblPassword.Location = New-Object System.Drawing.Point(20, 50)
    $lblPassword.Size = New-Object System.Drawing.Size(100, 20)
    
    $txtPassword = New-Object System.Windows.Forms.TextBox
    $txtPassword.Location = New-Object System.Drawing.Point(130, 50)
    $txtPassword.Size = New-Object System.Drawing.Size(240, 20)
    $txtPassword.UseSystemPasswordChar = $true
    
    # Email label and textbox
    $lblEmail = New-Object System.Windows.Forms.Label
    $lblEmail.Text = "Email:"
    $lblEmail.Location = New-Object System.Drawing.Point(20, 80)
    $lblEmail.Size = New-Object System.Drawing.Size(100, 20)
    
    $txtEmail = New-Object System.Windows.Forms.TextBox
    $txtEmail.Location = New-Object System.Drawing.Point(130, 80)
    $txtEmail.Size = New-Object System.Drawing.Size(240, 20)
    
    # Full Name label and textbox
    $lblFullName = New-Object System.Windows.Forms.Label
    $lblFullName.Text = "Full Name:"
    $lblFullName.Location = New-Object System.Drawing.Point(20, 110)
    $lblFullName.Size = New-Object System.Drawing.Size(100, 20)
    
    $txtFullName = New-Object System.Windows.Forms.TextBox
    $txtFullName.Location = New-Object System.Drawing.Point(130, 110)
    $txtFullName.Size = New-Object System.Drawing.Size(240, 20)
    
    # Buttons
    $btnCreateUser = New-Object System.Windows.Forms.Button
    $btnCreateUser.Text = "Create"
    $btnCreateUser.Location = New-Object System.Drawing.Point(130, 150)
    $btnCreateUser.Size = New-Object System.Drawing.Size(100, 30)
    $btnCreateUser.Add_Click({
        if ([string]::IsNullOrEmpty($txtUsername.Text)) {
            Show-Error "Username is required"
            return
        }
        
        if ([string]::IsNullOrEmpty($txtPassword.Text)) {
            Show-Error "Password is required"
            return
        }
        
        if ([string]::IsNullOrEmpty($txtEmail.Text)) {
            Show-Error "Email is required"
            return
        }
        
        Log-Activity "Creating user $($txtUsername.Text) in container $global:CurrentContainer" "INFO"
        
        try {
            # Create PSCredential object from username and password
            $securePassword = ConvertTo-SecureString -String $txtPassword.Text -AsPlainText -Force
            $credential = New-Object System.Management.Automation.PSCredential($txtUsername.Text, $securePassword)
            
            # Create the user with the credential
            New-BcContainerBcUser -containerName $global:CurrentContainer `
                -credential $credential `
                -AuthenticationEmail $txtEmail.Text `
                -FullName $txtFullName.Text
            
            Log-Activity "User created successfully: $($txtUsername.Text)" "SUCCESS"
            Show-Success "User created successfully!"
            Refresh-UserDisplay
            $form.Close()
        } catch {
            Log-Activity "Failed to create user: $_" "ERROR"
            Show-Error "Failed to create user: $_"
        }
    })
    
    $btnCancel = New-Object System.Windows.Forms.Button
    $btnCancel.Text = "Cancel"
    $btnCancel.Location = New-Object System.Drawing.Point(240, 150)
    $btnCancel.Size = New-Object System.Drawing.Size(100, 30)
    $btnCancel.Add_Click({ $form.Close() })
    
    $form.Controls.AddRange(@($lblUsername, $txtUsername, $lblPassword, $txtPassword, $lblEmail, $txtEmail, $lblFullName, $txtFullName, $btnCreateUser, $btnCancel))
    $form.ShowDialog()
}

function OnSetupTestUsers {
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        Show-Error "Please select a container"
        return
    }
    
    if ($global:IsOperationRunning) {
        Show-Error "Another operation is already running"
        return
    }
    
    $global:IsOperationRunning = $true
    Log-Activity "Setting up test users in container: $global:CurrentContainer" "INFO"
    
    try {
        Setup-BcContainerTestUsers -containerName $global:CurrentContainer
        Log-Activity "Test users setup completed for: $global:CurrentContainer" "SUCCESS"
        Show-Success "Test users created successfully!"
        Refresh-UserDisplay
    } catch {
        Log-Activity "Failed to setup test users: $_" "ERROR"
        Show-Error "Failed to setup test users: $_"
    } finally {
        $global:IsOperationRunning = $false
    }
}

function OnViewUsers {
    if ([string]::IsNullOrEmpty($global:CurrentContainer)) {
        Show-Error "Please select a container"
        return
    }
    
    if ($global:IsOperationRunning) {
        Show-Error "Another operation is already running"
        return
    }
    
    $global:IsOperationRunning = $true
    Log-Activity "Retrieving users from container: $global:CurrentContainer" "INFO"
    
    try {
        # Try to get users from the default tenant
        # Most containers use "default" as the default tenant
        $users = @(Get-BcContainerBcUser -containerName $global:CurrentContainer -tenant "default")
        
        if ($users.Count -eq 0) {
            Show-Info "No users found in container '$global:CurrentContainer' for default tenant"
            Log-Activity "No users found in container: $global:CurrentContainer" "INFO"
        } else {
            # Display users in a formatted window
            $userForm = New-Object System.Windows.Forms.Form
            $userForm.Text = "BC Users - $global:CurrentContainer"
            $userForm.Width = 700
            $userForm.Height = 500
            $userForm.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterParent
            
            # Create a DataGridView to display users
            $dataGridView = New-Object System.Windows.Forms.DataGridView
            $dataGridView.Location = New-Object System.Drawing.Point(10, 10)
            $dataGridView.Size = New-Object System.Drawing.Size(670, 420)
            $dataGridView.AllowUserToAddRows = $false
            $dataGridView.AllowUserToDeleteRows = $false
            $dataGridView.ReadOnly = $true
            $dataGridView.AutoSizeColumnsMode = [System.Windows.Forms.DataGridViewAutoSizeColumnsMode]::AllCells
            
            # Add columns
            $dataGridView.Columns.Add("UserName", "User Name") | Out-Null
            $dataGridView.Columns.Add("FullName", "Full Name") | Out-Null
            $dataGridView.Columns.Add("Email", "Email") | Out-Null
            $dataGridView.Columns.Add("State", "State") | Out-Null
            
            # Add user data
            foreach ($user in $users) {
                $dataGridView.Rows.Add($user.UserName, $user.FullName, $user.Email, $user.State) | Out-Null
            }
            
            # Close button
            $btnClose = New-Object System.Windows.Forms.Button
            $btnClose.Text = "Close"
            $btnClose.Location = New-Object System.Drawing.Point(300, 440)
            $btnClose.Size = New-Object System.Drawing.Size(100, 30)
            $btnClose.Add_Click({ $userForm.Close() })
            
            $userForm.Controls.AddRange(@($dataGridView, $btnClose))
            $userForm.ShowDialog() | Out-Null
            
            Log-Activity "Retrieved $($users.Count) user(s) from container: $global:CurrentContainer" "SUCCESS"
        }
    } catch {
        Log-Activity "Failed to retrieve users: $_" "ERROR"
        Show-Error "Failed to retrieve users: $_`n`nNote: This may fail if:`n- The container is not running`n- The tenant doesn't exist`n- The tenant name is not 'default'"
    } finally {
        $global:IsOperationRunning = $false
    }
}

function OnClearLog {
    $script:rtbLog.Clear()
    Log-Activity "Log cleared" "INFO"
}

# ==================== FORM CREATION ====================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$script:form = New-Object System.Windows.Forms.Form
$script:form.Text = "BC Container Helper - UI Manager"
$script:form.Width = 1000
$script:form.Height = 700
$script:form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$script:form.AutoSize = $false

# Create menu strip
$menuStrip = New-Object System.Windows.Forms.MenuStrip
$fileMenu = New-Object System.Windows.Forms.ToolStripMenuItem -ArgumentList "&File"
$exitMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem -ArgumentList "E&xit"
$exitMenuItem.Add_Click({ $script:form.Close() })
$fileMenu.DropDownItems.Add($exitMenuItem) | Out-Null
$menuStrip.Items.Add($fileMenu) | Out-Null

$helpMenu = New-Object System.Windows.Forms.ToolStripMenuItem -ArgumentList "&Help"
$aboutMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem -ArgumentList "&About"
$aboutMenuItem.Add_Click({
    Show-Info "BC Container Helper UI Manager`nVersion 1.0`n`nManage Business Central containers, users, and deployments.`n`nBased on BcContainerHelper v6.1.11"
})
$helpMenu.DropDownItems.Add($aboutMenuItem) | Out-Null
$menuStrip.Items.Add($helpMenu) | Out-Null

$script:form.MainMenuStrip = $menuStrip
$script:form.Controls.Add($menuStrip)

# Create tab control
$tabControl = New-Object System.Windows.Forms.TabControl
$tabControl.Location = New-Object System.Drawing.Point(10, 30)
$tabControl.Size = New-Object System.Drawing.Size(960, 620)

# ==================== TAB 1: CONTAINER MANAGEMENT ====================
$tabContainers = New-Object System.Windows.Forms.TabPage
$tabContainers.Text = "Container Management"

# Container selection panel
$panelContainer = New-Object System.Windows.Forms.Panel
$panelContainer.Location = New-Object System.Drawing.Point(10, 10)
$panelContainer.Size = New-Object System.Drawing.Size(920, 100)
$panelContainer.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

$lblContainer = New-Object System.Windows.Forms.Label
$lblContainer.Text = "Select Container:"
$lblContainer.Location = New-Object System.Drawing.Point(10, 10)
$lblContainer.Size = New-Object System.Drawing.Size(100, 20)

$script:cbContainerName = New-Object System.Windows.Forms.ComboBox
$script:cbContainerName.Location = New-Object System.Drawing.Point(130, 10)
$script:cbContainerName.Size = New-Object System.Drawing.Size(560, 20)
$script:cbContainerName.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
$script:cbContainerName.Add_SelectedIndexChanged({ OnContainerSelectionChanged })

$script:btnRefresh = New-Object System.Windows.Forms.Button
$script:btnRefresh.Text = "Refresh"
$script:btnRefresh.Location = New-Object System.Drawing.Point(700, 10)
$script:btnRefresh.Size = New-Object System.Drawing.Size(80, 25)
$script:btnRefresh.Add_Click({ OnRefreshContainers })

# Container action buttons
$script:btnStart = New-Object System.Windows.Forms.Button
$script:btnStart.Text = "Start"
$script:btnStart.Location = New-Object System.Drawing.Point(10, 40)
$script:btnStart.Size = New-Object System.Drawing.Size(80, 25)
$script:btnStart.BackColor = [System.Drawing.Color]::LightGreen
$script:btnStart.Add_Click({ OnStartContainer })

$script:btnStop = New-Object System.Windows.Forms.Button
$script:btnStop.Text = "Stop"
$script:btnStop.Location = New-Object System.Drawing.Point(100, 40)
$script:btnStop.Size = New-Object System.Drawing.Size(80, 25)
$script:btnStop.BackColor = [System.Drawing.Color]::LightCoral
$script:btnStop.Add_Click({ OnStopContainer })

$script:btnRestart = New-Object System.Windows.Forms.Button
$script:btnRestart.Text = "Restart"
$script:btnRestart.Location = New-Object System.Drawing.Point(190, 40)
$script:btnRestart.Size = New-Object System.Drawing.Size(80, 25)
$script:btnRestart.BackColor = [System.Drawing.Color]::LightYellow
$script:btnRestart.Add_Click({ OnRestartContainer })

$script:btnRemove = New-Object System.Windows.Forms.Button
$script:btnRemove.Text = "Remove"
$script:btnRemove.Location = New-Object System.Drawing.Point(280, 40)
$script:btnRemove.Size = New-Object System.Drawing.Size(80, 25)
$script:btnRemove.BackColor = [System.Drawing.Color]::IndianRed
$script:btnRemove.Add_Click({ OnRemoveContainer })

# Container info panel
$panelInfo = New-Object System.Windows.Forms.Panel
$panelInfo.Location = New-Object System.Drawing.Point(10, 120)
$panelInfo.Size = New-Object System.Drawing.Size(450, 450)
$panelInfo.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

$lblInfo = New-Object System.Windows.Forms.Label
$lblInfo.Text = "Container Information"
$lblInfo.Location = New-Object System.Drawing.Point(10, 10)
$lblInfo.Size = New-Object System.Drawing.Size(430, 20)
$lblInfo.Font = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Bold)

$script:rtbContainerInfo = New-Object System.Windows.Forms.RichTextBox
$script:rtbContainerInfo.Location = New-Object System.Drawing.Point(10, 35)
$script:rtbContainerInfo.Size = New-Object System.Drawing.Size(430, 405)
$script:rtbContainerInfo.ReadOnly = $true
$script:rtbContainerInfo.ScrollBars = [System.Windows.Forms.RichTextBoxScrollBars]::Vertical

$panelInfo.Controls.AddRange(@($lblInfo, $script:rtbContainerInfo))

# Activity Log panel
$panelLog = New-Object System.Windows.Forms.Panel
$panelLog.Location = New-Object System.Drawing.Point(470, 120)
$panelLog.Size = New-Object System.Drawing.Size(460, 450)
$panelLog.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

$lblActivityLog = New-Object System.Windows.Forms.Label
$lblActivityLog.Text = "Activity Log"
$lblActivityLog.Location = New-Object System.Drawing.Point(10, 10)
$lblActivityLog.Size = New-Object System.Drawing.Size(440, 20)
$lblActivityLog.Font = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Bold)

$script:rtbLog = New-Object System.Windows.Forms.RichTextBox
$script:rtbLog.Location = New-Object System.Drawing.Point(10, 35)
$script:rtbLog.Size = New-Object System.Drawing.Size(440, 370)
$script:rtbLog.ReadOnly = $true
$script:rtbLog.ScrollBars = [System.Windows.Forms.RichTextBoxScrollBars]::Vertical

$btnClearLog = New-Object System.Windows.Forms.Button
$btnClearLog.Text = "Clear Log"
$btnClearLog.Location = New-Object System.Drawing.Point(310, 410)
$btnClearLog.Size = New-Object System.Drawing.Size(140, 25)
$btnClearLog.Add_Click({ OnClearLog })

$panelLog.Controls.AddRange(@($lblActivityLog, $script:rtbLog, $btnClearLog))

# Add controls to container tab
$panelContainer.Controls.AddRange(@($lblContainer, $script:cbContainerName, $script:btnRefresh,
    $script:btnStart, $script:btnStop, $script:btnRestart, $script:btnRemove))

$tabContainers.Controls.AddRange(@($panelContainer, $panelInfo, $panelLog))

# ==================== TAB 2: USER MANAGEMENT ====================
$tabUsers = New-Object System.Windows.Forms.TabPage
$tabUsers.Text = "User Management"

$panelUserManagement = New-Object System.Windows.Forms.Panel
$panelUserManagement.Location = New-Object System.Drawing.Point(10, 10)
$panelUserManagement.Size = New-Object System.Drawing.Size(920, 560)
$panelUserManagement.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

$lblUserContainer = New-Object System.Windows.Forms.Label
$lblUserContainer.Text = "Select Container:"
$lblUserContainer.Location = New-Object System.Drawing.Point(10, 15)
$lblUserContainer.Size = New-Object System.Drawing.Size(100, 20)

$script:cbUserContainer = New-Object System.Windows.Forms.ComboBox
$script:cbUserContainer.Location = New-Object System.Drawing.Point(130, 15)
$script:cbUserContainer.Size = New-Object System.Drawing.Size(560, 20)
$script:cbUserContainer.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
$script:cbUserContainer.Add_SelectedIndexChanged({
    if ($script:cbUserContainer.SelectedIndex -eq -1) { return }
    $global:CurrentContainer = $script:cbUserContainer.SelectedItem
    Refresh-UserDisplay
})

$btnRefreshUserContainers = New-Object System.Windows.Forms.Button
$btnRefreshUserContainers.Text = "Refresh"
$btnRefreshUserContainers.Location = New-Object System.Drawing.Point(700, 10)
$btnRefreshUserContainers.Size = New-Object System.Drawing.Size(80, 25)
$btnRefreshUserContainers.Add_Click({
    Log-Activity "Refreshing container list in User Management..." "INFO"
    if (Refresh-ContainerList) {
        $script:cbUserContainer.Items.Clear()
        foreach ($container in $global:ContainerList) {
            $script:cbUserContainer.Items.Add($container) | Out-Null
        }
        if ($script:cbUserContainer.Items.Count -gt 0) {
            $script:cbUserContainer.SelectedIndex = 0
            Refresh-UserDisplay
        }
        Log-Activity "Container list refreshed" "SUCCESS"
    }
})

$btnCreateUserManual = New-Object System.Windows.Forms.Button
$btnCreateUserManual.Text = "Create User"
$btnCreateUserManual.Location = New-Object System.Drawing.Point(10, 50)
$btnCreateUserManual.Size = New-Object System.Drawing.Size(130, 30)
$btnCreateUserManual.BackColor = [System.Drawing.Color]::LightBlue
$btnCreateUserManual.Add_Click({
    if ($script:cbUserContainer.SelectedIndex -eq -1) {
        Show-Error "Please select a container first"
        return
    }
    $global:CurrentContainer = $script:cbUserContainer.SelectedItem
    OnCreateUser
})

$btnSetupTestUsers = New-Object System.Windows.Forms.Button
$btnSetupTestUsers.Text = "Setup Test Users"
$btnSetupTestUsers.Location = New-Object System.Drawing.Point(150, 50)
$btnSetupTestUsers.Size = New-Object System.Drawing.Size(130, 30)
$btnSetupTestUsers.BackColor = [System.Drawing.Color]::LightBlue
$btnSetupTestUsers.Add_Click({
    if ($script:cbUserContainer.SelectedIndex -eq -1) {
        Show-Error "Please select a container first"
        return
    }
    $global:CurrentContainer = $script:cbUserContainer.SelectedItem
    OnSetupTestUsers
})

$btnViewUsers = New-Object System.Windows.Forms.Button
$btnViewUsers.Text = "View Users"
$btnViewUsers.Location = New-Object System.Drawing.Point(290, 50)
$btnViewUsers.Size = New-Object System.Drawing.Size(100, 30)
$btnViewUsers.BackColor = [System.Drawing.Color]::LightCyan
$btnViewUsers.Add_Click({
    if ($script:cbUserContainer.SelectedIndex -eq -1) {
        Show-Error "Please select a container first"
        return
    }
    $global:CurrentContainer = $script:cbUserContainer.SelectedItem
    OnViewUsers
})

$lblInfo = New-Object System.Windows.Forms.Label
$lblInfo.Text = "Current Users in Container"
$lblInfo.Location = New-Object System.Drawing.Point(10, 100)
$lblInfo.Size = New-Object System.Drawing.Size(900, 20)
$lblInfo.Font = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Bold)

$script:rtbUserInfo = New-Object System.Windows.Forms.RichTextBox
$script:rtbUserInfo.Location = New-Object System.Drawing.Point(10, 130)
$script:rtbUserInfo.Size = New-Object System.Drawing.Size(900, 410)
$script:rtbUserInfo.ReadOnly = $true
$script:rtbUserInfo.ScrollBars = [System.Windows.Forms.RichTextBoxScrollBars]::Vertical
$script:rtbUserInfo.Text = "Please select a container to view users."

# Store reference in global variable for Refresh-UserDisplay function
$global:rtbUserInfo = $script:rtbUserInfo

$panelUserManagement.Controls.AddRange(@($lblUserContainer, $script:cbUserContainer, $btnRefreshUserContainers, $btnCreateUserManual, $btnSetupTestUsers, $btnViewUsers, $lblInfo, $script:rtbUserInfo))
$tabUsers.Controls.Add($panelUserManagement)

# ==================== TAB 3: INFORMATION ====================
$tabInfo = New-Object System.Windows.Forms.TabPage
$tabInfo.Text = "Information & Help"

$panelInfoTab = New-Object System.Windows.Forms.Panel
$panelInfoTab.Location = New-Object System.Drawing.Point(10, 10)
$panelInfoTab.Size = New-Object System.Drawing.Size(920, 560)
$panelInfoTab.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

$rtbInfoContent = New-Object System.Windows.Forms.RichTextBox
$rtbInfoContent.Location = New-Object System.Drawing.Point(10, 10)
$rtbInfoContent.Size = New-Object System.Drawing.Size(900, 540)
$rtbInfoContent.ReadOnly = $true
$rtbInfoContent.ScrollBars = [System.Windows.Forms.RichTextBoxScrollBars]::Vertical
$rtbInfoContent.Text = @"
BC CONTAINER HELPER UI MANAGER - VERSION 1.0
=============================================

ABOUT
This application provides a graphical interface for managing Business Central containers using the BcContainerHelper PowerShell module.

QUICK START
1. Go to the "Container Management" tab
2. Select a container from the dropdown
3. Click "Refresh" to load the latest containers
4. Use the Start, Stop, Restart, or Remove buttons

TABS OVERVIEW
- Container Management: Start, stop, restart, and remove containers
- User Management: Create users and manage container user accounts
- Information & Help: Documentation and helpful tips

KEY FEATURES
✓ Container lifecycle management (Start, Stop, Restart, Remove)
✓ Real-time container status monitoring
✓ User creation and management
✓ Test user setup
✓ Activity logging
✓ Container information display

TIPS & BEST PRACTICES
1. Always ensure a container is running before performing operations
2. Use "Refresh" button to get the latest container list
3. Check the Activity Log for operation feedback
4. Test user setup is useful for development environments
5. Be careful with Remove operation - it cannot be undone

TROUBLESHOOTING
- Container not appearing in list: Click "Refresh" button
- Operations failing: Check if container is running
- Permission issues: Ensure you have admin rights
- Module not loading: Verify BcContainerHelper path is correct

MODULE INFORMATION
Module: BcContainerHelper v6.1.11
Location: C:\Users\Alastair\Documents\PowerShell\Modules\BcContainerHelper\6.1.11

SUPPORTED OPERATIONS
Containers:
  • New-BcContainer         - Create new containers
  • Start-BcContainer       - Start containers
  • Stop-BcContainer        - Stop containers
  • Restart-BcContainer     - Restart service tier
  • Remove-BcContainer      - Delete containers
  • Get-BcContainers        - List all containers
  • Test-BcContainer        - Check container status

Users:
  • New-BcContainerBcUser        - Create BC users
  • New-BcContainerWindowsUser   - Create Windows users
  • Setup-BcContainerTestUsers   - Setup test users

Information:
  • Get-BcContainerImageName     - Get container image
  • Get-BcContainerNavVersion    - Get BC version
  • Get-BcContainerId            - Get container ID

SUPPORT & DOCUMENTATION
For more information about BcContainerHelper, visit:
https://github.com/microsoft/BCContainerHelper

For Business Central documentation:
https://docs.microsoft.com/dynamics365/business-central/

CONTACT
Created for BC development and container management
"@

$panelInfoTab.Controls.Add($rtbInfoContent)
$tabInfo.Controls.Add($panelInfoTab)

# Add tabs to tab control
$tabControl.TabPages.AddRange(@($tabContainers, $tabUsers, $tabInfo))
$script:form.Controls.Add($tabControl)

# ==================== FORM INITIALIZATION ====================

$script:form.Add_Load({
    Log-Activity "Application started" "INFO"
    Log-Activity "Loading container list..." "INFO"
    
    Refresh-ContainerList
    
    # Populate user management container list
    foreach ($container in $global:ContainerList) {
        $script:cbUserContainer.Items.Add($container) | Out-Null
    }
    
    if ($script:cbUserContainer.Items.Count -gt 0) {
        $script:cbUserContainer.SelectedIndex = 0
        # Populate initial user display
        Refresh-UserDisplay
    } else {
        $global:rtbUserInfo.Text = "No containers found. Click Refresh to scan for containers."
    }
    
    Log-Activity "Ready for operations" "SUCCESS"
})

$script:form.Add_FormClosing({
    Log-Activity "Application closed" "INFO"
})

# Show the form
[void]$script:form.ShowDialog()
