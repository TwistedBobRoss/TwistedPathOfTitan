# Troubleshooting

## GSA Only Shows the Container Log

Confirm the imported blueprint has:

```json
"Logs": {
  "path": "\\serverfiles\\PathOfTitans\\Saved\\Logs",
  "create": true,
  "type": "logs"
}
```

Then restart the server and check whether Path of Titans creates native log files under:

```text
\serverfiles\PathOfTitans\Saved\Logs
```

If no files appear there, Captain Gecko's image may only be exposing live stdout for the current launch path. That would be a live-test finding, not something to solve by replacing the image preemptively.

## RCON Does Not Connect

Check these items:

- The GSA server has an admin/RCON password set.
- The RCON password is at least 8 characters long and does not contain `"`, `'`, `` ` ``, `=`, or `|`.
- The generated `Game.ini` has `[SourceRCON]` with `bEnabled=true`.
- The generated `Game.ini` has `[SourceRCON]` with `Password="{gameserver.rcon_password}"`.
- The generated `Game.ini` has `[SourceRCON]` with `Port={gameserver.rcon_port}`.
- The generated `Game.ini` has `[SourceRCON]` with `IP="0.0.0.0"`.
- The server was restarted after changing RCON settings.
- The GSA command/control type is still `rcon_1`.
- The GSA monitoring type is `rcon`.
- The RCON port is not blocked by host firewall rules.

Do not add `-RconPort={gameserver.rcon_port}` to `additional_launch_params`. The blueprint writes the RCON port into `Game.ini`.

## Monitoring Shows Offline While Container Is Running

This blueprint uses RCON monitoring with recovery enabled. Check these items:

- The generated `Game.ini` has `[SourceRCON]` with `bEnabled=true`.
- The RCON password in GSA matches the generated `Game.ini`.
- The RCON port is reachable.
- The server has fully finished first boot; RCON monitoring will not report healthy until the game has loaded far enough for RCON to answer.

Source Query is still enabled in `Game.ini` for server browser/query compatibility, but GSA health monitoring should use RCON because query can answer while the server is otherwise hung.

## Server Registration Waits For Map Load

If the log repeats `Server Registration - Waiting for map load`, check the map value first:

- For official maps, set the map on the GSA game server dashboard.
- The generated `Game.ini` should contain `ServerMap={gameserver.map}`.
- Do not enter display labels like `Island / Island`; the game needs the literal map value.
- For custom maps, use GSA's Custom map option when available. If your GSA version does not expose that value, replace `ServerMap={gameserver.map}` directly in `Game.ini` with the custom map value.

## Server Starts Then Stops

Review:

- Docker container log.
- Native logs in `\serverfiles\PathOfTitans\Saved\Logs`, if present.
- Recent changes to `Game.ini`, `GameUserSettings.ini`, and `additional_launch_params`.

If the process exits immediately after a config change, clear only the setting you changed first. Avoid wiping `Saved` unless you intentionally want to remove server data.

## First Boot Takes a Long Time

This can be normal when the Captain Gecko image downloads or updates Path of Titans server files. Watch the Docker container log during the first boot.
