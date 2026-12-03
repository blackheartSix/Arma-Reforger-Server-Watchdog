# Arma Reforger Watchdog

**Windows watchdog and player monitoring for Arma Reforger dedicated servers**

Created by **Blackheart_Six** with assistance from ChatGPT

---

## 1. Overview

The Arma Reforger Watchdog is a Windows-based utility designed to start, update, and monitor an Arma Reforger dedicated server.

It also monitors player connections and disconnections, records player history, and can send server and player notifications to Discord.

This package is intended for Arma Reforger. It does not include Ground Branch monitoring or hardware monitoring.

## 2. Package Contents

This package contains three script files:

| File                            | Description                                                               |
| ------------------------------- | ------------------------------------------------------------------------- |
| `ARServerWatchdog.bat`          | Starts, updates, and monitors the Arma Reforger dedicated server          |
| `ArmaReforgerPlayerMonitor.ps1` | Monitors player connections and disconnections and records player history |
| `SendDiscord.ps1`               | Sends watchdog and player-monitor notifications to Discord                |

## 3. Requirements

- A Windows computer running an Arma Reforger dedicated server
- SteamCMD installed on the computer
- Windows PowerShell
- A Discord server and Discord webhook (optional)

## 4. Installation

1. Create a folder to hold the watchdog files. For example:

   `C:\ServerWatchDogs`

2. Copy all three script files into that folder.

3. Keep all three files together in the same folder. The scripts reference one another using their shared folder location.

**Important:** The folder shown above is an example, not a required installation location. You can use another location as long as all three files remain together.

## 5. Configure the Watchdog

Open `ARServerWatchdog.bat` in a text editor such as Notepad.

Find the **CONFIGURATION** section near the top of the file. Change the path values to match your own installation.

The paths included in the supplied script are the paths used by the original author. They are examples of one working installation, not required or universal default locations.

Configure these values for your computer:

| Setting        | Description                                                      |
| -------------- | ---------------------------------------------------------------- |
| `SERVER_DIR`   | Directory where your Arma Reforger dedicated server is installed |
| `STEAMCMD_DIR` | Directory containing `steamcmd.exe`                              |
| `SERVER_EXE`   | Server executable name, normally `ArmaReforgerServer.exe`        |
| `CONFIG`       | Full path to your server `config.json` file                      |
| `ADDON_DIR`    | Directory used for downloaded or installed server addons         |
| `PROFILE`      | Directory used for the server profile                            |

Do not change paths simply to match examples in this guide. Use the actual paths on your own computer.

The supplied watchdog uses:

- **Steam App ID:** `1874900`
- **SteamCMD login:** Anonymous

SteamCMD is used to update and validate the dedicated server.

Review the server startup arguments in the batch file. If your server setup requires different arguments, adjust them carefully for your installation.

## 6. Configure the Player Monitor

Open `ArmaReforgerPlayerMonitor.ps1` in a text editor.

Find the log directory setting near the top of the file:

```powershell
$LogRoot = "C:\ArmaReforgerServer\logs"
```

Change this value to the logs directory used by your server.

For example, if your server is installed in a different location, the logs path will need to be updated accordingly.

The monitor also has a player limit setting:

```powershell
$MaxPlayers = 36
```

Change `36` to the maximum player count configured for your server.

The monitor reads the server's `console.log` from the newest `logs_*` directory. Make sure the configured log path points to the directory containing those log folders.

## 7. Configure Discord Notifications

Discord notifications are optional.

Each server administrator must create their own Discord webhook. Do not use or share another person's webhook URL.

The scripts read the webhook from a Windows user environment variable named:

`DISCORD_WEBHOOK_URL`

To set the variable:

1. Open Windows PowerShell under the same Windows account that will run the watchdog.
2. Paste the following commands:

```powershell
$Webhook = Read-Host "Paste your Discord webhook URL"
[Environment]::SetEnvironmentVariable("DISCORD_WEBHOOK_URL", $Webhook, "User")
Remove-Variable Webhook
```

3. Paste your own Discord webhook URL when prompted.
4. Close and reopen any command windows or applications that were already running before setting the variable.

Run the watchdog under the same Windows user account where the environment variable was created.

**Keep your webhook URL private.** Anyone with access to it may be able to post messages to the associated Discord channel.

If you do not configure a webhook, Discord notifications will not work. The watchdog and player monitor can still be used without Discord notifications.

## 8. Starting the Watchdog

Double-click:

`ARServerWatchdog.bat`

The watchdog will:

- Start the player monitor.
- Check for and install server updates using SteamCMD.
- Start the Arma Reforger dedicated server.
- Monitor the server process.
- Attempt recovery if the server stops unexpectedly.
- Send Discord notifications when a webhook is configured.

Do not start multiple copies of the player monitor manually. The watchdog starts the monitor for you.

## 9. Log Files and Player History

The watchdog creates:

`ArmaWatchdog.log`

This file is created in the same folder as the watchdog batch file.

The player monitor creates:

`ArmaPlayerHistory.log`

This file is also created in the same folder as the scripts.

**IMPORTANT — KEEP PLAYER HISTORY PRIVATE**

The player history file may contain:

- Player names
- BattlEye slot numbers
- Connection information
- Arma identity UUIDs

Treat this file as private server-administration data.

**Never include live player history logs when sharing or publishing the watchdog package.** Do not upload player history or private server logs to a public GitHub repository.

## 10. Troubleshooting

**Watchdog cannot find the server**

- Check `SERVER_DIR` and `SERVER_EXE` in `ARServerWatchdog.bat`.
- Confirm the server executable exists at the configured location.

**SteamCMD update fails**

- Check `STEAMCMD_DIR`.
- Confirm `steamcmd.exe` exists in that directory.
- Confirm the server computer has internet access.

**Player monitor does not detect players**

- Check `$LogRoot` in `ArmaReforgerPlayerMonitor.ps1`.
- Confirm the path points to your server's logs directory.
- Confirm the server is writing `console.log` files.

**Discord notifications fail**

- Confirm `DISCORD_WEBHOOK_URL` is set for the Windows user running the watchdog.
- Confirm the webhook URL is valid.
- Restart the watchdog after setting or changing the variable.

## 11. Important Notes

- The supplied paths are from the original author's computer. They must be changed to match your own installation.
- Keep the three script files together in one folder.
- Do not share your Discord webhook URL.
- Do not publish live server logs, player history, or private configuration files.
- Test the watchdog in your own server environment before relying on it for unattended operation.

---

**Created by Blackheart_Six**
