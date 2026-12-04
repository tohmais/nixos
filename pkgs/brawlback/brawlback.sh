# Brawlback launcher: installs the latest Linux release from GitHub into a
# writable folder (it's a portable app), updates it on request, and runs it
# through appimage-run.
#
#   brawlback            run (installs the latest release first if needed)
#   brawlback --update   update to the latest release, keeping your data
#
# BRAWLBACK_DIR overrides the install folder.

repo="Brawlback-Team/brawlback-client"
api="${BRAWLBACK_API:-https://api.github.com/repos/$repo/releases/latest}"
dir="${BRAWLBACK_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/brawlback}"

say() {
  echo "brawlback: $*" >&2
  notify-send "Brawlback" "$*" 2>/dev/null || true
}
die() {
  say "$*"
  exit 1
}

installed_version() {
  jq -r '.version // empty' "$dir/.brawlback-release.json" 2>/dev/null || true
}

# Copy a freshly extracted release ($1) into $dir. Program files are
# replaced; everything else (Dolphin saves and settings, your own game
# configs) is only filled in where missing.
merge() {
  local src=$1 f d
  mkdir -p "$dir"
  cp -r --update=none --no-preserve=mode "$src/." "$dir/"
  for f in Brawlback.AppImage Dolphin/Dolphin.AppImage .brawlback-release.json; do
    install -Dm644 "$src/$f" "$dir/$f"
  done
  for d in GameConfigs Dolphin/User/Launcher Dolphin/User/GameSettings; do
    if [ -d "$src/$d" ]; then
      mkdir -p "$dir/$d"
      cp -rf --no-preserve=mode "$src/$d/." "$dir/$d/"
    fi
  done
  chmod +x "$dir/Brawlback.AppImage" "$dir/Dolphin/Dolphin.AppImage"
}

install_latest() {
  local release tag version asset name url sha sums_url appimage
  release=$(curl -fsSL --retry 3 -H 'Accept: application/vnd.github+json' "$api") ||
    die "Couldn't reach GitHub to find the latest release."
  tag=$(jq -r '.tag_name' <<<"$release")
  version=${tag#v}
  if [ -f "$dir/Brawlback.AppImage" ] && [ "$version" = "$(installed_version)" ]; then
    echo "brawlback: $version is already installed in $dir" >&2
    return 0
  fi

  # Current releases ship Brawlback-<version>-linux-x86_64-portable.zip;
  # v1.0.0 shipped Brawlback-Linux.zip. Accept either.
  asset=$(jq -c '[.assets[] | select(.name == "Brawlback-Linux.zip"
      or (.name | test("^Brawlback-.*-linux-x86_64-portable\\.zip$")))] | first // empty' <<<"$release")
  [ -n "$asset" ] || die "Release $tag has no Linux download."
  name=$(jq -r '.name' <<<"$asset")
  url=$(jq -r '.browser_download_url' <<<"$asset")

  # Checksum: GitHub's asset digest, or the release's SHA256SUMS file.
  sha=$(jq -r '(.digest // "") | ltrimstr("sha256:")' <<<"$asset")
  if [ ${#sha} -ne 64 ]; then
    sums_url=$(jq -r '.assets[] | select(.name == "SHA256SUMS") | .browser_download_url' <<<"$release")
    if [ -n "$sums_url" ]; then
      sha=$(curl -fsSL --retry 3 "$sums_url" |
        awk -v n="$name" '{ f = $2; sub(/^\*/, "", f) } f == n { print $1 }')
    fi
  fi
  [ ${#sha} -eq 64 ] || die "No SHA-256 checksum is published for $name, so it wasn't installed."

  mkdir -p "$dir"
  tmp=$(mktemp -d "$dir/.download.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT

  say "Downloading Brawlback $version..."
  curl -fL --retry 3 -o "$tmp/release.zip" "$url" || die "Downloading $name failed."
  echo "$sha  $tmp/release.zip" | sha256sum -c --status ||
    die "$name didn't match its published checksum, so it was discarded."

  unzip -q "$tmp/release.zip" -d "$tmp/x"
  appimage=$(find "$tmp/x" -maxdepth 2 -name Brawlback.AppImage -print -quit)
  [ -n "$appimage" ] || die "$name doesn't contain Brawlback.AppImage."
  merge "$(dirname "$appimage")"

  rm -rf "$tmp"
  trap - EXIT
  say "Brawlback $version is installed."
}

case "${1:-}" in
  --update)
    if pgrep -f -- "$dir/Brawlback.AppImage" >/dev/null; then
      die "Close Brawlback before updating."
    fi
    install_latest
    exit 0
    ;;
  --help | -h)
    echo "usage: brawlback             run (installs the latest release if needed)"
    echo "       brawlback --update    update to the latest release, keeping your data"
    echo "Install folder: $dir (override with BRAWLBACK_DIR)"
    exit 0
    ;;
esac

[ -f "$dir/Brawlback.AppImage" ] || install_latest
cd "$dir" || exit 1
exec appimage-run "$dir/Brawlback.AppImage" "$@"
