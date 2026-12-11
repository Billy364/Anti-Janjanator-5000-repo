#requires -Version 5.1
param([string]$ModulePath)
. $ModulePath

# No live windows, processes, or connection actions are used in these tests.
function Reset-Fixture {
    $script:status = 'Protected'
    $script:controls = @('ConnectionCardDisconnectButton')
    $script:invocations = @()
    $script:offscreen = $false
    $script:statusOffscreen = $false
    $script:hasStatus = $true
    $script:enabled = $true
    $script:buttonType = [Windows.Automation.ControlType]::Button
    $script:staleReads = 0
    $script:statusReads = 0
    $script:sleeps = 0
    $script:transitions = @()
    $script:delayDisconnect = $false
}
function Get-ProtonUiWindow { [pscustomobject]@{ Fixture=$true } }
function Find-ProtonUiControl {
    param([object]$Window, [string]$AutomationId)
    if ($script:staleReads -gt 0) {
        $script:staleReads--
        throw (New-Object Windows.Automation.ElementNotAvailableException)
    }
    if ($AutomationId -eq 'ProtectionTitle' -and $script:hasStatus) {
        $script:statusReads++
        return [pscustomobject]@{ Current=[pscustomobject]@{ Name=$script:status; IsOffscreen=$script:statusOffscreen } }
    }
    if ($script:controls -contains $AutomationId) {
        return [pscustomobject]@{ Current=[pscustomobject]@{
            IsEnabled=$script:enabled; IsOffscreen=$script:offscreen; ControlType=$script:buttonType
        } }
    }
}
function Invoke-ProtonUiButton {
    param([string]$AutomationId)
    $script:invocations += $AutomationId
    if ($AutomationId -in @('ConnectionCardDisconnectButton','ConnectionCardCancelButton')) {
        $script:status = 'Unprotected'
        if ($script:delayDisconnect) { $script:controls = @() }
        else { $script:controls = @('ConnectionCardConnectButton') }
    } else { throw 'Unexpected connection action.' }
}
function Start-Sleep {
    param([int]$Milliseconds)
    $script:sleeps++
    if ($script:sleeps -gt 30) { throw 'Fixture did not settle within 30 polls.' }
    if ($script:transitions.Count -gt 0) {
        $script:controls = @($script:transitions[0].Controls)
        $script:transitions = @($script:transitions | Select-Object -Skip 1)
    }
}
function Check([bool]$Condition, [string]$Message) { if (-not $Condition) { throw $Message } }
function Check-Unknown {
    Check ((Get-ProtonUiState) -eq 'Unknown') 'An ambiguous, disabled, hidden, or signed-out state was accepted.'
}
function Check-Timeout([string]$Expected) {
    $message = ''
    try { Wait-ProtonUiState -Expected $Expected -TimeoutSeconds 0 } catch { $message = $_.Exception.Message }
    Check ($message -like 'Could not verify Proton connection state*') 'Unverified state did not time out with actionable feedback.'
    Check ($script:invocations.Count -eq 0) 'A failed state check invoked a connection action.'
}

Reset-Fixture
Check ((Get-ProtonUiState) -eq 'Connected') 'Connected state was not recognized.'
Disconnect-ProtonUi
Check ($script:invocations[-1] -eq 'ConnectionCardDisconnectButton' -and (Get-ProtonUiState) -eq 'Disconnected') 'Disconnect did not use the verified action.'
$count = $script:invocations.Count
Disconnect-ProtonUi
Check ($script:invocations.Count -eq $count) 'Already-disconnected state was invoked twice.'
$script:controls = @('ConnectionCardCancelButton')
Disconnect-ProtonUi
Check ($script:invocations[-1] -eq 'ConnectionCardCancelButton') 'Connecting state did not use Cancel.'

# Display strings are independent of state: localized text, Advanced Kill Switch,
# and a lagging title must all defer to the one visible connection action.
foreach ($label in @('Protegido', 'Internet blocked', 'Connecting...', '')) {
    Reset-Fixture
    $script:status = $label
    Check ((Get-ProtonUiState) -eq 'Connected') 'Display text incorrectly overrode Disconnect.'
    $script:controls = @('ConnectionCardConnectButton')
    Disconnect-ProtonUi
    Check ($script:invocations.Count -eq 0) 'An already-disconnected client was invoked because of its title.'
}

Reset-Fixture
$script:controls = @()
Check-Unknown
Check-Timeout 'Disconnected'
Reset-Fixture
$script:controls = @('ConnectionCardConnectButton','ConnectionCardDisconnectButton')
Check-Unknown
$script:enabled = $false
Check-Unknown
Reset-Fixture
$script:enabled = $false
Check-Unknown
Reset-Fixture
$script:offscreen = $true
Check-Unknown
Reset-Fixture
$script:statusOffscreen = $true
Check-Unknown
Reset-Fixture
$script:hasStatus = $false
Check-Unknown
Reset-Fixture
$script:buttonType = [Windows.Automation.ControlType]::Text
Check-Unknown
Reset-Fixture
Check-Timeout 'Disconnected'

# A tray-hidden window can appear before the connection card loads.
Reset-Fixture
$script:controls = @()
$script:transitions = @([pscustomobject]@{ Controls=@('ConnectionCardDisconnectButton') })
Disconnect-ProtonUi
Check ($script:sleeps -ge 2 -and $script:invocations.Count -eq 1) 'Initial loading was not retried before disconnection.'

Reset-Fixture
$script:staleReads = 1
Disconnect-ProtonUi
Check ($script:invocations.Count -eq 1) 'A replaced UI element prevented state reacquisition.'

# Unknown transitional snapshots must not abort acknowledgement or be treated
# as Disconnected. Require two consecutive Disconnected samples before closing.
Reset-Fixture
$script:delayDisconnect = $true
$script:transitions = @(
    [pscustomobject]@{ Controls=@('ConnectionCardConnectButton') },
    [pscustomobject]@{ Controls=@() },
    [pscustomobject]@{ Controls=@('ConnectionCardConnectButton') }
)
Disconnect-ProtonUi
Check ($script:sleeps -eq 4) 'Disconnection did not wait for two consecutive verified samples.'
Write-Output 'PASS: UI states use unique visible enabled buttons; localized/Kill Switch text, loading and stale elements are supported; ambiguous/unverified states remain blocked; disconnection requires stable acknowledgement.'
