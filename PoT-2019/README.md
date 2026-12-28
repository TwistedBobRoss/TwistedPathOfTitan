# PoT 2019

**Development candidate — source and blueprint ready; Windows container build and game integration not yet validated.** This separate project adapts Captain Gecko's Windows Path of Titans image for Windows Server 2019, 2022 and 2025. The existing Marketplace blueprint remains unchanged.

## Source provenance

Captain Gecko's published image uses Windows Server 2022 (build 20348); Windows Server 2019 requires a compatible base (17763). The original image was inspected directly and the two startup scripts were recovered from its pinned Docker registry layers without running the image. They have been adapted with the author's permission.

- Original image: `captaingecko/pot-server@sha256:81caab743c73b3fa0af62aad20832ecef3741971ae24bb0e1b89a50002cfa76e`
- Original Start.ps1 SHA-256: `e0155416f92cc7f8e1b61b60c5c76ac0d4a2cf75834d21abb711a0b632967ec9`
- Original Start.bat SHA-256: `8179725aa48a3677438fe62c17c584a05b90d192a27c327e71c18066e23b0d3f`

The upstream extraction helper is retained for comparison. It stores reference copies in an ignored upstream-reference directory. The adapted startup files validate required variables, fail on update errors, propagate the game's exit code, and inherit the Alderon token for game launch without passing it on the game command line. They preserve the serverfiles mount, RCON/query configuration and GSA user settings. No game files or server credentials are included.

## Build a local image

Run from this directory on a Windows Server host that matches the intended container OS and has a functioning Windows Docker engine:

```powershell
.\Build-PoTImage.ps1 -Version 2019
```

Use `-Version 2022` or `-Version 2025` on the corresponding Windows Server host. The script selects the matching Server Core LTSC base, checks the OS build, builds with process isolation and runs credential-free smoke checks. It does not launch the actual game or publish the image. Server Core is the initial candidate base; additional runtime dependencies may be required by the game.

| Target | Local candidate tag | Expected OS build |
| --- | --- | --- |
| 2019 | ghcr.io/twistedbobross/pot-2019:server-2019 | 17763 |
| 2022 | ghcr.io/twistedbobross/pot-2019:server-2022 | 20348 |
| 2025 | ghcr.io/twistedbobross/pot-2019:server-2025 | 26100 |

## Import in GameServerApp

`path-of-titans-gsa-2019.json` is a separate candidate derived from the existing repo blueprint. Only the Docker image name and tag differ, preserving the configuration contract, ports, mount points, settings and commands. It references the proposed GHCR image; that package is **not published** yet. A local image may be suitable for development depending on GSA behavior; production imports require a published and accessible registry image.

For 2022 or 2025 use the corresponding explicit tag after the image is built and validated. A dynamic OS tag may be possible, but needs to be verified with actual GSA DediConnect behavior before relying on it.

## Required validation before release

1. Build on a matching Windows Server 2019 host and confirm the image OS and credential-free smoke checks.
2. Run a fresh GSA test server using an Alderon hosting token in the configuration template (never in the image or Git). Verify that the server downloads and updates, starts on the assigned port, is visible to players and responds to queries.
3. Test RCON save, broadcast and stop, native log visibility, restart, and persistence of server/config data under the existing mount.
4. Repeat on Windows Server 2022 and 2025.
5. Publish only verified images and confirm registry package visibility and that GSA can pull them. Update the Marketplace separately after validation.

Microsoft and Alderon references:

- [Container OS version compatibility](https://learn.microsoft.com/en-us/virtualization/windowscontainers/deploy-containers/version-compatibility)
- [Alderon server setup](https://hosting.pathoftitans.wiki/setup/server-setup)
- [Alderon authentication token](https://hosting.pathoftitans.wiki/setup/auth-token)
- [GSA blueprint documentation](https://docs.gameserverapp.com/dashboard/blueprints/create_and_manage_blueprints/)

Credit to Captain Gecko for the original image and startup scripts. This community project is not an official Alderon Games release.
