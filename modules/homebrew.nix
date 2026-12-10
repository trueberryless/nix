{ ... }:
{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "zap";
    };

    brews = [ "zizmor" ];

    casks = [
      "beeper"
      "clipbook"
      "colibri-social/tap/colibri-social"
      "discord"
      "firefox"
      "obsidian"
      "olympus"
      "rex-app"
      "spotify"
      "steam"
      "tinycast"
      "zed"
      "zen"
    ];
  };
}
