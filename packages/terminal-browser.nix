{
  fetchurl,
  lib,
  makeWrapper,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "terminal-browser";
  version = "0.16.1";

  src = fetchurl {
    url = "https://github.com/zenbu-labs/terminal-browser/releases/download/v${finalAttrs.version}/terminal-browser-darwin-arm64.tar.gz";
    hash = "sha256-dBUyTKyRgsZysl/ZAGc9aKbZnO0HGDkalHliylZehhQ=";
  };

  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;
  # Preserve the signed Electron bundle and native helpers.
  dontStrip = true;
  dontPatchShebangs = true;

  postUnpack = ''
    # GNU tar materializes macOS AppleDouble metadata as extra files inside
    # the signed app. They invalidate its resource seal and are not runtime data.
    find "$sourceRoot" -name '._*' -type f -delete
  '';

  postPatch = ''
    # Normal commands otherwise install agent skills and edit editor settings.
    # Explicit `setup` remains available, but is never run by this package.
    substituteInPlace cli/dist/main.js \
      --replace-fail 'if (command !== "setup") ensureSetup();' \
        '// Nix: automatic setup is disabled.' \
      --replace-fail 'if (command === "upgrade") return upgradeCommand2();' \
        'if (command === "upgrade") throw new Error("Managed by Nix; update packages/terminal-browser.nix instead.");'

    # Disable both usage and crash reporting even if settings are toggled on.
    # Update checks are unnecessary for this immutable installation.
    substituteInPlace browser/dist/main.js \
      --replace-fail 'if (telemetryOptedOutByEnv()) return false;' \
        'return false; // Nix: usage and crash telemetry are disabled.' \
      --replace-fail 'if (this.release.version === "dev" || this.settings.get("updates.check") === "off") return;' \
        'return; // Nix: update checks are disabled.'
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/libexec/terminal-browser" "$out/bin"
    cp -R . "$out/libexec/terminal-browser/"
    makeWrapper "$out/libexec/terminal-browser/bin/terminal-browser" "$out/bin/terminal-browser" \
      --set DO_NOT_TRACK 1 \
      --set TERMINAL_BROWSER_NO_TELEMETRY 1
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    /usr/bin/codesign --verify --deep --strict "$out/libexec/terminal-browser/electron/terminal-browser.app"
    # Launch a disposable copy: macOS attaches com.apple.macl on first launch,
    # which prevents Nix from canonicalizing a freshly built store output.
    cp -R "$out/libexec/terminal-browser" "$TMPDIR/test-app"
    export DO_NOT_TRACK=1 TERMINAL_BROWSER_NO_TELEMETRY=1
    export HOME="$TMPDIR/test-home"
    export XDG_CONFIG_HOME="$HOME/.config"
    export XDG_DATA_HOME="$HOME/.local/share"
    export XDG_STATE_HOME="$HOME/.local/state"
    export XDG_CACHE_HOME="$HOME/.cache"
    mkdir -p "$HOME/.claude"
    "$TMPDIR/test-app/bin/terminal-browser" --version | grep -Fx 'terminal-browser v${finalAttrs.version}'
    "$TMPDIR/test-app/bin/terminal-browser" config path
    test ! -e "$HOME/.claude/skills"
    test ! -e "$HOME/.agents"
    test ! -e "$XDG_STATE_HOME/terminal-browser/setup-version"
    if "$TMPDIR/test-app/bin/terminal-browser" upgrade > "$TMPDIR/upgrade.log" 2>&1; then
      echo 'Self-upgrade must be disabled' >&2
      exit 1
    fi
    grep -F 'Managed by Nix' "$TMPDIR/upgrade.log"
    runHook postInstallCheck
  '';

  meta = {
    description = "Chromium browser rendered in Kitty-graphics terminals";
    homepage = "https://terminal-browser.com/";
    license = lib.licenses.mit;
    mainProgram = "terminal-browser";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
