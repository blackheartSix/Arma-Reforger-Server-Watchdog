# ==================================================
# ARMA REFORGER PLAYER MONITOR
# Private player history + Discord notifications
# ==================================================

$LogRoot = "C:\ArmaReforgerServer\logs"
$Helper = Join-Path $PSScriptRoot "SendDiscord.ps1"
$HistoryLog = Join-Path $PSScriptRoot "ArmaPlayerHistory.log"
$MaxPlayers = 36
$GameName = "ARMA REFORGER"

# Track connected players by BattlEye player slot
$ConnectedPlayers = @{}

# Hold authenticated Arma identity UUIDs until the BattlEye connect event arrives
$PendingIdentities = @{}

$CurrentLog = ""
$Stream = $null
$Reader = $null
$SuppressNotifications = $true

Write-Host "=========================================="
Write-Host "       ARMA REFORGER PLAYER MONITOR"
Write-Host "=========================================="
Write-Host ""
Write-Host "Monitoring: $LogRoot"
Write-Host "Server Capacity: $MaxPlayers"
Write-Host "Private history: $HistoryLog"
Write-Host ""

function Write-PlayerHistory {
    param(
        [string]$Event,
        [string]$Name,
        [string]$PlayerSlot,
        [string]$IdentityUUID = "Not available",
        [string]$ConnectionInfo = "Not available"
    )

    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Entry = "$Timestamp | $Event | Player: $Name | BattlEye Slot: $PlayerSlot | Identity UUID: $IdentityUUID | Connection: $ConnectionInfo"
    Add-Content -LiteralPath $HistoryLog -Value $Entry -Encoding UTF8
}

function Send-PlayerNotice {
    param(
        [string]$Title,
        [string]$Message,
        [string]$Color
    )

    try {
        & $Helper -Title $Title -Message $Message -Color $Color
    }
    catch {
        Write-Host "Discord notification failed: $_"
    }
}

while ($true) {

    # FIND NEWEST ARMA LOG DIRECTORY
    $LatestDir = Get-ChildItem -Path $LogRoot -Directory -Filter "logs_*" -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending |
        Select-Object -First 1

    if ($LatestDir) {
        $NewLog = Join-Path $LatestDir.FullName "console.log"

        # DETECT NEW LOG DIRECTORY
        if ((Test-Path $NewLog) -and ($NewLog -ne $CurrentLog)) {

            if ($Reader) {
                $Reader.Dispose()
                $Stream.Dispose()
            }

            $Stream = [System.IO.File]::Open(
                $NewLog,
                [System.IO.FileMode]::Open,
                [System.IO.FileAccess]::Read,
                [System.IO.FileShare]::ReadWrite
            )

            $Reader = [System.IO.StreamReader]::new($Stream)
            $CurrentLog = $NewLog

            # Rebuild current player list without sending old Discord notices
            $ConnectedPlayers.Clear()
            $PendingIdentities.Clear()
            $SuppressNotifications = $true

            Write-Host ""
            Write-Host "Monitoring log: $NewLog"
            Write-Host "Loading player history..."
        }
    }

    if ($Reader) {
        while ($null -ne ($Line = $Reader.ReadLine())) {

            # CAPTURE AUTHENTICATED ARMA IDENTITY UUID
            if ($Line -match 'Authenticated player:.*?identityId=([0-9a-fA-F-]+)\s+name=(.+?)\s*$') {

                $IdentityUUID = $Matches[1].Trim()
                $Name = $Matches[2].Trim()

                $PendingIdentities[$Name] = $IdentityUUID
                Write-Host "IDENTITY AUTHENTICATED: $Name"
            }

            # PLAYER CONNECTED
            if ($Line -match "BattlEye Server: 'Player #(\d+) (.+?) \(([^)]+)\) connected'") {

                $PlayerSlot = $Matches[1]
                $Name = $Matches[2].Trim()
                $ConnectionInfo = $Matches[3].Trim()
                $IdentityUUID = "Not available"

                if ($PendingIdentities.ContainsKey($Name)) {
                    $IdentityUUID = $PendingIdentities[$Name]
                    $PendingIdentities.Remove($Name)
                }

                $ConnectedPlayers[$PlayerSlot] = [PSCustomObject]@{
                    Name = $Name
                    IdentityUUID = $IdentityUUID
                    ConnectionInfo = $ConnectionInfo
                }

                $PlayerCount = $ConnectedPlayers.Count

                Write-Host "PLAYER CONNECTED: $Name"
                Write-Host "Identity UUID: $IdentityUUID"
                Write-Host "Players Online: $PlayerCount/$MaxPlayers"

                # Log only newly observed live events, not historical lines
                if (-not $SuppressNotifications) {
                    Write-PlayerHistory -Event "PLAYER CONNECTED" -Name $Name -PlayerSlot $PlayerSlot -IdentityUUID $IdentityUUID -ConnectionInfo $ConnectionInfo

                    $Message = "Game: $GameName`nPlayer: $Name`nPlayers Online: $PlayerCount/$MaxPlayers"
                    Send-PlayerNotice -Title "PLAYER CONNECTED" -Message $Message -Color green
                }
            }

            # PLAYER DISCONNECTED
            if ($Line -match "BattlEye Server: 'Player #(\d+) (.+?) disconnected'") {

                $PlayerSlot = $Matches[1]
                $Name = $Matches[2].Trim()
                $IdentityUUID = "Not available"

                if ($ConnectedPlayers.ContainsKey($PlayerSlot)) {
                    $PlayerRecord = $ConnectedPlayers[$PlayerSlot]
                    $Name = $PlayerRecord.Name
                    $IdentityUUID = $PlayerRecord.IdentityUUID
                    $ConnectedPlayers.Remove($PlayerSlot)
                }

                $PlayerCount = $ConnectedPlayers.Count

                Write-Host "PLAYER DISCONNECTED: $Name"
                Write-Host "Identity UUID: $IdentityUUID"
                Write-Host "Players Online: $PlayerCount/$MaxPlayers"

                if (-not $SuppressNotifications) {
                    Write-PlayerHistory -Event "PLAYER DISCONNECTED" -Name $Name -PlayerSlot $PlayerSlot -IdentityUUID $IdentityUUID

                    $Message = "Game: $GameName`nPlayer: $Name`nPlayers Online: $PlayerCount/$MaxPlayers"
                    Send-PlayerNotice -Title "PLAYER DISCONNECTED" -Message $Message -Color yellow
                }
            }
        }

        # Initial history processed. Future events are live.
        $SuppressNotifications = $false
    }

    Start-Sleep -Milliseconds 500
}
