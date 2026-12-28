# PoT 2019

**Development candidate — not yet a published or tested container.** This separate project under TwistedPathOfTitan adapts Captain Gecko's Windows Path of Titans image for Windows Server 2019 and potentially newer LTSC hosts. The existing Marketplace blueprint and its image reference are unchanged.

## Why a rebuild is required

The original `captaingecko/pot-server:windows` image uses the Windows Server 2022 kernel family (20348), while Windows Server 2019 uses 17763. Windows containers need the correct OS base for process isolation. Rebuilding against the corresponding Windows base is necessary; changing the tag on the original image is not sufficient.

The original image's public layer history shows it installs the x64 Visual C++ redistributable, downloads AlderonGamesCmd, copies two startup scripts into C:, sets the working directory to C:\Server, and launches C:\Start.ps1. The Dockerfile here is an initial reconstruction of that build layout, using Server Core LTSC 2019 as the candidate base. The original base image family was not confirmed; actual game runtime dependencies must be checked.

## Obtain the original startup scripts

With authorization from Captain Gecko, use his original Dockerfile and scripts if available. Alternatively, on a compatible Windows Docker host (preferably Server 2022) run:

```powershell
.\Get-CaptainGeckoScripts.ps1
```

The script pulls the specific image inspected on Docker Hub, creates a new stopped container, extracts only the two startup scripts and removes that temporary container. It does not start the game or touch live GSA data. If the script fails after copying one file, inspect the partial output before retrying. Review both files before building; they are deliberately ignored in Git pending review. No Alderon authentication token is needed to extract them.

## Build the candidate

From this directory on Windows Server 2019 with a compatible Windows container engine:

```powershell
docker build --isolation=process --tag pot-2019:server-2019 .
```

The image contains the official Alderon downloader, not the game server files. Do not embed credentials in the Dockerfile or image. Build using a clean test host. A Windows Server 2022 or 2025 build can subsequently use the corresponding Microsoft base with the WINDOWS_BASE build argument on a compatible host. The default Server Core base and runtime are candidate dependencies only.

## GSA integration plan

- Review the extracted startup scripts against the current blueprint environment variable contract (GUID, DATABASE, GAME_PORT, BRANCH, SERVER_NAME, MAX_PLAYERS, AG_AUTH_TOKEN, EXTRA_ARGS).
- Preserve the existing C:/serverfiles mount, WindowsServer config locations, query/RCON settings, log paths and backup folders.
- Test fresh install and update, restart and persistent data, game connections, Source Query, RCON save/broadcast/stop, log visibility, and clean shutdown on a non-production Server 2019 host.
- Publish a validated public image and a separate PoT 2019 blueprint only after verification. Assess GSA's documented dynamic OS tags on the actual target host before offering a combined blueprint for newer versions.

## References

- [Captain Gecko image layer history](https://hub.docker.com/layers/captaingecko/pot-server/windows/images/sha256-81caab743c73b3fa0af62aad20832ecef3741971ae24bb0e1b89a50002cfa76e)
- [Microsoft container compatibility](https://learn.microsoft.com/en-us/virtualization/windowscontainers/deploy-containers/version-compatibility)
- [Alderon official server setup](https://hosting.pathoftitans.wiki/setup/server-setup)
- [GameServerApp blueprint documentation](https://docs.gameserverapp.com/dashboard/blueprints/create_and_manage_blueprints/)

Credit to Captain Gecko for the original image and startup scripts. This development project is not an official Alderon Games release.
