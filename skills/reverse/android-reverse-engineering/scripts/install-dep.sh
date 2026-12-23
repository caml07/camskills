#!/usr/bin/env bash
# install-dep.sh — Install a single dependency for Android reverse engineering
# Usage: install-dep.sh <dependency>
# Run it as your own user, not with sudo: per-user tools go to ~/.local and
# system packages are installed through sudo by the script itself.
# Dependencies: java, jadx, vineflower, dex2jar, apktool, adb, asc
#
# Exit codes:
#   0 — installed successfully
#   1 — installation failed
#   2 — requires manual action (e.g. sudo needed but not available)
set -euo pipefail

# Ensure user-local bin is in PATH (previous installs may have placed tools there)
if [[ -d "$HOME/.local/bin" ]] && [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

usage() {
  cat <<EOF
Usage: install-dep.sh <dependency>

Install a dependency required for Android reverse engineering.

Available dependencies:
  java         Java JDK 17+
  jadx         jadx decompiler
  vineflower   Vineflower (Fernflower fork) decompiler
  dex2jar      DEX to JAR converter
  apktool      Android resource decoder
  adb          Android Debug Bridge
  asc          ASC (droidasc) for on-demand APK queries (pinned release, own venv)

The script detects your OS and package manager, then:
  - Installs directly if possible (brew, or user-local install)
  - Uses sudo if available and needed
  - Prints manual instructions if neither option works
EOF
  exit 0
}

DEP=""
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage ;;
    -*) echo "Error: Unknown option $arg" >&2; exit 1 ;;
    *) DEP="$arg" ;;
  esac
done
if [[ -z "$DEP" ]]; then
  usage
fi

# Per-user tools go to ~/.local of the user running this script. Under sudo they
# would land in root's home, so refuse: system packages (Java, zip, ...) are
# installed through sudo by this script itself, or it prints the exact
# 'sudo apt-get install ...' command and exits 2.
case "$DEP" in
  jadx|vineflower|fernflower|dex2jar|apktool|asc|droidasc)
    if [[ "$(id -u)" -eq 0 ]] && [[ -n "${SUDO_USER:-}" ]] && [[ "$SUDO_USER" != "root" ]]; then
      echo "Error: do not run 'install-dep.sh $DEP' with sudo." >&2
      echo "  It installs per-user tools into ~/.local, which would end up in root's home" >&2
      echo "  instead of $SUDO_USER's. Run it as $SUDO_USER: it calls sudo itself for system" >&2
      echo "  packages, or prints the exact sudo command to run first and exits 2." >&2
      exit 1
    fi ;;
esac

# --- Detect environment ---
OS="unknown"
PKG_MANAGER="none"
HAS_SUDO=false
ARCH=$(uname -m)

case "$(uname -s)" in
  Linux)  OS="linux" ;;
  Darwin) OS="macos" ;;
esac

# Detect package manager
if command -v brew &>/dev/null; then
  PKG_MANAGER="brew"
elif command -v apt-get &>/dev/null; then
  PKG_MANAGER="apt"
elif command -v dnf &>/dev/null; then
  PKG_MANAGER="dnf"
elif command -v pacman &>/dev/null; then
  PKG_MANAGER="pacman"
fi

# Check sudo availability — must actually work, not just exist
if command -v sudo &>/dev/null; then
  if sudo -n true 2>/dev/null; then
    # Passwordless sudo works (NOPASSWD or cached credentials)
    HAS_SUDO=true
  elif [[ -t 0 ]]; then
    # stdin is a terminal — sudo can prompt for password interactively
    HAS_SUDO=true
  else
    # sudo exists but can't authenticate (no TTY, no cached credentials)
    # This happens inside Claude Code, CI, cron, pipes, etc.
    HAS_SUDO=false
  fi
fi

info()  { echo "[INFO] $*"; }
ok()    { echo "[OK] $*"; }
fail()  { echo "[FAIL] $*" >&2; }
manual() {
  echo "" >&2
  echo "[MANUAL ACTION REQUIRED]" >&2
  echo "  Cannot install automatically (no interactive terminal for sudo)." >&2
  echo "  Please run the following command in a terminal, then retry:" >&2
  echo "" >&2
  echo "    $*" >&2
  echo "" >&2
  exit 2
}

# --- Helper: install via system package manager (needs sudo on Linux) ---
pkg_install() {
  local pkg="$1"
  case "$PKG_MANAGER" in
    brew)
      info "Installing $pkg via Homebrew..."
      brew install "$pkg"
      ;;
    apt)
      if [[ "$HAS_SUDO" == true ]]; then
        info "Installing $pkg via apt..."
        sudo apt-get update -qq && sudo apt-get install -y -qq "$pkg"
      else
        manual "sudo apt-get update && sudo apt-get install -y $pkg"
      fi
      ;;
    dnf)
      if [[ "$HAS_SUDO" == true ]]; then
        info "Installing $pkg via dnf..."
        sudo dnf install -y "$pkg"
      else
        manual "sudo dnf install -y $pkg"
      fi
      ;;
    pacman)
      if [[ "$HAS_SUDO" == true ]]; then
        info "Installing $pkg via pacman..."
        sudo pacman -S --noconfirm "$pkg"
      else
        manual "sudo pacman -S $pkg"
      fi
      ;;
    *)
      manual "No supported package manager found. Install $pkg manually."
      ;;
  esac
}

# --- Helper: check that a tool needed by this script is available ---
require_tool() {
  local tool="$1"
  if command -v "$tool" &>/dev/null; then
    return 0
  fi

  # Build the install command for the user
  local install_cmd=""
  case "$PKG_MANAGER" in
    brew)   install_cmd="brew install $tool" ;;
    apt)    install_cmd="sudo apt-get update && sudo apt-get install -y $tool" ;;
    dnf)    install_cmd="sudo dnf install -y $tool" ;;
    pacman) install_cmd="sudo pacman -S $tool" ;;
  esac

  echo "" >&2
  echo "[MISSING PREREQUISITE] '$tool' is required by install-dep.sh but is not installed." >&2
  if [[ -n "$install_cmd" ]]; then
    echo "  Please run the following command in a terminal first, then retry:" >&2
    echo "" >&2
    echo "    $install_cmd" >&2
  else
    echo "  Please install '$tool' using your system package manager, then retry." >&2
  fi
  echo "" >&2
  exit 2
}

# --- Helper: download a file ---
download() {
  local url="$1" dest="$2"
  if command -v curl &>/dev/null; then
    curl -fsSL -o "$dest" "$url"
  elif command -v wget &>/dev/null; then
    wget -q -O "$dest" "$url"
  else
    require_tool "curl"  # exits with instructions
  fi
}

# --- Helper: get latest GitHub release tag ---
gh_latest_tag() {
  local repo="$1"
  local url="https://api.github.com/repos/$repo/releases/latest"
  if command -v curl &>/dev/null; then
    curl -fsSL "$url" | grep '"tag_name"' | sed -n 1p | sed 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/'
  elif command -v wget &>/dev/null; then
    wget -q -O - "$url" | grep '"tag_name"' | sed -n 1p | sed 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/'
  fi
}

# --- Helper: add a line to shell profile if not already present ---
add_to_profile() {
  local line="$1"
  local profile=""
  if [[ -f "$HOME/.zshrc" ]]; then
    profile="$HOME/.zshrc"
  elif [[ -f "$HOME/.bashrc" ]]; then
    profile="$HOME/.bashrc"
  elif [[ -f "$HOME/.profile" ]]; then
    profile="$HOME/.profile"
  fi

  if [[ -n "$profile" ]]; then
    if ! grep -qF "$line" "$profile" 2>/dev/null; then
      echo "$line" >> "$profile"
      info "Added to $profile: $line"
      info "Run 'source $profile' or start a new shell to apply."
    fi
  else
    info "Add this to your shell profile: $line"
  fi
}

# =====================================================================
# Dependency installers
# =====================================================================

install_java() {
  if command -v java &>/dev/null; then
    local ver
    ver=$(java -version 2>&1 | grep ' version "' | sed -n 's/.*"\([0-9]*\)\..*/\1/p' || true)
    if [[ -n "$ver" ]] && (( ver >= 17 )); then
      ok "Java $ver already installed"
      return 0
    fi
  fi

  info "Installing Java JDK 17+..."
  case "$PKG_MANAGER" in
    brew)    brew install openjdk@17 ;;
    apt)     pkg_install "openjdk-17-jdk" ;;
    dnf)     pkg_install "java-17-openjdk-devel" ;;
    pacman)  pkg_install "jdk17-openjdk" ;;
    *)       manual "Install Java JDK 17+ from https://adoptium.net/" ;;
  esac

  # Verify
  if command -v java &>/dev/null; then
    ok "Java installed: $(java -version 2>&1 | grep ' version "' | sed -n 1p)"
  else
    fail "Java installation may require PATH update."
    if [[ "$PKG_MANAGER" == "brew" ]]; then
      add_to_profile 'export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"'
    fi
    exit 1
  fi
}

install_jadx() {
  if command -v jadx &>/dev/null; then
    ok "jadx already installed: $(jadx --version 2>/dev/null || echo 'unknown')"
    return 0
  fi

  # Check prerequisites for download-based install
  require_tool "unzip"

  # Try brew first (cleanest)
  if [[ "$PKG_MANAGER" == "brew" ]]; then
    info "Installing jadx via Homebrew..."
    brew install jadx
    ok "jadx installed via Homebrew"
    return 0
  fi

  # User-local install from GitHub releases (no sudo needed)
  info "Installing jadx from GitHub releases..."
  local tag
  tag=$(gh_latest_tag "skylot/jadx")
  if [[ -z "$tag" ]]; then
    fail "Could not determine latest jadx version."
    manual "Download from https://github.com/skylot/jadx/releases/latest"
  fi

  local version="${tag#v}"
  local url="https://github.com/skylot/jadx/releases/download/${tag}/jadx-${version}.zip"
  local tmp_zip
  tmp_zip=$(mktemp /tmp/jadx-XXXXXX.zip)

  info "Downloading jadx $version..."
  download "$url" "$tmp_zip"

  local install_dir="$HOME/.local/share/jadx"
  rm -rf "$install_dir"
  mkdir -p "$install_dir"
  unzip -qo "$tmp_zip" -d "$install_dir"
  rm -f "$tmp_zip"
  chmod +x "$install_dir/bin/jadx" "$install_dir/bin/jadx-gui" 2>/dev/null || true

  # Add to PATH
  mkdir -p "$HOME/.local/bin"
  ln -sf "$install_dir/bin/jadx" "$HOME/.local/bin/jadx"
  ln -sf "$install_dir/bin/jadx-gui" "$HOME/.local/bin/jadx-gui"
  export PATH="$HOME/.local/bin:$PATH"
  add_to_profile 'export PATH="$HOME/.local/bin:$PATH"'

  if command -v jadx &>/dev/null; then
    ok "jadx $version installed to $install_dir"
  else
    ok "jadx $version installed to $install_dir"
    info "Run: export PATH=\"\$HOME/.local/bin:\$PATH\" to use it now"
  fi
}

install_vineflower() {
  # Check if already available
  if command -v vineflower &>/dev/null || command -v fernflower &>/dev/null; then
    ok "Vineflower/Fernflower CLI already installed"
    return 0
  fi
  for candidate in \
    "${FERNFLOWER_JAR_PATH:-}" \
    "$HOME/vineflower/vineflower.jar" \
    "$HOME/fernflower/fernflower.jar" \
    "$HOME/fernflower/build/libs/fernflower.jar" \
    "$HOME/vineflower/build/libs/vineflower.jar"; do
    if [[ -n "$candidate" ]] && [[ -f "$candidate" ]]; then
      ok "Vineflower/Fernflower JAR already exists: $candidate"
      return 0
    fi
  done

  # Try brew
  if [[ "$PKG_MANAGER" == "brew" ]]; then
    info "Installing vineflower via Homebrew..."
    if brew install vineflower 2>/dev/null; then
      ok "Vineflower installed via Homebrew"
      return 0
    fi
    info "Homebrew formula not available, falling back to direct download."
  fi

  # Download JAR from GitHub releases (no sudo needed)
  info "Installing Vineflower from GitHub releases..."
  local tag
  tag=$(gh_latest_tag "Vineflower/vineflower")
  if [[ -z "$tag" ]]; then
    fail "Could not determine latest Vineflower version."
    manual "Download from https://github.com/Vineflower/vineflower/releases/latest"
  fi

  local version="${tag#v}"
  local url="https://github.com/Vineflower/vineflower/releases/download/${tag}/vineflower-${version}.jar"
  local install_dir="$HOME/.local/share/vineflower"
  mkdir -p "$install_dir"

  info "Downloading Vineflower $version..."
  download "$url" "$install_dir/vineflower.jar"

  # Create wrapper script
  mkdir -p "$HOME/.local/bin"
  cat > "$HOME/.local/bin/vineflower" <<'WRAPPER'
#!/usr/bin/env bash
exec java -jar "$HOME/.local/share/vineflower/vineflower.jar" "$@"
WRAPPER
  chmod +x "$HOME/.local/bin/vineflower"

  export PATH="$HOME/.local/bin:$PATH"
  export FERNFLOWER_JAR_PATH="$install_dir/vineflower.jar"
  add_to_profile 'export PATH="$HOME/.local/bin:$PATH"'
  add_to_profile "export FERNFLOWER_JAR_PATH=\"$install_dir/vineflower.jar\""

  ok "Vineflower $version installed to $install_dir/vineflower.jar"
  info "FERNFLOWER_JAR_PATH set to $install_dir/vineflower.jar"
}

install_dex2jar() {
  if command -v d2j-dex2jar &>/dev/null || command -v d2j-dex2jar.sh &>/dev/null; then
    ok "dex2jar already installed"
    return 0
  fi

  # Check prerequisites for download-based install
  require_tool "unzip"

  # Try brew
  if [[ "$PKG_MANAGER" == "brew" ]]; then
    info "Installing dex2jar via Homebrew..."
    if brew install dex2jar 2>/dev/null; then
      ok "dex2jar installed via Homebrew"
      return 0
    fi
    info "Homebrew formula not available, falling back to direct download."
  fi

  # Download from GitHub (no sudo needed)
  info "Installing dex2jar from GitHub releases..."
  local tag
  tag=$(gh_latest_tag "ThexXTURBOXx/dex2jar")
  if [[ -z "$tag" ]]; then
    # Fallback to a known maintained release if GitHub metadata is unavailable.
    tag="2.4.35"
  fi

  local version="${tag#v}"
  local url="https://github.com/ThexXTURBOXx/dex2jar/releases/download/${tag}/dex-tools-${version}.zip"
  local tmp_zip
  tmp_zip=$(mktemp /tmp/dex2jar-XXXXXX.zip)

  info "Downloading dex2jar $version..."
  if ! download "$url" "$tmp_zip"; then
    # Try alternate naming
    url="https://github.com/ThexXTURBOXx/dex2jar/releases/download/${tag}/dex-tools-v${version}.zip"
    download "$url" "$tmp_zip" || {
      fail "Download failed."
      manual "Download from https://github.com/ThexXTURBOXx/dex2jar/releases/latest"
    }
  fi

  local install_dir="$HOME/.local/share/dex2jar"
  rm -rf "$install_dir"
  mkdir -p "$install_dir"
  unzip -qo "$tmp_zip" -d "$install_dir"
  rm -f "$tmp_zip"

  # The zip may contain a top-level directory — find the actual bin location
  local bin_dir=""
  if [[ -f "$install_dir/d2j-dex2jar.sh" ]]; then
    bin_dir="$install_dir"
  else
    bin_dir=$(find "$install_dir" -name "d2j-dex2jar.sh" -exec dirname {} \; | sed -n 1p)
  fi

  if [[ -z "$bin_dir" ]]; then
    fail "Could not find d2j-dex2jar.sh in extracted archive."
    manual "Download and extract manually from https://github.com/ThexXTURBOXx/dex2jar/releases"
  fi

  chmod +x "$bin_dir"/*.sh 2>/dev/null || true

  mkdir -p "$HOME/.local/bin"
  for script in "$bin_dir"/d2j-*.sh; do
    local name
    name=$(basename "$script" .sh)
    ln -sf "$script" "$HOME/.local/bin/$name"
  done

  export PATH="$HOME/.local/bin:$PATH"
  add_to_profile 'export PATH="$HOME/.local/bin:$PATH"'

  ok "dex2jar $version installed to $install_dir"
}

install_apktool() {
  # Minimum version for modern APKs (targetSdk 34+)
  local MIN_MAJOR=2 MIN_MINOR=9 MIN_PATCH=0
  local need_install=false

  if command -v apktool &>/dev/null; then
    local ver_raw
    ver_raw=$(apktool --version 2>/dev/null | sed -n 1p | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | sed -n 1p)
    if [[ -n "$ver_raw" ]]; then
      local cur_major cur_minor cur_patch
      IFS='.' read -r cur_major cur_minor cur_patch <<< "$ver_raw"
      cur_major=${cur_major:-0}; cur_minor=${cur_minor:-0}; cur_patch=${cur_patch:-0}

      if (( cur_major > MIN_MAJOR )) || \
         (( cur_major == MIN_MAJOR && cur_minor > MIN_MINOR )) || \
         (( cur_major == MIN_MAJOR && cur_minor == MIN_MINOR && cur_patch >= MIN_PATCH )); then
        ok "apktool $ver_raw already installed (>= ${MIN_MAJOR}.${MIN_MINOR}.${MIN_PATCH})"
        return 0
      else
        info "apktool $ver_raw found but >= ${MIN_MAJOR}.${MIN_MINOR}.${MIN_PATCH} is required — upgrading..."
        need_install=true
      fi
    else
      ok "apktool detected (could not parse version — assuming compatible)"
      return 0
    fi
  else
    need_install=true
  fi

  if [[ "$need_install" == true ]]; then
    # User-local install from GitHub (no sudo needed, takes PATH precedence)
    info "Installing apktool from GitHub releases to ~/.local/bin..."
    local tag
    tag=$(gh_latest_tag "iBotPeaches/Apktool")
    if [[ -z "$tag" ]]; then
      tag="v2.10.0"  # fallback known-good version
      info "Could not fetch latest tag, using fallback: $tag"
    fi

    local version="${tag#v}"
    local install_dir="$HOME/.local/share/apktool"
    mkdir -p "$install_dir" "$HOME/.local/bin"

    info "Downloading apktool $version..."
    download "https://bitbucket.org/iBotPeaches/apktool/downloads/apktool_${version}.jar" \
      "$install_dir/apktool.jar" 2>/dev/null || \
    download "https://github.com/iBotPeaches/Apktool/releases/download/${tag}/apktool_${version}.jar" \
      "$install_dir/apktool.jar"

    if [[ ! -f "$install_dir/apktool.jar" ]]; then
      fail "Failed to download apktool $version."
      manual "Download from https://apktool.org/docs/install"
    fi

    # Create wrapper script
    cat > "$HOME/.local/bin/apktool" <<'WRAPPER'
#!/usr/bin/env bash
exec java -jar "$HOME/.local/share/apktool/apktool.jar" "$@"
WRAPPER
    chmod +x "$HOME/.local/bin/apktool"

    export PATH="$HOME/.local/bin:$PATH"
    add_to_profile 'export PATH="$HOME/.local/bin:$PATH"'

    # Verify
    local installed_ver
    installed_ver=$("$HOME/.local/bin/apktool" --version 2>/dev/null | sed -n 1p | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | sed -n 1p)
    if [[ -n "$installed_ver" ]]; then
      ok "apktool $installed_ver installed to $install_dir"
    else
      fail "apktool installation may have failed."
      exit 1
    fi
  fi
}

install_adb() {
  if command -v adb &>/dev/null; then
    ok "adb already installed"
    return 0
  fi

  case "$PKG_MANAGER" in
    brew)    info "Installing adb via Homebrew..."; brew install android-platform-tools ;;
    apt)     pkg_install "adb" ;;
    dnf)     pkg_install "android-tools" ;;
    pacman)  pkg_install "android-tools" ;;
    *)       manual "Install Android SDK Platform Tools from https://developer.android.com/tools/releases/platform-tools" ;;
  esac

  if command -v adb &>/dev/null; then
    ok "adb installed"
  else
    fail "adb installation may have failed."
    exit 1
  fi
}

# ASC (droidasc) is a Python package. It is installed into its own virtual
# environment from the lock file next to this script, with hash checking, so
# only the exact reviewed release (and dependencies) can be installed. It is
# never upgraded automatically: bump droidasc-requirements.txt to move forward.
install_asc() {
  if command -v droidasc &>/dev/null; then
    ok "ASC (droidasc) already installed"
    return 0
  fi

  local script_dir req_file
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  req_file="$script_dir/droidasc-requirements.txt"
  if [[ ! -f "$req_file" ]]; then
    fail "Lock file not found: $req_file"
    exit 1
  fi

  local venv_dir="$HOME/.local/share/android-re/droidasc-venv"

  # Python is always started from an empty directory and in isolated mode (-I):
  # the current directory may hold untrusted files, and -c / -m would otherwise
  # import modules from it.
  local safe_dir
  safe_dir=$(mktemp -d "${TMPDIR:-/tmp}/droidasc-install-XXXXXX")

  local py="" cand
  for cand in python3 python; do
    if command -v "$cand" &>/dev/null &&
       (cd "$safe_dir" && "$cand" -I -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)') &>/dev/null; then
      py="$(command -v "$cand")"
      break
    fi
  done

  local installed=false
  if [[ -n "$py" ]] && (cd "$safe_dir" && "$py" -I -c 'import venv, ensurepip') &>/dev/null; then
    info "Installing ASC (droidasc, pinned and hash-checked) into $venv_dir ..."
    if (cd "$safe_dir" && "$py" -I -m venv --clear "$venv_dir") &&
       (cd "$safe_dir" && "$venv_dir/bin/python" -I -m pip install --disable-pip-version-check --no-input \
          --require-hashes -r "$req_file"); then
      installed=true
    fi
  elif command -v uv &>/dev/null; then
    info "Installing ASC (droidasc, pinned and hash-checked) into $venv_dir with uv ..."
    if (cd "$safe_dir" && uv venv --quiet --clear --python "${py:->=3.10}" "$venv_dir") &&
       (cd "$safe_dir" && uv pip install --quiet --python "$venv_dir/bin/python" \
          --require-hashes -r "$req_file"); then
      installed=true
    fi
  else
    rmdir "$safe_dir" 2>/dev/null || true
    manual "droidasc needs Python 3.10+ with the venv module (Debian/Ubuntu: sudo apt-get install python3-venv), or uv (https://docs.astral.sh/uv/). Then run: install-dep.sh asc"
  fi
  rmdir "$safe_dir" 2>/dev/null || true

  if [[ "$installed" != true || ! -x "$venv_dir/bin/droidasc" ]]; then
    fail "ASC (droidasc) installation failed."
    exit 1
  fi

  mkdir -p "$HOME/.local/bin"
  ln -sf "$venv_dir/bin/droidasc" "$HOME/.local/bin/droidasc"
  export PATH="$HOME/.local/bin:$PATH"
  add_to_profile 'export PATH="$HOME/.local/bin:$PATH"'

  local version
  if version=$("$HOME/.local/bin/droidasc" --version 2>/dev/null); then
    ok "ASC (droidasc $version) installed: $HOME/.local/bin/droidasc"
  else
    fail "droidasc was installed but does not run: $HOME/.local/bin/droidasc"
    exit 1
  fi
}

# =====================================================================
# Dispatch
# =====================================================================

case "$DEP" in
  java)        install_java ;;
  jadx)        install_jadx ;;
  vineflower|fernflower)  install_vineflower ;;
  dex2jar)     install_dex2jar ;;
  apktool)     install_apktool ;;
  adb)         install_adb ;;
  asc|droidasc) install_asc ;;
  *)
    echo "Error: Unknown dependency '$DEP'" >&2
    echo "Available: java, jadx, vineflower, dex2jar, apktool, adb, asc" >&2
    exit 1
    ;;
esac
