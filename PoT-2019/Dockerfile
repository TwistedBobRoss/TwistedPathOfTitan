# PoT 2019 -- Windows LTSC container; startup scripts adapted from Captain Gecko.
# The original Captain Gecko image uses Windows Server 2022.
# Supply an OS-matched full Windows base for other LTSC builds.
ARG WINDOWS_BASE=mcr.microsoft.com/windows:ltsc2019
FROM ${WINDOWS_BASE}

LABEL org.opencontainers.image.source="https://github.com/TwistedBobRoss/TwistedPathOfTitan" org.opencontainers.image.title="PoT 2019" org.opencontainers.image.description="Path of Titans Windows LTSC compatibility build for GameServerApp"

SHELL ["powershell.exe", "-NoLogo", "-NoProfile", "-NonInteractive", "-Command"]
RUN $ErrorActionPreference = 'Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $installer = 'C:/vc_redist.x64.exe'; Invoke-WebRequest -UseBasicParsing -Uri 'https://aka.ms/vs/17/release/vc_redist.x64.exe' -OutFile $installer; $process = Start-Process -FilePath $installer -ArgumentList '/install','/quiet','/norestart' -Wait -PassThru; if ($process.ExitCode -notin @(0, 3010)) { throw ('Visual C++ runtime installation failed: ' + $process.ExitCode) }; Remove-Item -LiteralPath $installer -Force
RUN $ErrorActionPreference = 'Stop'; [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri 'https://launcher-cdn.alderongames.com/AlderonGamesCmd-Win64.exe' -OutFile 'C:/AlderonGamesCmd-Win64.exe'

COPY Start.ps1 C:/Start.ps1
COPY Start.bat C:/Start.bat

WORKDIR C:/Server
ENTRYPOINT ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "C:/Start.ps1"]
