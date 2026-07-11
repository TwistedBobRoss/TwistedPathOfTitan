# RCON and Logging

This blueprint keeps Captain Gecko's Docker image unchanged and lets GameServerApp surface the game's native log folder.

## Native Game Logs

The blueprint registers this folder as a GSA log source:

```text
\serverfiles\PathOfTitans\Saved\Logs
```

Path of Titans/Unreal log files created in that folder should appear separately from the Docker container log on the GSA Logs page.

The Docker container log still remains useful for image startup, update/install output, and early failures before the game process starts.

## GSA RCON Wiring

The relevant Alderon hosting docs are:

- Source Query: `https://hosting.pathoftitans.wiki/setup/source-query`
- Source RCON: `https://hosting.pathoftitans.wiki/setup/source-rcon`

The blueprint declares an RCON Docker port:

```json
"rcon": {
  "port": "37015",
  "multiplier": "1"
}
```

Captain Gecko's `EXTRA_ARGS` is intentionally kept minimal:

```text
-log {config_parameter id="additional_launch_params"}
```

The editable `additional_launch_params` value must stay blank unless you are adding unrelated literal startup flags. Do not put query/RCON placeholders in that field; otherwise they can be appended literally by the image.

The query port, RCON port, bind IPs, and RCON password are written to `Game.ini`, not passed as launch arguments. Alderon's documentation supports `[SourceQuery]` and `[SourceRCON]` config sections, and this avoids unresolved `{gameserver...}` placeholders appearing in the container startup command.

The generated `Game.ini` also includes:

```ini
[SourceQuery]
bEnabled=true
Port={gameserver.query_port}
IP="0.0.0.0"

[SourceRCON]
bEnabled=true
bLogging=false
Password="{gameserver.rcon_password}"
Port={gameserver.rcon_port}
IP="0.0.0.0"
MaxFailedAttempts=5
Timeout=60
PageTimeout=5
MaxConnectionsPerIP=50
```

RCON command logging and advanced RCON connection limits are fixed by the blueprint so normal hosts do not have to tune fragile remote-access settings. `MaxConnectionsPerIP` is set to `50` for GSA compatibility.

The RCON password used by GSA must be at least 8 characters long. Alderon recommends 16 or more characters and notes that `"`, `'`, `` ` ``, `=`, and `|` are not allowed in the password.

## GSA Monitoring

The blueprint uses RCON monitoring:

```json
"monitoring": {
  "type": "rcon",
  "recovery_mode": true
}
```

GameServerApp's blueprint docs describe RCON monitoring as checking whether the command connection is working. This is preferred for Path of Titans because the query port can still respond while the server itself is hung.

## GSA Commands

The blueprint uses:

```json
"command_control": {
  "type": "rcon_1",
  "commands": {
    "save": "Save",
    "broadcast": "Announce {message}",
    "quit": "ProfileServer Stop"
  }
}
```

Suggested acceptance tests:

- Send a GSA broadcast and confirm it appears in-game.
- Run save from GSA and check the command succeeds.
- Stop from GSA and confirm the container exits cleanly.
- Confirm RCON monitoring reports healthy after the server finishes loading.

## Whitelist Management

The blueprint does not manage `whitelist.txt` as a config-template file. GSA can add and remove whitelist entries through RCON, and keeping `whitelist.txt` in the template can reset those entries on reboot.

Keep `bEnforceWhitelist` enabled only when you want the server to enforce the whitelist, then manage members through GSA/RCON.

## Known Limit

This blueprint does not create a separate process-capture log because it does not replace Captain Gecko's image. If Captain Gecko's image only exposes stdout and does not leave native log files in `Saved\Logs`, the next step is to test Captain Gecko image-supported startup arguments while keeping this blueprint Captain-Gecko-based.
