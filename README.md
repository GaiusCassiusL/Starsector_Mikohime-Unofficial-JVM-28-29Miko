# Starsector Mikohime Unofficial JVM 28+29

This Windows x64 JDK identifies itself as `28-ea+29-mikohime-agent-verification`. The [complete source](src29) already includes [the Miko patch](miko29.patch).

## Rebuild on Windows x64

Use Git for Windows and PowerShell 7.2 or newer. Choose a short path without spaces. From PowerShell run

```powershell
git clone https://github.com/GaiusCassiusL/Starsector_Mikohime-Unofficial-JVM-28-29Miko.git D:\miko
cd D:\miko
./rebuild29.ps1 -Jobs 8 -InstallBuildTools
```

The optional `-InstallBuildTools` switch permits a system-wide installation of Visual Studio 2022 C++ x64 Build Tools and the Windows 11 SDK 26100 if missing. Windows may prompt for administrator consent. Omit the switch on a prepared machine. Adjust the job count to fit available memory.

The script downloads the boot JDK, jtreg and MSYS2 packages, verifies SHA-256 digests, builds the release image, packages it, verifies the extracted files and runs the regression test. Output files are `jdk-28+29Miko.zip` and `jdk-28+29Miko.zip.sha256`. Before packaging again, move the previous ZIP and the `stage29` and `check29` directories aside.

## Build inputs

- [Adoptium d71c8fa28fd02080670639b0b2b84308d9bb8c69](https://github.com/adoptium/jdk/commit/d71c8fa28fd02080670639b0b2b84308d9bb8c69) merges OpenJDK 28+29 into release_jdk28.
- The [original Miko +13 project](https://github.com/GaiusCassiusL/Starsector_Mikohime-Unofficial-JVM/tree/03f451a21ad085fcc161372613b830c8a7d12666) supplies the verification policy and regression test. Three HotSpot files and one test differ from upstream. [Revision metadata](src29/.src-rev) preserves the original source identifier.
- [Pinned downloads](dependencies.json) cover Temurin 28+29, the jtreg 8.3+1 archive, MSYS2 base and packages, and the Visual Studio installer. Microsoft supplies the compiler and SDK components separately. Their installed versions and archive timestamps can vary. This procedure does not guarantee a byte-identical ZIP.
- [Windows CI](.github/workflows/windows.yml) runs on main pushes, pull requests and manual dispatch. It builds the ZIP and tests the extracted JDK. No release is published by this workflow.

## Individual steps

Run `./setup29.ps1` in PowerShell to prepare dependencies. For a manual build, use the MSYS2 MSYS shell from the checkout root and run `JOBS=8 bash build29.sh`. The default boot JDK directory is `jdk-28+29/`. For a manual override set BOOT_JDK to the absolute MSYS path to JDK 27 or 28. Run `bash build29.sh resume` to resume an already configured build. See `config.log` and `build29.log` for diagnostics.

From PowerShell, `./verify29.ps1` tests the image under `src29/build/miko/images/jdk`. The command `./package29.ps1` creates the ZIP and verifies the extracted JDK. Tests cover source metadata, JVM option locking, nine HotSpot scenarios and javac startup. They do not cover Starsector gameplay.

## Runtime option

```text
-XX:+UnlockDiagnosticVMOptions -XX:+AllowUnverifiedAgentClasses
```

The option defaults to off. It skips semantic bytecode verification for agent transformations, retransformation and redefinition. Structural checks remain enabled. Use only with trusted agents and mods.

## Licensing and release materials

See the [OpenJDK license](src29/LICENSE), [additional license information](src29/ADDITIONAL_LICENSE_INFO), [assembly exception](src29/ASSEMBLY_EXCEPTION), [third-party notices](THIRD_PARTY_NOTICES.md) and individual file notices. The [MIT license](LICENSE.build-tools) covers original project documentation and build materials. See [source distribution instructions](SOURCE-DISTRIBUTION.md) and [draft release notes](RELEASE.md).
