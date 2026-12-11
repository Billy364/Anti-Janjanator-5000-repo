#requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

# All lookups stay inside a verified Proton client in this Windows session.
# Only the known connection status is returned, never arbitrary interface text.
function Get-ProtonUiWindow {
    $clients = @(Get-ProtonAppProcesses)
    if ($clients.Count -ne 1) { throw 'Expected one Proton VPN client in this Windows session.' }
    $condition = New-Object Windows.Automation.PropertyCondition(
        [Windows.Automation.AutomationElement]::ProcessIdProperty, [int]$clients[0].Id)
    $windows = [Windows.Automation.AutomationElement]::RootElement.FindAll(
        [Windows.Automation.TreeScope]::Children, $condition)
    $matches = @($windows | Where-Object {
        $_.Current.ControlType -eq [Windows.Automation.ControlType]::Window -and
        $_.Current.Name -eq 'Proton VPN' -and -not $_.Current.IsOffscreen
    })
    if ($matches.Count -ne 1) { throw 'Open the Proton VPN main window and resolve any dialogs, then retry.' }
    return $matches[0]
}

function Find-ProtonUiControl {
    param([object]$Window, [string]$AutomationId)
    $condition = New-Object Windows.Automation.PropertyCondition(
        [Windows.Automation.AutomationElement]::AutomationIdProperty, $AutomationId)
    $matches = $Window.FindAll([Windows.Automation.TreeScope]::Descendants, $condition)
    if ($matches.Count -gt 1) { throw ('Ambiguous Proton control: ' + $AutomationId) }
    if ($matches.Count -eq 1) { return $matches[0] }
}

function Invoke-ProtonUiButton {
    param([string]$AutomationId)
    $window = Get-ProtonUiWindow
    $button = Find-ProtonUiControl $window $AutomationId
    if ($null -eq $button -or -not $button.Current.IsEnabled -or $button.Current.IsOffscreen) {
        throw ('Proton control is unavailable. Resolve any dialogs and retry: ' + $AutomationId)
    }
    if ($button.Current.ControlType -notin @([Windows.Automation.ControlType]::Button, [Windows.Automation.ControlType]::MenuItem)) {
        throw ('Unexpected Proton control type: ' + $AutomationId)
    }
    $pattern = $null
    if ($button.TryGetCurrentPattern([Windows.Automation.InvokePattern]::Pattern, [ref]$pattern)) {
        ([Windows.Automation.InvokePattern]$pattern).Invoke()
    } elseif ($AutomationId -eq 'TitleBarMenuButton' -and
        $button.TryGetCurrentPattern([Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$pattern)) {
        ([Windows.Automation.ExpandCollapsePattern]$pattern).Expand()
    } else { throw ('Proton control has no supported action: ' + $AutomationId) }
}

function Get-ProtonUiState {
    $window = Get-ProtonUiWindow
    $status = Find-ProtonUiControl $window 'ProtectionTitle'
    if ($null -eq $status -or $status.Current.IsOffscreen) { return 'Unknown' }

    # Proton 5.1.9/5.1.10 bind these buttons' visibility to connection state.
    # ProtectionTitle is localized and also changes with Advanced Kill Switch.
    # Require exactly one visible, enabled connection button; text alone is
    # never evidence that the tunnel has disconnected.
    $states = [ordered]@{
        ConnectionCardConnectButton = 'Disconnected'
        ConnectionCardCancelButton = 'Connecting'
        ConnectionCardDisconnectButton = 'Connected'
    }
    $visible = @()
    foreach ($id in $states.Keys) {
        $button = Find-ProtonUiControl $window $id
        if ($null -ne $button -and -not $button.Current.IsOffscreen) {
            if ($button.Current.ControlType -ne [Windows.Automation.ControlType]::Button) { return 'Unknown' }
            $visible += [pscustomobject]@{ State=$states[$id]; Enabled=$button.Current.IsEnabled }
        }
    }
    if ($visible.Count -eq 1 -and $visible[0].Enabled) { return $visible[0].State }
    return 'Unknown'
}

function Show-ProtonUi {
    # The installed launcher brings a tray-hidden client forward or starts it.
    Start-DesktopClient (Get-ProtonLaunchPath)
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        try { [void](Get-ProtonUiWindow); return } catch { }
        Start-Sleep -Milliseconds 250
    } while ($timer.Elapsed.TotalSeconds -lt 20)
    throw 'Proton main window could not be opened. Open it manually, resolve dialogs, and retry.'
}

function Wait-ProtonUiState {
    param([string[]]$Expected, [int]$TimeoutSeconds = 30, [int]$StableSamples = 1)
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $stable = 0
    $previous = 'Unknown'
    $state = 'Unknown'
    do {
        # Reacquire each time. UI navigation can invalidate automation elements.
        try { $state = Get-ProtonUiState }
        catch [Windows.Automation.ElementNotAvailableException] { $state = 'Unknown' }
        if ($Expected -contains $state) {
            if ($state -eq $previous) { $stable++ } else { $stable = 1 }
            if ($stable -ge $StableSamples) { return $state }
        } else { $stable = 0 }
        $previous = $state
        if ($timer.Elapsed.TotalSeconds -ge $TimeoutSeconds) { break }
        Start-Sleep -Milliseconds 250
    } while ($timer.Elapsed.TotalSeconds -lt $TimeoutSeconds)
    throw ('Could not verify Proton connection state (waiting for ' + ($Expected -join '/') +
        '; last state: ' + $state + '). Open Proton Home, sign in, and resolve any dialogs, then retry. Proton was not forcibly closed.')
}

function Disconnect-ProtonUi {
    # A visible main window does not mean its connection card has finished
    # loading. Allow it to settle before deciding whether to Disconnect/Cancel.
    $state = Wait-ProtonUiState -Expected @('Connected','Connecting','Disconnected') -TimeoutSeconds 10
    if ($state -eq 'Connected') { Invoke-ProtonUiButton 'ConnectionCardDisconnectButton' }
    elseif ($state -eq 'Connecting') { Invoke-ProtonUiButton 'ConnectionCardCancelButton' }
    [void](Wait-ProtonUiState -Expected 'Disconnected' -StableSamples 2)
}
