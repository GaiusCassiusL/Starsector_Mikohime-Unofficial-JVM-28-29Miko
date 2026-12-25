param([string]$Jdk="src29/build/miko/images/jdk")
$ErrorActionPreference="Stop"
$java=Join-Path $Jdk bin/java.exe
$release=Get-Content "$Jdk/release" -Raw
if($release -notmatch 'JAVA_RUNTIME_VERSION="28-ea\+29-mikohime-agent-verification"' -or !(Test-Path "$Jdk/legal/java.base/LICENSE")){throw "bad image"}
& $java -version
if($LASTEXITCODE){throw "startup failed"}
$locked=& $java -XX:+AllowUnverifiedAgentClasses -version 2>&1
if(!$LASTEXITCODE -or "$locked" -notmatch 'diagnostic'){throw "diagnostic locking failed: $locked"}
& $java -XX:+UnlockDiagnosticVMOptions -XX:+AllowUnverifiedAgentClasses -version
if($LASTEXITCODE){throw "unlocked start failed"}
& $java -jar jtreg/lib/jtreg.jar "-jdk:$((Resolve-Path $Jdk).Path)" -nr -verbose:summary src29/test/hotspot/jtreg/runtime/verifier/CFLH/TestVerify.java
if($LASTEXITCODE){throw "Miko regression failed"}
& "$Jdk/bin/javac.exe" -version
if($LASTEXITCODE){throw "javac failed"}
