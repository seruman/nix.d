{
  config,
  lib,
  pkgs,
  ...
}:

let
  appStoreApps = config.seruman.darwin.appStoreApps;
in
{
  options.seruman.darwin.appStoreApps = lib.mkOption {
    type = lib.types.attrsOf lib.types.ints.positive;
    default = { };
    example = {
      "/Applications/Xcode.app" = 497799835;
    };
    description = ''
      Mac App Store apps, keyed by bundle path, that activation installs with mas when the bundle is missing.
      Used instead of `homebrew.masApps`: `brew bundle` finds installed apps via `mas list`, which asks
      Spotlight, so a broken Spotlight index makes every activation reinstall them.
    '';
  };

  config = {
    homebrew = {
      enable = true;
      enableFishIntegration = true;
      global.autoUpdate = false;
      casks = [
        "1password"
        "chatgpt"
        "helium-browser"
        "mimestream"
        "monodraw"
        "orbstack"
        "rectangle"
        "steermouse"
      ];
      onActivation = {
        cleanup = "uninstall";
        autoUpdate = false;
        upgrade = false;
        extraEnv = {
          HOMEBREW_NO_ANALYTICS = "1";
          HOMEBREW_NO_ANALYTICS_MESSAGE_OUTPUT = "1";
          HOMEBREW_NO_AUTO_UPDATE = "1";
          HOMEBREW_NO_ENV_HINTS = "1";
          MAS_NO_AUTO_INDEX = "1";
        };
      };
    };

    seruman.darwin.appStoreApps."/Applications/Amphetamine.app" = 937984704;

    system.activationScripts.postActivation.text = lib.mkAfter (
      lib.concatStrings (
        lib.mapAttrsToList (path: id: ''
          if [ ! -d ${lib.escapeShellArg path} ]; then
            echo >&2 "Installing ${path} from the Mac App Store..."
            sudo \
              --user=${lib.escapeShellArg config.system.primaryUser} \
              --set-home \
              env MAS_NO_AUTO_INDEX=1 \
              ${lib.getExe pkgs.mas} install ${toString id}
          fi
        '') appStoreApps
      )
    );
  };
}
