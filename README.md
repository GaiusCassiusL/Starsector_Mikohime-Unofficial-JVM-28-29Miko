# Starsector Mikohime Unofficial JVM 28+29

This Windows x64 JDK builds as `28-ea+29-mikohime-agent-verification`. The full [source tree](src29) includes the Miko changes. Do not apply the [patch](miko29.patch) a second time.

## Source provenance

- [Adoptium JDK d71c8fa28fd02080670639b0b2b84308d9bb8c69](https://github.com/adoptium/jdk/commit/d71c8fa28fd02080670639b0b2b84308d9bb8c69), the merge of OpenJDK 28+29 into release_jdk28
- [Original Miko +13 project](https://github.com/GaiusCassiusL/Starsector_Mikohime-Unofficial-JVM/tree/03f451a21ad085fcc161372613b830c8a7d12666)
- Three HotSpot files and the CFLH verifier regression test differ from upstream. The patch adjusts the surrounding context in globals.hpp for +29.

## Build on Windows x64

Install Visual Studio 2022 Build Tools with MSVC x64 and the Windows 11 SDK, plus MSYS2 with autoconf, make, diffutils, zip, unzip and tar. Use a short checkout path without spaces. Extract the stock Temurin +29 Windows x64 JDK to `jdk-28+29/` beside `src29/`, or set BOOT_JDK to an absolute MSYS path. From the repository root in the MSYS shell run

```bash
JOBS=20 bash build29.sh
```

Adjust JOBS for available memory. The build writes config.log, build29.log and the image in `src29/build/miko/images/jdk`. Use `bash build29.sh resume` to resume after configuration.

## Test and package

Extract [jtreg 8.3+1](https://builds.shipilev.net/jtreg/jtreg-8.3%2B1.zip) so that `jtreg/lib/jtreg.jar` exists. Run these commands from the repository root in PowerShell 7 with clean staging directories.

```powershell
./verify29.ps1
./package29.ps1
```

Packaging creates `jdk-28+29Miko.zip`, checks each extracted file against the image, and repeats verification. The original Windows build passed all nine TestVerify scenarios and the diagnostic locking check. Starsector gameplay was not tested.

## Runtime option

```text
-XX:+UnlockDiagnosticVMOptions -XX:+AllowUnverifiedAgentClasses
```

The option defaults to off. It skips semantic bytecode verification for agent transformations, retransformation and redefinition. Structural checks remain enabled. Use only with trusted agents and mods.

## Licensing

The [OpenJDK license](src29/LICENSE), [additional license information](src29/ADDITIONAL_LICENSE_INFO), [assembly exception](src29/ASSEMBLY_EXCEPTION) and individual file notices govern the JDK and derived patch. The [MIT license](LICENSE.build-tools) covers the original Miko build materials. Include corresponding source and notices when redistributing the binary.
