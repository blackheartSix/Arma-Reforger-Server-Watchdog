ARMA REFORGER WATCHDOG Installation and Configuration Guide Created by
Blackheart_Six

============================================================ 
1. PACKAGE CONTENTS ============================================================

This package contains:

-   ARServerWatchdog.bat Starts, updates, and monitors the Arma Reforger
    dedicated server.

-   ArmaReforgerPlayerMonitor.ps1 Monitors the server log for player
    connections and disconnections and records player history.

-   SendDiscord.ps1 Sends watchdog and player-monitor notifications to
    Discord.

-   README.txt This installation and configuration guide.

============================================================ 
2. REQUIREMENTS
============================================================

-   A Windows computer running an Arma Reforger dedicated server.
-   SteamCMD installed on the computer.
-   Windows PowerShell.
-   A Discord server and a Discord webhook if you want notifications.

This package is intended for Arma Reforger. It does not include Ground
Branch monitoring or hardware monitoring.

============================================================ 
3. INSTALL THE FILES 
============================================================

1.  Create a folder to hold the watchdog files. For example:

    C:

2.  Copy all three script files into that folder:

    ARServerWatchdog.bat ArmaReforgerPlayerMonitor.ps1 SendDiscord.ps1

3.  Keep the three files together in the same folder. The scripts
    reference one another using their shared folder location.

The example folder above is not required. You can use another location,
provided all three files remain together.

============================================================ 
4. CONFIGURE THE WATCHDOG
============================================================

Open ARServerWatchdog.bat in a text editor such as Notepad.

Find the CONFIGURATION section near the top of the file. Change the path
values to match your own installation.

The paths currently shown in the supplied script are the paths used by
the original author. They are examples of one working installation, NOT
required or universal default locations.

Configure these values for your computer:

-   SERVER_DIR The directory where your Arma Reforger dedicated server
    is installed.

-   STEAMCMD_DIR The directory containing steamcmd.exe.

-   SERVER_EXE The server executable name. Normally:
    ArmaReforgerServer.exe

-   CONFIG The full path to your Arma Reforger server config.json file.

-   ADDON_DIR The directory used for downloaded or installed server
    addons.

-   PROFILE The directory used for the server profile.

Do not change paths simply to match the examples in this guide. Use the
actual paths on your own computer.

The supplied watchdog uses Steam App ID 1874900 and SteamCMD anonymous
login to update/validate the dedicated server.

Review the server startup arguments in the batch file. If your server
setup requires different arguments, adjust them carefully for your
installation.

============================================================ 
5. CONFIGURE THE PLAYER MONITOR
============================================================

Open ArmaReforgerPlayerMonitor.ps1 in a text editor.

Find the log directory setting near the top:

$LogRoot = “C:”

Change this value to the logs directory used by your server.

For example, if your server is installed in a different location, the
logs path will need to be updated accordingly.

The monitor also has a player limit setting:

$MaxPlayers = 36

Change 36 to the maximum player count configured for your server.

The monitor reads the server’s console.log from the newest logs_*
directory. Make sure the configured log path points to the directory
containing those log folders.

============================================================ 
6. CONFIGURE DISCORD NOTIFICATIONS
============================================================

Discord notifications are optional.

Each server administrator must create their own Discord webhook. Do not
use or share another person’s webhook URL.

The scripts read the webhook from a Windows user environment variable
named:

DISCORD_WEBHOOK_URL

To set the variable:

1.  Open Windows PowerShell under the same Windows account that will run
    the watchdog.

2.  Paste the following commands:

    $Webhook = Read-Host “Paste your Discord webhook URL”
    [Environment]::SetEnvironmentVariable(“DISCORD_WEBHOOK_URL”,
    $Webhook, “User”) Remove-Variable Webhook

3.  Paste your own Discord webhook URL when prompted.

4.  Close and reopen any command windows or applications that were
    already running before setting the variable.

Run the watchdog under the same Windows user account where the
environment variable was created.

Keep your webhook URL private. Anyone with access to it may be able to
post messages to the associated Discord channel.

If you do not configure a webhook, Discord notifications will not work.
The watchdog and player monitor can still be used without Discord
notifications.

============================================================ 
7. START THE WATCHDOG
============================================================

Double-click:

ARServerWatchdog.bat

The watchdog will:

-   Start the player monitor.
-   Check for and install server updates using SteamCMD.
-   Start the Arma Reforger dedicated server.
-   Monitor the server process.
-   Attempt recovery if the server stops unexpectedly.
-   Send Discord notifications when a webhook is configured.

Do not start multiple copies of the player monitor manually. The
watchdog starts the monitor for you.

============================================================ 
8. LOG FILES 
============================================================

The watchdog writes its log to:

ArmaWatchdog.log

This file is created in the same folder as the watchdog batch file.

The player monitor writes player history to:

ArmaPlayerHistory.log

This file is also created in the same folder as the scripts.

The player history file may contain player names, BattlEye slot numbers,
connection information, and Arma identity UUIDs. Treat this file as
private server-administration data. Do not include your live history
logs when sharing the watchdog package.

============================================================ 
9. TROUBLESHOOTING
============================================================

WATCHDOG CANNOT FIND THE SERVER: - Check SERVER_DIR and SERVER_EXE in
ARServerWatchdog.bat. - Confirm the server executable exists at the
configured location.

STEAMCMD UPDATE FAILS: - Check STEAMCMD_DIR. - Confirm steamcmd.exe
exists in that directory. - Confirm the server computer has internet
access.

PLAYER MONITOR DOES NOT DETECT PLAYERS: - Check $LogRoot in
ArmaReforgerPlayerMonitor.ps1. - Confirm that the path points to your
server’s logs directory. - Confirm that the server is writing
console.log files.

DISCORD NOTIFICATIONS FAIL: - Confirm that DISCORD_WEBHOOK_URL is set
for the Windows user running the watchdog. - Confirm that the webhook
URL is valid. - Restart the watchdog after setting or changing the
variable.

============================================================ 
10. IMPORTANT NOTES
============================================================

-   The supplied paths are from the original author’s computer. They
    must be changed to match your own installation.
-   Keep the three script files together in one folder.
-   Do not share your Discord webhook URL.
-   Do not publish live server logs, player history, or private
    configuration files.
-   Test the watchdog in your own server environment before relying on
    it for unattended operation.

Created by Blackheart_Six with assistance from ChatGPT AI.
