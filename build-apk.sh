#!/usr/bin/env bash
# =============================================================================
# EuroTrade Calculator — Android APK Build Script
# Supports Linux and macOS. Handles missing Java, Android SDK, and Gradle jar.
# Usage: ./build-apk.sh
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_DIR="$SCRIPT_DIR/android"
APK_OUT="$SCRIPT_DIR/EuroTradeCalculator.apk"
LOG="$SCRIPT_DIR/build.log"
LOCAL_SDK="$SCRIPT_DIR/.android-sdk"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
info()  { echo -e "${BLUE}[INFO]${NC}  $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
die()   { echo -e "${RED}[ERROR]${NC} $*"; echo "See $LOG for full output"; exit 1; }

echo "============================================"
echo "  EuroTrade Calculator — APK Builder"
echo "============================================"
echo ""

# ── Step 1: Java ──────────────────────────────────────────────────────────────
info "Checking Java..."
if command -v java >/dev/null 2>&1; then
    JAVA_VER=$(java -version 2>&1 | head -1)
    ok "Java found: $JAVA_VER"
else
    warn "Java not found. Attempting to install..."
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get install -y default-jdk-headless || die "Could not install Java via apt"
    elif command -v brew >/dev/null 2>&1; then
        brew install --cask temurin || die "Could not install Java via brew"
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y java-17-openjdk || die "Could not install Java via dnf"
    else
        die "Java not found. Install JDK 17+ from https://adoptium.net/ and re-run."
    fi
    ok "Java installed"
fi

# ── Step 2: Android SDK ───────────────────────────────────────────────────────
info "Locating Android SDK..."
ANDROID_HOME_CANDIDATES=(
    "$ANDROID_HOME"
    "$HOME/Android/Sdk"
    "$HOME/Library/Android/sdk"
    "/opt/android-sdk"
    "/usr/local/lib/android/sdk"
    "$LOCAL_SDK"
)
SDK_FOUND=""
for candidate in "${ANDROID_HOME_CANDIDATES[@]}"; do
    if [ -n "$candidate" ] && [ -d "$candidate/platform-tools" ]; then
        SDK_FOUND="$candidate"
        break
    fi
done

if [ -n "$SDK_FOUND" ]; then
    export ANDROID_HOME="$SDK_FOUND"
    ok "Android SDK found at: $ANDROID_HOME"
else
    warn "Android SDK not found. Downloading command-line tools..."
    mkdir -p "$LOCAL_SDK"

    # Detect platform
    PLATFORM=""
    case "$(uname -s)" in
        Linux*)  PLATFORM="linux" ;;
        Darwin*) PLATFORM="mac" ;;
        *)       die "Unsupported OS: $(uname -s)" ;;
    esac

    CMDLINE_URL="https://dl.google.com/android/repository/commandlinetools-${PLATFORM}-11076708_latest.zip"
    CMDLINE_ZIP="$SCRIPT_DIR/cmdline-tools.zip"

    info "Downloading Android command-line tools (~135 MB)..."
    if command -v curl >/dev/null 2>&1; then
        curl -fL "$CMDLINE_URL" -o "$CMDLINE_ZIP" || die "Download failed"
    else
        wget -q "$CMDLINE_URL" -O "$CMDLINE_ZIP" || die "Download failed"
    fi

    info "Extracting SDK tools..."
    mkdir -p "$LOCAL_SDK/cmdline-tools"
    unzip -q "$CMDLINE_ZIP" -d "$LOCAL_SDK/cmdline-tools/latest-extract"
    mv "$LOCAL_SDK/cmdline-tools/latest-extract/cmdline-tools" "$LOCAL_SDK/cmdline-tools/latest" 2>/dev/null || \
    mv "$LOCAL_SDK/cmdline-tools/latest-extract" "$LOCAL_SDK/cmdline-tools/latest"
    rm -f "$CMDLINE_ZIP"

    export ANDROID_HOME="$LOCAL_SDK"
    SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
    chmod +x "$SDKMANAGER"

    info "Installing Android SDK components (this takes a few minutes)..."
    yes | "$SDKMANAGER" --sdk_root="$ANDROID_HOME" "platforms;android-34" "build-tools;34.0.0" "platform-tools" 2>&1 | tail -5
    ok "Android SDK installed at: $ANDROID_HOME"
fi

export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/34.0.0:$PATH"

# ── Step 3: gradle-wrapper.jar ────────────────────────────────────────────────
WRAPPER_JAR="$ANDROID_DIR/gradle/wrapper/gradle-wrapper.jar"
if [ -f "$WRAPPER_JAR" ] && [ "$(wc -c < "$WRAPPER_JAR")" -gt 10000 ]; then
    ok "gradle-wrapper.jar exists"
else
    info "gradle-wrapper.jar missing — acquiring..."

    # Option A: system gradle
    if command -v gradle >/dev/null 2>&1; then
        info "Using system gradle to generate wrapper..."
        (cd "$ANDROID_DIR" && gradle wrapper --gradle-version 8.2 2>&1 | tail -3)
    fi

    # Option B: download from GitHub if still missing or too small
    if [ ! -f "$WRAPPER_JAR" ] || [ "$(wc -c < "$WRAPPER_JAR")" -lt 10000 ]; then
        JAR_URL="https://raw.githubusercontent.com/gradle/gradle/v8.2.0/gradle/wrapper/gradle-wrapper.jar"
        info "Downloading gradle-wrapper.jar from GitHub..."
        if command -v curl >/dev/null 2>&1; then
            curl -fL "$JAR_URL" -o "$WRAPPER_JAR" 2>/dev/null && \
                [ "$(wc -c < "$WRAPPER_JAR")" -gt 10000 ] && ok "Downloaded gradle-wrapper.jar"
        fi
    fi

    # Option C: extract from gradle distribution zip
    if [ ! -f "$WRAPPER_JAR" ] || [ "$(wc -c < "$WRAPPER_JAR")" -lt 10000 ]; then
        GRADLE_ZIP="$SCRIPT_DIR/gradle-8.2-bin.zip"
        GRADLE_ZIP_URL="https://services.gradle.org/distributions/gradle-8.2-bin.zip"
        info "Downloading Gradle distribution to extract wrapper jar (~120 MB)..."
        if command -v curl >/dev/null 2>&1; then
            curl -fL "$GRADLE_ZIP_URL" -o "$GRADLE_ZIP" || die "Failed to download Gradle distribution"
        else
            wget -q "$GRADLE_ZIP_URL" -O "$GRADLE_ZIP" || die "Failed to download Gradle distribution"
        fi
        # Find the exact path of the jar inside the zip (handles versioned names)
        JAR_PATH=$(unzip -l "$GRADLE_ZIP" | awk '/gradle-wrapper.*\.jar/{print $NF}' | head -1)
        [ -n "$JAR_PATH" ] || die "Could not locate gradle-wrapper.jar inside distribution zip"
        unzip -p "$GRADLE_ZIP" "$JAR_PATH" > "$WRAPPER_JAR"
        rm -f "$GRADLE_ZIP"
        ok "gradle-wrapper.jar extracted ($(wc -c < "$WRAPPER_JAR") bytes)"
    fi

    [ -f "$WRAPPER_JAR" ] && [ "$(wc -c < "$WRAPPER_JAR")" -gt 10000 ] || \
        die "Could not obtain a valid gradle-wrapper.jar"
fi

# ── Step 4: Validate gradlew ──────────────────────────────────────────────────
chmod +x "$ANDROID_DIR/gradlew"
if ! grep -q "JAVACMD\|GradleWrapperMain" "$ANDROID_DIR/gradlew"; then
    die "gradlew script appears invalid (missing JAVACMD or GradleWrapperMain). Check the file."
fi
ok "gradlew validated"

# ── Step 5: Generate placeholder icons if missing ─────────────────────────────
info "Checking icons..."
NEED_ICONS=false
for density in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
    if [ ! -f "$ANDROID_DIR/app/src/main/res/mipmap-${density}/ic_launcher.png" ]; then
        NEED_ICONS=true; break
    fi
done

if $NEED_ICONS; then
    if command -v python3 >/dev/null 2>&1; then
        info "Generating placeholder icons with Python..."
        python3 - <<'PYEOF'
import struct, zlib, os

def make_png(size, r, g, b):
    def chunk(name, data):
        c = struct.pack('>I', len(data)) + name + data
        return c + struct.pack('>I', zlib.crc32(name + data) & 0xffffffff)
    header = b'\x89PNG\r\n\x1a\n'
    ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', size, size, 8, 2, 0, 0, 0))
    row = b'\x00' + bytes([r, g, b] * size)
    raw = row * size
    idat = chunk(b'IDAT', zlib.compress(raw))
    iend = chunk(b'IEND', b'')
    return header + ihdr + idat + iend

configs = [
    ('mipmap-mdpi',    48,  '#1565C0'),
    ('mipmap-hdpi',    72,  '#1565C0'),
    ('mipmap-xhdpi',   96,  '#1565C0'),
    ('mipmap-xxhdpi',  144, '#1565C0'),
    ('mipmap-xxxhdpi', 192, '#1565C0'),
]
base = 'android/app/src/main/res'
for (density, size, _) in configs:
    d = os.path.join(base, density)
    os.makedirs(d, exist_ok=True)
    png = make_png(size, 0x15, 0x65, 0xC0)  # #1565C0
    for name in ['ic_launcher.png', 'ic_launcher_round.png']:
        with open(os.path.join(d, name), 'wb') as f:
            f.write(png)
print("Icons generated.")
PYEOF
        ok "Icons generated"
    else
        warn "Python3 not found — icons will fall back to adaptive icon only (Android 8+)"
        warn "For older devices, copy a 192x192 PNG to mipmap-xxxhdpi/ic_launcher.png manually"
    fi
fi

# ── Step 6: Build ─────────────────────────────────────────────────────────────
info "Building debug APK..."
echo "(Full build log at: $LOG)"
echo ""

cd "$ANDROID_DIR"

set +e
./gradlew assembleDebug \
    --no-daemon \
    -PANDROID_HOME="$ANDROID_HOME" \
    2>&1 | tee "$LOG" | grep --line-buffered -E "(BUILD|> Task :app|FAILED|error:|Exception|Warning)" || true
GRADLE_EXIT="${PIPESTATUS[0]}"
set -e

if [ "$GRADLE_EXIT" -ne 0 ]; then
    echo ""
    echo "Last 30 lines of build log:"
    tail -30 "$LOG"
    die "Build failed (exit code $GRADLE_EXIT)"
fi

# ── Step 7: Copy APK ──────────────────────────────────────────────────────────
APK_SRC="$ANDROID_DIR/app/build/outputs/apk/debug/app-debug.apk"
if [ ! -f "$APK_SRC" ]; then
    die "Build succeeded but APK not found at expected path: $APK_SRC"
fi

cp "$APK_SRC" "$APK_OUT"
APK_SIZE=$(du -h "$APK_OUT" | cut -f1)

echo ""
echo "============================================"
ok "BUILD SUCCESSFUL"
echo "============================================"
echo ""
echo "  APK:  $APK_OUT"
echo "  Size: $APK_SIZE"
echo ""
echo "  To install on connected Android device:"
echo "    adb install -r $APK_OUT"
echo ""
echo "  Or copy the APK to your phone and open it"
echo "  (enable 'Install from unknown sources' in settings)"
echo "============================================"
