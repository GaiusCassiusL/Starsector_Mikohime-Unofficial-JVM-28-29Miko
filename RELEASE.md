# Mikohime Unofficial JVM 28+29 — v1.1.0

This early-access Windows x64 release brings Mikohime’s Java agent compatibility option to OpenJDK 28+29. It uses [Adoptium’s 28+29 source revision](https://github.com/adoptium/jdk/commit/d71c8fa28fd02080670639b0b2b84308d9bb8c69).

## What’s included

- `jdk-28+29Miko.zip` contains the full Windows x64 JDK.
- The runtime identifies itself as `28-ea+29-mikohime-agent-verification`.
- The packaged JVM passed all nine targeted HotSpot regression scenarios and the diagnostic option locking check.

The compatibility option is **off by default**. To enable it, add both JVM arguments in this order.

```text
-XX:+UnlockDiagnosticVMOptions -XX:+AllowUnverifiedAgentClasses
```

With this option enabled, HotSpot skips semantic bytecode verification for classes supplied through agent transformation, retransformation or redefinition. Mandatory class-file parsing and structural checks remain enabled.

## Security warning

This unofficial build is early access. Enabling the option weakens bytecode verification and can cause crashes or unsafe behavior. **Use it only with trusted agents and mods.**

## Licensing and notices

The [patched source and build instructions](https://github.com/GaiusCassiusL/Starsector_Mikohime-Unofficial-JVM-28-29Miko) are available on GitHub. Original project documentation and build materials are MIT-licensed. OpenJDK and bundled components retain their own licenses. See the JDK’s `legal/` directory, [third-party notices](https://github.com/GaiusCassiusL/Starsector_Mikohime-Unofficial-JVM-28-29Miko/blob/main/THIRD_PARTY_NOTICES.md) and [source distribution notes](https://github.com/GaiusCassiusL/Starsector_Mikohime-Unofficial-JVM-28-29Miko/blob/main/SOURCE-DISTRIBUTION.md).

This project is not endorsed by Oracle or the OpenJDK project.
