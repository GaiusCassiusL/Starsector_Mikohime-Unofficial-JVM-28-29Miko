$ErrorActionPreference="Stop"
$name="jdk-28+29Miko"
$jdk="src29/build/miko/images/jdk"
if(!(Test-Path "$jdk/bin/server/jvm.dll")){throw "Missing HotSpot"}
New-Item -ItemType Directory -Path stage29,check29 | Out-Null
Copy-Item -Recurse -LiteralPath $jdk -Destination "stage29/$name"
[IO.Compression.ZipFile]::CreateFromDirectory("$PWD/stage29/$name","$PWD/$name.zip",[IO.Compression.CompressionLevel]::Optimal,$true)
[IO.Compression.ZipFile]::ExtractToDirectory("$PWD/$name.zip","$PWD/check29")
$files=Get-ChildItem $jdk -Recurse -File
foreach($file in $files){
  $rel=[IO.Path]::GetRelativePath((Resolve-Path $jdk).Path,$file.FullName)
  if((Get-FileHash -LiteralPath $file.FullName).Hash -ne (Get-FileHash -LiteralPath "check29/$name/$rel").Hash){throw "Mismatch $rel"}
}
"Verified $($files.Count) files"
Get-Content "check29/$name/release" | Where-Object {$_ -notmatch '^MODULES'}
Get-FileHash "$name.zip" | Format-List
& ./verify29.ps1 "check29/$name"
"$((Get-FileHash "$name.zip").Hash.ToLowerInvariant())  $name.zip" | Set-Content -Encoding ascii "$name.zip.sha256"
