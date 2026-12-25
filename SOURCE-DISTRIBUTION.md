# Corresponding source for JDK 28+29 Miko

The [full source](src29) includes the Miko changes and upstream notices. The [patch](miko29.patch) is provided for review. The [Windows instructions](README.md) cover the build, packaging, tests and dependencies. The tracked file `src29/.src-rev` records the modified Adoptium base.

For a binary release, identify the exact commit used and provide its complete source archive alongside the binary. From a clean checkout of that commit, create the source archive with

```sh
git archive --format=tar.gz --prefix=jdk-28+29Miko-source/ -o jdk-28+29Miko-source.tar.gz HEAD
```

Include the release tag or commit in the download instructions. Distribute the corresponding source, licenses and checksums with the Windows ZIP. Keep this source available to recipients. Build dependencies are obtained separately and checked against [dependencies.json](dependencies.json).
