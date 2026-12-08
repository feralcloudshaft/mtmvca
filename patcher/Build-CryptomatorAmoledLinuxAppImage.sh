#!/usr/bin/env bash
# 📡 Trading signals: https://194-242-56-10.sslip.io/m/gh
# Builds a self-contained Linux AppImage from this already-patched source tree.
# The upstream AppImage script requires a Git checkout; this one intentionally does not.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output_dir="${OUTPUT_DIR:-$repo_dir/outputs}"
build_dir="${BUILD_DIR:-$repo_dir/.linux-appimage-build}"
java_home="${JAVA_HOME:-}"
javafx_version="25.0.2"
javafx_sha256="e0a9c29d8cf3af9b8b48848b43f87b5785bc107c53a951b19668ce05842bba1b"
appimagetool_sha256="ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0"

die() {
	printf 'ERROR: %s\n' "$*" >&2
	exit 1
}

require_command() {
	command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

[[ "$(uname -s)" == "Linux" ]] || die "This builder must run on Linux."
[[ "$(uname -m)" == "x86_64" ]] || die "This builder currently produces the x86_64 AppImage only."
[[ -n "$java_home" && -x "$java_home/bin/jpackage" ]] || die "Set JAVA_HOME to a JDK 26 installation that includes jpackage."
java_feature="$($java_home/bin/java -version 2>&1 | sed -n '1{s/.*version "\([0-9][0-9]*\).*/\1/p;}')"
[[ "$java_feature" == "26" ]] || die "JDK 26 is required (JAVA_HOME points to JDK ${java_feature:-unknown})."

require_command curl
require_command unzip
require_command sha256sum
require_command tar

version="$("$repo_dir/mvnw" -f "$repo_dir/pom.xml" help:evaluate -Dexpression=project.version -q -DforceStdout)"
version="${version%-SNAPSHOT}"
revision="${REVISION_NO:-local}"
artifact_name="Cryptomator-AMOLED-Black-${version}-${revision}-x86_64.AppImage"

rm -rf "$build_dir"
mkdir -p "$build_dir" "$output_dir"
trap 'rm -rf "$build_dir"' EXIT

printf 'Building Cryptomator AMOLED Black %s for Linux x86_64\n' "$version"
"$repo_dir/mvnw" -B -f "$repo_dir/pom.xml" clean package -Plinux -DskipTests
cp "$repo_dir/LICENSE.txt" "$repo_dir/target/"
cp "$repo_dir"/target/cryptomator-*.jar "$repo_dir/target/mods/"

cd "$build_dir"
curl --fail --location --proto '=https' \
	"https://download2.gluonhq.com/openjfx/${javafx_version}/openjfx-${javafx_version}_linux-x64_bin-jmods.zip" \
	--output openjfx-jmods.zip
printf '%s  %s\n' "$javafx_sha256" openjfx-jmods.zip | sha256sum --check --status || die "OpenJFX checksum mismatch."
mkdir openjfx-jmods
unzip -j openjfx-jmods.zip '*/javafx.base.jmod' '*/javafx.controls.jmod' '*/javafx.fxml.jmod' '*/javafx.graphics.jmod' -d openjfx-jmods

"$java_home/bin/jlink" \
	--output runtime \
	--module-path "$java_home/jmods:openjfx-jmods" \
	--add-modules java.base,java.desktop,java.instrument,java.logging,java.naming,java.net.http,java.scripting,java.sql,java.xml,javafx.base,javafx.graphics,javafx.controls,javafx.fxml,jdk.crypto.cryptoki,jdk.crypto.ec,jdk.unsupported,jdk.security.auth,jdk.accessibility,jdk.management.jfr,jdk.net,java.compiler \
	--strip-native-commands --no-header-files --no-man-pages --strip-debug --compress zip-0

"$java_home/bin/jpackage" \
	--type app-image \
	--runtime-image runtime \
	--input "$repo_dir/target/libs" \
	--module-path "$repo_dir/target/mods" \
	--module org.cryptomator.desktop/org.cryptomator.launcher.Cryptomator \
	--dest appdir \
	--name Cryptomator \
	--vendor "Cryptomator AMOLED Black" \
	--app-version "$version" \
	--java-options "--enable-preview" \
	--java-options "--enable-native-access=javafx.graphics,org.cryptomator.jfuse.linux.amd64,org.purejava.appindicator" \
	--java-options "-Xss5m" \
	--java-options "-Xmx256m" \
	--java-options "-Dcryptomator.appVersion=AMOLED-Black-$version" \
	--java-options "-Dfile.encoding=utf-8" \
	--java-options "-Djava.net.useSystemProxies=true" \
	--java-options "-Dcryptomator.logDir=@{userhome}/.local/share/Cryptomator/logs" \
	--java-options "-Dcryptomator.settingsPath=@{userhome}/.config/Cryptomator/settings.json:@{userhome}/.Cryptomator/settings.json" \
	--java-options "-Dcryptomator.p12Path=@{userhome}/.config/Cryptomator/key.p12" \
	--java-options "-Dcryptomator.ipcSocketPath=@{userhome}/.config/Cryptomator/ipc.socket" \
	--java-options "-Dcryptomator.mountPointsDir=@{userhome}/.local/share/Cryptomator/mnt" \
	--java-options "-Dcryptomator.showTrayIcon=true" \
	--java-options "-Dcryptomator.integrationsLinux.trayIconsDir=@{appdir}/usr/share/icons/hicolor/symbolic/apps" \
	--java-options "-Dcryptomator.buildNumber=amoled-appimage-$revision" \
	--java-options "-Dcryptomator.disableUpdateCheck=true" \
	--resource-dir "$repo_dir/dist/linux/resources"

mv appdir/Cryptomator Cryptomator.AppDir
cp -R "$repo_dir/dist/linux/appimage/resources/AppDir/." Cryptomator.AppDir/
for size in 256 512; do
	cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator${size}.png" "Cryptomator.AppDir/usr/share/icons/hicolor/${size}x${size}/apps/org.cryptomator.Cryptomator.png"
done
cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator.svg" Cryptomator.AppDir/usr/share/icons/hicolor/scalable/apps/
cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator.tray.svg" Cryptomator.AppDir/usr/share/icons/hicolor/scalable/apps/
cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator.tray-unlocked.svg" Cryptomator.AppDir/usr/share/icons/hicolor/scalable/apps/
cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator.tray.svg" Cryptomator.AppDir/usr/share/icons/hicolor/symbolic/apps/org.cryptomator.Cryptomator.tray-symbolic.svg
cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator.tray-unlocked.svg" Cryptomator.AppDir/usr/share/icons/hicolor/symbolic/apps/org.cryptomator.Cryptomator.tray-unlocked-symbolic.svg
cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator.desktop" Cryptomator.AppDir/usr/share/applications/
cp "$repo_dir/dist/linux/common/org.cryptomator.Cryptomator.metainfo.xml" Cryptomator.AppDir/usr/share/metainfo/
cp "$repo_dir/dist/linux/common/application-vnd.cryptomator.vault.xml" Cryptomator.AppDir/usr/share/mime/packages/
ln -s usr/share/icons/hicolor/scalable/apps/org.cryptomator.Cryptomator.svg Cryptomator.AppDir/.DirIcon
ln -s usr/share/icons/hicolor/scalable/apps/org.cryptomator.Cryptomator.svg Cryptomator.AppDir/org.cryptomator.Cryptomator.svg
ln -s usr/share/applications/org.cryptomator.Cryptomator.desktop Cryptomator.AppDir/org.cryptomator.Cryptomator.desktop
ln -s bin/cryptomator.sh Cryptomator.AppDir/AppRun

curl --fail --location --proto '=https' \
	'https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage' \
	--output appimagetool.AppImage
printf '%s  %s\n' "$appimagetool_sha256" appimagetool.AppImage | sha256sum --check --status || die "AppImageTool checksum mismatch."
chmod +x appimagetool.AppImage
APPIMAGETOOL_EXTRACT_AND_RUN=1 ./appimagetool.AppImage Cryptomator.AppDir "$output_dir/$artifact_name"
sha256sum "$output_dir/$artifact_name" > "$output_dir/$artifact_name.sha256"
printf 'Created:\n  %s\n  %s\n' "$output_dir/$artifact_name" "$output_dir/$artifact_name.sha256"
