{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nodejs,
  yarn,
  fetchYarnDeps,
  yarnConfigHook,
  cargo-tauri,
  pkg-config,
  wrapGAppsHook3,
  glib-networking,
  openssl,
  webkitgtk_4_1,
  libsoup_3,
  gtk3,
  cairo,
  cmake,
  pango,
  gdk-pixbuf,
  glib,
  dbus,
  libayatana-appindicator,
  librsvg,
  makeDesktopItem,
  copyDesktopItems,
}: let
  version = "2.11.2";
  src = fetchFromGitHub {
    owner = "open-goal";
    repo = "launcher";
    rev = "v${version}";
    hash = "sha256-tzpXjz7K1QUIbGqk2j7kwmuzsBRuuHgxLciddqz+4x4=";
  };

  offlineCache = fetchYarnDeps {
    yarnLock = "${src}/yarn.lock";
    hash = "sha256-Lsk7OYr93lxekHXGlW+H6EaqcbrRfAB+KvM02UQBtT8=";
  };
in
  rustPlatform.buildRustPackage {
    pname = "open-goal";
    inherit version src;

    sourceRoot = src.name;
    cargoRoot = "src-tauri";
    buildAndTestSubdir = "src-tauri";

    cargoHash = "sha256-0qq+521YiStapW0Lj03fGFu51EVwQbr6C9sy65GPo94=";

    nativeBuildInputs = [
      cmake # used by aws-lc-sys when building its bundled AWS-LC
      nodejs
      yarn
      yarnConfigHook
      cargo-tauri
      pkg-config
      wrapGAppsHook3 # Tauri v2 on Linux is GTK3, not GTK4
      copyDesktopItems
    ];

    buildInputs = [
      glib-networking
      openssl
      webkitgtk_4_1
      libsoup_3
      gtk3
      cairo
      pango
      gdk-pixbuf
      glib
      dbus
      libayatana-appindicator
      librsvg
    ];

    # cmake is only here for aws-lc-sys; don't let its setup hook take over configurePhase
    dontUseCmakeConfigure = true;

    yarnOfflineCache = offlineCache;
    yarnLock = "${src}/yarn.lock";

    desktopItems = [
      (makeDesktopItem {
        name = "open-goal";
        exec = "open-goal";
        icon = "open-goal";
        desktopName = "OpenGOAL Launcher";
        comment = "A launcher for the OpenGOAL Project";
        categories = ["Game"];
      })
    ];

    # The build environment sets AWS_LC_SYS_USE_SYSTEM=1, which makes aws-lc-sys
    # demand a system AWS-LC install that doesn't exist. Unset it so the crate
    # builds its own bundled copy instead.
    preBuild = ''
      unset AWS_LC_SYS_USE_SYSTEM
    '';

    buildPhase = ''
      runHook preBuild
      pushd src-tauri
      cargo tauri build --no-bundle
      popd
      runHook postBuild
    '';

    # Tauri GUI app: the test suite needs the built frontend and a display,
    # and would recompile the whole crate graph for little benefit.
    doCheck = false;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/bin $out/share/icons/hicolor

      # Find the binary Tauri produced (it may sit under target/<triple>/release)
      BIN_PATH=$(find src-tauri/target -type f -executable -path '*/release/*' \
        \( -name 'OpenGOAL-Launcher' -o -name 'opengoal-launcher' -o -name 'open-goal-launcher' \) \
        | head -n1)
      if [ -z "$BIN_PATH" ]; then
        echo "error: could not find the built launcher binary under src-tauri/target" >&2
        find src-tauri/target -maxdepth 3 -type f -executable -path '*/release/*' >&2
        exit 1
      fi
      install -Dm755 "$BIN_PATH" $out/bin/open-goal

      # Icons
      find src-tauri/icons -type f -name '*.png' 2>/dev/null | while read -r icon; do
        filename=$(basename "$icon")
        size=''${filename%.png}

        if [[ "$size" =~ ^[0-9]+x[0-9]+$ ]]; then
          install -Dm644 "$icon" $out/share/icons/hicolor/$size/apps/open-goal.png
        elif [[ "$size" == "icon" ]]; then
          install -Dm644 "$icon" $out/share/icons/hicolor/512x512/apps/open-goal.png
        fi
      done

      runHook postInstall
    '';

    # Tauri loads the tray-icon library with dlopen at runtime, so it has to be findable
    preFixup = ''
      gappsWrapperArgs+=(
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [libayatana-appindicator]}
      )
    '';

    meta = with lib; {
      description = "A launcher for the OpenGOAL Project to simplify usage and installation";
      homepage = "https://github.com/open-goal/launcher";
      license = licenses.isc;
      platforms = ["x86_64-linux"];
      mainProgram = "open-goal";
    };
  }
