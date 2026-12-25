#!/usr/bin/bash
set -eo pipefail
cd "$(dirname "$0")/src29"
if [[ $1 != resume ]]; then
 bash configure --with-conf-name=miko --with-boot-jdk="${BOOT_JDK:-$PWD/../jdk-28+29}" --with-toolchain-version=2022 --with-debug-level=release --with-native-debug-symbols=none --with-source-date=1797530136 --with-version-pre=ea --with-version-build=29 --with-vendor-name="Mikohime Unofficial JVM" --with-vendor-version-string=agent-verification-policy --with-version-opt=mikohime-agent-verification > ../config.log 2>&1
fi
make CONF=miko JOBS="${JOBS:-20}" images > ../build29.log 2>&1
