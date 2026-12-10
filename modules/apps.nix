{ pkgs, ... }:
{
  environment.systemPackages =
    (with pkgs; [
      aldente
      bitwarden-desktop
      claude-code
      eza
      fastfetch
      git
      go
      google-chrome
      iproute2mac
      iterm2
      jetbrains.datagrip
      jetbrains.idea
      jetbrains.rider
      jujutsu
      lazygit
      lychee
      neovim
      nixd
      oh-my-posh
      opencode
      postman
      tmux
      tree
      zoxide
    ])
    ++ pkgs.callPackage ./shells { };

  nixpkgs.config.allowUnfree = true;
}
