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

Use `-Version 2022` or `-Version 2025` on the corresponding Windows Server host. The script selects the matching full Windows LTSC base, checks the OS build, builds with process isolation and runs credential-free smoke checks. It does not launch the actual game or publish the image. The original image's uncompressed base layer digests exactly match Microsoft's full Windows Server 2022 image 10.0.20348.4773. The equivalent full Windows images are used rather than Server Core, to minimize missing Windows APIs. Additional game dependencies remain subject to runtime testing.

| Target | Local candidate tag | Expected OS build |
| --- | --- | --- |
| 2019 | ghcr.io/twistedbobross/pot-2019:server-2019 | 17763 |
| 2022 | ghcr.io/twistedbobross/pot-2019:server-2022 | 20348 |
| 2025 | ghcr.io/twistedbobross/pot-2019:server-2025 | 26100 |

### No Windows Server 2019 host?

If you have a supported newer Windows host with a Windows Docker engine and Hyper-V isolation enabled, you can try a 2019 candidate build with:

```powershell
.\Build-PoTImage.ps1 -Version 2019 -Isolation hyperv
```

This tests a 2019 container using a matching isolated kernel, but it does not replace process-isolation validation on a real Server 2019 host. GitHub retired the hosted Windows Server 2019 runner. For a real 2019 test without renting another server, install Microsoft's [180-day Windows Server 2019 evaluation](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2019) in a local VM on suitable hardware, apply Windows updates, and install a [supported Windows container runtime](https://learn.microsoft.com/en-us/virtualization/windowscontainers/quick-start/set-up-environment?tabs=dockerce). Reserve sufficient disk space for the full Windows image, the game download, and logs (100 GB recommended for a test VM); use a clean test environment.

## Import in GameServerApp

The intended release is **one blueprint for all three versions**: `path-of-titans-gsa-ltsc.json` uses GSA's documented `{dynamic-os-tag}` selector in the Docker image tag field. The corresponding registry tags are `server-2019`, `server-2022` and `server-2025`. Verify GSA resolves the tag on each target OS, including Server 2025, before activating it for production. The separate fixed-tag file remains useful for testing or as a fallback.

`path-of-titans-gsa-2019.json` is a separate candidate derived from the existing repo blueprint. Only the Docker image name and tag differ, preserving the configuration contract, ports, mount points, settings and commands. It references the proposed GHCR image; that package is **not published** yet. A local image may be suitable for development depending on GSA behavior; production imports require a published and accessible registry image.

If dynamic selection is not available or does not resolve correctly, use the fixed-tag 2019 blueprint for testing and set the tag explicitly for 2022 or 2025. No public release or image pull is claimed until validation.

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
