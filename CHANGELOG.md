# Changelog

## Unreleased

- Returned the blueprint to the custom game type for Captain Gecko compatibility while using GSA's native server map value through `{gameserver.map}`.
- Removed the custom `map` config-template parameter so map selection is controlled from the GSA game server dashboard.
- Changed GSA monitoring from Source Query to RCON with recovery enabled.
- Removed template-managed `whitelist.txt` so GSA/RCON whitelist changes are not reset on reboot.
- Fixed RCON guardrails in the blueprint: command logging disabled, failed attempts/timeouts fixed, and `MaxConnectionsPerIP` set to `50`.
- Removed advanced RCON tuning and allowlist fields from the host-facing config template.
- Added Alderon auth-token documentation links to the blueprint parameter description and setup docs.
- Moved query/RCON port injection out of Captain Gecko `EXTRA_ARGS` and into the generated `[SourceQuery]` / `[SourceRCON]` `Game.ini` sections to prevent unresolved `{gameserver...}` placeholders in startup logs.
- Activated the two `ServerAdmins=` template lines so the admin AGID fields actually grant permanent admin status after `Game.ini` is regenerated and the server restarts.
- Renamed the editable startup argument field to `additional_launch_params` so old saved `launch_params` values cannot append unresolved query/RCON placeholders after the resolved GSA ports.
- Fixed the `MaxCompleteQuestsInLocation` config parameter reference after remote edits.
- Documented Path of Titans MOTD and Rules formatting: no Markdown/HTML, one Alderon tag at a time, close with `</>`.
- Restored Marketplace-first install guidance in the README and import guide.
- Added GSA config-template sections so Path of Titans settings appear in organized tabs.
- Expanded the Chat & Webhooks section to include Alderon's documented Path of Titans webhook event keys and setup guidance.

## 0.3.1

- Normalized config parameter IDs to use only letters and underscores for GameServerApp editor compatibility.

## 0.3.0

- Added README RCON command and settings reference tables.
- Expanded Game.ini coverage with granular config template parameters for common host-facing settings.
- Organized GSA config template parameter names with numbered category prefixes for easier browsing.
- Updated import, RCON/logging, and marketplace notes for the categorized settings model.

## 0.2.1

- Set GSA monitoring to Source Query so server health follows the game query port.
- Kept GSA command/control on `rcon_1`.
- Aligned launch arguments with Alderon's documented `-QueryPort`, `-QueryIP`, `-RconPort`, and `-RconIP` overrides.
- Kept the RCON password in `Game.ini` under `[SourceRCON]` and documented Alderon's password requirements.

## 0.2.0

- Restored the project to use Captain Gecko's `captaingecko/pot-server:windows` image directly.
- Removed custom Docker image and launcher requirements from the project direction.
- Registered `\serverfiles\PathOfTitans\Saved\Logs` as a GSA `logs` directory for native game logs.
- Kept GSA RCON command/control through `rcon_1`.
- Passed GSA query/RCON values through Captain Gecko's `EXTRA_ARGS`.
- Updated docs to describe the blueprint-first Captain Gecko image approach.

## 0.1.0

- Added initial GameServerApp custom Docker blueprint and docs.



