# nix

![Built with Nix](./docs/built-with-nix-badge.svg)
[![Netlify Status](https://api.netlify.com/api/v1/badges/43cc5d10-6e0d-4fb0-8664-91eceabe90ae/deploy-status)](https://app.netlify.com/projects/felix-nix/deploys)

My macOS setup with [nix-darwin](https://github.com/nix-darwin/nix-darwin) and [home-manager](https://github.com/nix-community/home-manager): apps, system settings, shell, git and dev shells.

## Set up a new Mac

Install Nix and Homebrew. Answer "no" when the Nix installer offers `--determinate`.

```bash
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Clone this repo to `~/.config/nix` and apply it once:

```bash
git clone https://github.com/trueberryless/nix ~/.config/nix
```

```bash
sudo nix run nix-darwin --extra-experimental-features 'nix-command flakes' -- switch --flake ~/.config/nix#shai-hulud
```

Then finish the parts that hold secrets or need a click in System Settings:

1. Create SSH keys for logging in to [GitHub](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent) and [Tangled](https://tangled.org/docs/quick-start/) at `~/.ssh/github` and `~/.ssh/tangled`.
2. Create one more key, `~/.ssh/signing`, for signing commits. Add it to GitHub as a _Signing key_ only, never as an _Authentication key_, and to Tangled with only the `sign` usage. Then log out and back in, so the signing agent loads it.

   ```bash
   ssh-keygen -t ed25519 -C signing -f ~/.ssh/signing
   ```

3. Run `gh auth login`, then fetch the `dotfiles/claude` submodule and switch again:

   ```bash
   git -C ~/.config/nix submodule update --init && nix-switch
   ```

4. Put machine-specific git settings in `~/.gitconfig.local`. The shared config includes it, and it never gets committed.
5. In _System Settings > Privacy & Security_, allow `randwall` to control Finder and System Events (_Automation_), give `Tinycast` and `ClipBook` _Accessibility_, and give `iTerm2` _Full Disk Access_.

## Everyday use

| Command | What it does |
| --- | --- |
| `nix-switch` | Applies the config. It runs `sudo` itself. |
| `nix-update` | Updates the flake inputs in `flake.lock`. |
| `nix-gc` | Deletes old generations. |
| `dev-node`, `dev-node24`, `dev-go`, `dev-python` | Opens a shell with that toolchain, or runs one command with `-c '...'`. |
| `git prune-local` | Deletes local branches whose remote branch is gone. |

## What's where

| Path | Contents |
| --- | --- |
| [`flake.nix`](./flake.nix) | Inputs, hostname and the list of modules |
| [`modules/apps.nix`](./modules/apps.nix) | Apps and CLI tools from nixpkgs |
| [`modules/homebrew.nix`](./modules/homebrew.nix) | Apps from Homebrew, mostly GUI apps that nixpkgs lacks |
| [`modules/system.nix`](./modules/system.nix) | macOS settings: Finder, Dock, keyboard, trackpad |
| [`modules/home-manager.nix`](./modules/home-manager.nix) | Dotfiles linked into the home folder |
| [`modules/shells`](./modules/shells) | The `dev-*` shells |
| [`modules/signing.nix`](./modules/signing.nix) | An `ssh-agent` that only signs commits |
| [`modules/claude-code.nix`](./modules/claude-code.nix) | Claude Code's sandbox, so it can't change anything online |
| `dotfiles/claude` | Claude Code instructions, rules and skills, as a submodule |
| [`dotfiles`](./dotfiles) | zsh, aliases, prompt, git and jj config |

To change something, look up the option first:

- [nix-darwin options](https://nix-darwin.github.io/nix-darwin/manual/) for everything under `system`, `homebrew` and `launchd`
- [home-manager options](https://nix-community.github.io/home-manager/options.xhtml) for everything under `home`
- [macOS defaults](https://macos-defaults.com/) for what a `defaults` key does, before adding it to `CustomUserPreferences`
- [NixOS Search](https://search.nixos.org/packages) for packages, and [Homebrew Formulae](https://formulae.brew.sh/) for casks

## Troubleshooting

If home-manager files stop updating, check that `~/.local` belongs to you and not to root:

```bash
sudo chown -R "$(whoami)":staff ~/.local
```

Don't run `nix-switch` as root. Root doesn't load `~/.alias`, so the alias doesn't exist there.

## Resources

I want to express my heartfelt gratitude to everyone who contributes to the Nix ecosystem.

### Blog posts and documentation

- [NixOS & Flakes Book - An unofficial book for beginners][this-cute-world] - [Ryan Yin][ryan4yin]
- [Blog: "Managing dotfiles on macOS with Nix"][davi-home-manager] - [Davis Haupt][davish]

### Repositories

- [Nix][nix]
- [Determinate Systems][determinate-systems]
- [Home Manager][home-manager]
- [nix.dev][nix-dev]
- [Nix Darwin Kickstarter][nix-darwin-kickstarter] - [Ryan Yin][ryan4yin]
- [Homebrew][homebrew]
- [Zero to Nix][zero-to-nix]

[this-cute-world]: https://nixos-and-flakes.thiscute.world/
[davi-home-manager]: https://davi.sh/blog/2024/02/nix-home-manager/

[davish]: https://github.com/davish/
[ryan4yin]: https://github.com/ryan4yin

[nix]: https://github.com/NixOS/nix
[nix-dev]: https://github.com/nixos/nix.dev
[homebrew]: https://github.com/Homebrew/brew
[home-manager]: https://github.com/nix-community/home-manager
[zero-to-nix]: https://github.com/DeterminateSystems/zero-to-nix
[determinate-systems]: https://github.com/DeterminateSystems/nix-installer
[nix-darwin-kickstarter]: https://github.com/ryan4yin/nix-darwin-kickstarter
