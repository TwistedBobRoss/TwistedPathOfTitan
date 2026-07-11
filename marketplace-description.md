Twisted Path of Titans is a GameServerApp blueprint for hosting Path of Titans community servers with Captain Gecko's Windows Docker image.

Built by TwistedBobRoss, this blueprint gives server owners a clean starting point for running Path of Titans through GameServerApp with editable configuration files, persistent server data, GSA-visible native game logs, and GSA RCON command/control wiring.

Included:

- Windows Docker setup using `captaingecko/pot-server:windows`
- Game, raw, query, and RCON port mappings
- Editable Path of Titans `Game.ini` and `GameUserSettings.ini`
- MOTD, rules, and commands file entries
- Category-grouped GSA settings for required setup, identity, access, time, groups, growth, survival, caves/nesting, world systems, webhooks, and advanced lists
- Native GSA map injection through `{gameserver.map}`
- GSA log source for `\serverfiles\PathOfTitans\Saved\Logs`
- Source Query and Source RCON configuration
- RCON based GSA monitoring with recovery enabled
- GSA command/control using save, broadcast, and graceful stop commands
- Fixed RCON guardrails to reduce noisy idle logs and avoid fragile host-facing remote-access tuning

Recommended first steps:

1. Enter your Alderon auth token.
2. Choose the map on the GSA server dashboard, using Custom map for modded map names.
3. Start once and let RCON monitoring report healthy after the server finishes loading.
4. Check the GSA Logs page for native Path of Titans logs.
5. Test GSA RCON save, broadcast, and stop.
6. Use GSA/RCON to manage whitelist entries when whitelist enforcement is enabled.
7. Use GSA tasks for routine scheduled restarts.

This is a community blueprint and is not an official Alderon Games or Captain Gecko project.

The Docker image used by this blueprint is maintained by Captain Gecko and is included here with permission. Full credit to Captain Gecko for the Windows Path of Titans Docker image that makes this setup possible.

Author: TwistedBobRoss
