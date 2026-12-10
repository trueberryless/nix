# Options: https://nix-darwin.github.io/nix-darwin/manual/
# What a key does: https://macos-defaults.com/
{ self, ... }:
{
  system = {
    stateVersion = 6;
    configurationRevision = self.rev or self.dirtyRev or null;

    defaults = {
      menuExtraClock.Show24Hour = true;
      screencapture.target = "clipboard";

      screensaver = {
        askForPassword = true;
        askForPasswordDelay = 0;
      };

      finder = {
        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        FXDefaultSearchScope = "SCev"; # search the whole Mac, "SCcf" = current folder
        FXEnableExtensionChangeWarning = false;
        QuitMenuItem = true;
        ShowPathbar = true;
        ShowStatusBar = true;
        _FXShowPosixPathInTitle = false; # full path in the title bar
        _FXSortFoldersFirst = true;
      };

      trackpad = {
        Clicking = false;
        TrackpadRightClick = true;
        TrackpadThreeFingerDrag = false;
      };

      dock = {
        autohide = false;
        expose-group-apps = true;
        mru-spaces = false; # keep Spaces in a fixed order
        show-recents = false;
      };

      spaces.spans-displays = false; # each display has its own Spaces

      WindowManager = {
        EnableStandardClickToShowDesktop = true; # click the wallpaper to show the desktop
        HideDesktop = true;
        StageManagerHideWidgets = true;
        StandardHideDesktopIcons = true;
        StandardHideWidgets = true;
      };

      loginwindow = {
        GuestEnabled = false;
        SHOWFULLNAME = false;
      };

      NSGlobalDomain = {
        "com.apple.sound.beep.feedback" = 0; # no sound when changing the volume
        "com.apple.swipescrolldirection" = true; # natural scrolling
        AppleInterfaceStyle = null; # light/dark follows the system
        AppleKeyboardUIMode = 3; # Tab moves focus to every control
        ApplePressAndHoldEnabled = true; # hold a key for accents instead of repeating
        InitialKeyRepeat = 15; # 225 ms, the shortest the UI allows
        KeyRepeat = 3; # 45 ms
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
        NSNavPanelExpandedStateForSaveMode = true; # expanded save dialogs
        NSNavPanelExpandedStateForSaveMode2 = true;
      };

      CustomUserPreferences = {
        ".GlobalPreferences".AppleSpacesSwitchOnActivate = true; # switching to an app goes to its Space
        NSGlobalDomain.WebKitDeveloperExtras = true; # "Inspect Element" in web views
        "com.apple.AdLib".allowApplePersonalizedAdvertising = false;
        "com.apple.ImageCapture".disableHotPlug = true; # Photos doesn't open when a phone connects
        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true;
          DSDontWriteUSBStores = true;
        };
      };
    };

    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToEscape = true;
    };
  };

  security.pam.services.sudo_local.touchIdAuth = true;
  programs.zsh.enable = true;
}
