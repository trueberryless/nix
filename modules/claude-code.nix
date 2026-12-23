# Claude Code may do anything locally but nothing online: its shell commands run in
# the macOS sandbox and can't reach any credential, so pushes, API writes and
# publishes fail. Reading the web still works. See dotfiles/claude/README.md.
{ pkgs, lib, username, ... }:
let
  home = "/Users/${username}";

  # A fine-grained GitHub token that can only read. git and gh in Claude's shell use
  # it instead of my own login.
  readonlyToken = "${home}/.config/github-readonly/token";
  readonlyGhConfig = "${home}/.cache/claude-gh";

  claudeConfig = "${home}/.config/nix/dotfiles/claude";

  credentialFiles = [
    "~/.config/gh"
    "~/.docker/config.json"
    "~/.git-credentials"
    "~/.netrc"
    "~/.npmrc"
    "~/.ssh"
    "~/Library/Application Support/Firefox"
    "~/Library/Application Support/Google/Chrome"
    "~/Library/Application Support/zen"
    "~/Library/Cookies"
    "~/Library/Keychains"
    "~/Library/Preferences/.wrangler"
    "~/Library/Preferences/netlify"
  ];

  credentialEnvVars = [
    "CLOUDFLARE_API_TOKEN"
    "GH_TOKEN"
    "GITHUB_TOKEN"
    "NETLIFY_AUTH_TOKEN"
    "NODE_AUTH_TOKEN"
    "NPM_TOKEN"
    "SSH_AUTH_SOCK"
  ];

  # Passed as GIT_CONFIG_{COUNT,KEY_n,VALUE_n}. SSH can't leave the sandbox, so
  # GitHub's SSH remotes fetch over HTTPS with the read-only token.
  gitConfig = [
    [ "credential.helper" "" ]
    [
      "credential.https://github.com.helper"
      "!f() { test \"$1\" = get && printf 'username=x-access-token\\npassword=%s\\n' \"$(cat ${readonlyToken})\"; }; f"
    ]
    [ "url.https://github.com/.insteadOf" "git@github.com:" ]
  ];

  gitEnv =
    { GIT_CONFIG_COUNT = toString (builtins.length gitConfig); }
    // lib.listToAttrs (
      lib.concatLists (
        lib.imap0 (i: kv: [
          (lib.nameValuePair "GIT_CONFIG_KEY_${toString i}" (builtins.elemAt kv 0))
          (lib.nameValuePair "GIT_CONFIG_VALUE_${toString i}" (builtins.elemAt kv 1))
        ]) gitConfig
      )
    );

  managedSettings = pkgs.writeText "claude-code-local-only.json" (
    builtins.toJSON {
      env = gitEnv // {
        GH_CONFIG_DIR = readonlyGhConfig;
        GIT_TERMINAL_PROMPT = "0";
        # Go tools like gh verify TLS through macOS, which the sandbox blocks
        SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      };

      attribution = {
        commit = "";
        pr = "";
      };
      includeCoAuthoredBy = false;

      sandbox = {
        enabled = true;
        failIfUnavailable = true;
        allowUnsandboxedCommands = false;
        autoAllowBashIfSandboxed = true;
        excludedCommands = lib.concatMap (shell: [
          "${shell} -c 'pnpm test:e2e'"
          "${shell} -c 'pnpm install --frozen-lockfile --ignore-scripts --ignore-pnpmfile'"
        ]) [ "dev-node" "dev-node24" ];

        credentials = {
          files = map (path: { inherit path; mode = "deny"; }) credentialFiles;
          envVars = map (name: { inherit name; mode = "deny"; }) credentialEnvVars;
        };

        filesystem.allowWrite = [
          "/private/tmp/pnpm-dir-locks-501"
          "/private/tmp/pnpm-modules-swaps-501"
          "/private/tmp/pnpm-store-operation-locks-501"
          "~/.bun"
          "~/.cache"
          "~/.config/nix"
          "~/.local/share/uv"
          "~/.npm"
          "~/Library/Caches"
          "~/Library/pnpm"
          "~/go"
          "~/repos"
        ];

        network = {
          allowLocalBinding = true;
          allowUnixSockets = [
            "/nix/var/nix/daemon-socket/socket"
            "${home}/.local/state/ssh-signing/agent.sock"
          ];
          # Any host over HTTPS, nothing else: no SSH anywhere, whatever key the
          # signing agent holds. Other ports fail instead of asking.
          strictAllowlist = true;
          allowedDomains = [ "*:443" ];
        };
      };

      permissions = {
        disableBypassPermissionsMode = "disable";
        deny = [
          # Built-in tools run outside the sandbox
          "Read(~/.config/gh/**)"
          "Read(~/.docker/config.json)"
          "Read(~/.git-credentials)"
          "Read(~/.netrc)"
          "Read(~/.npmrc)"
          "Read(~/.ssh/**)"
          "Read(~/Library/Keychains/**)"
          "Read(~/Library/Preferences/.wrangler/**)"
          "Read(~/Library/Preferences/netlify/**)"
          # Tools that act online as me
          "RemoteTrigger"
          "mcp__Claude_Browser__browser_batch"
          "mcp__Claude_Browser__computer"
          "mcp__Claude_Browser__form_input"
          "mcp__Claude_Browser__javascript_tool"
          "mcp__claude-artifacts"
          "mcp__claude-in-chrome"
          "mcp__computer-use"
          # Clear errors for the common cases; the sandbox is what enforces them
          "Bash(gh * create *)"
          "Bash(gh * merge *)"
          "Bash(git push *)"
          "Bash(npm publish *)"
          "Bash(pnpm publish *)"
          "Bash(security *)"
        ];
      };
    }
  );

  # Merged into ~/.claude/settings.json instead of linked, so `claude plugin` and
  # Rex can still write to it
  pluginSettings = pkgs.writeText "claude-code-plugins.json" (
    builtins.toJSON {
      extraKnownMarketplaces = {
        wind-down.source = {
          source = "github";
          repo = "trueberryless/wind-down";
        };
        googlechrome.source = {
          source = "github";
          repo = "GoogleChrome/modern-web-guidance";
        };
      };
      enabledPlugins = {
        "wind-down@wind-down" = true;
        "modern-web-guidance@googlechrome" = true;
      };
    }
  );
in
{
  system.activationScripts.postActivation.text = ''
    dir="/Library/Application Support/ClaudeCode/managed-settings.d"
    install -d -m 755 "$dir"
    rm -f "$dir/50-github-bot.json"
    install -m 644 ${managedSettings} "$dir/50-local-only.json"
  '';

  home-manager.users.${username} =
    { lib, ... }:
    {
      # dotfiles/claude is a private submodule, so it's linked from the checkout
      # instead of going through the Nix store. Each rule and skill gets its own
      # link, so other tools can still add skills next to them.
      home.activation.claudeConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        src=${claudeConfig}
        if [ -f "$src/CLAUDE.md" ]; then
          ln -sfn "$src/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
          for dir in rules skills; do
            mkdir -p "$HOME/.claude/$dir"
            for link in "$HOME/.claude/$dir"/*; do
              if [ -L "$link" ] && [ ! -e "$link" ]; then rm "$link"; fi
            done
            for entry in "$src/$dir"/*; do
              target="$HOME/.claude/$dir/$(basename "$entry")"
              if [ -d "$target" ] && [ ! -L "$target" ]; then
                find "$target" -type l -lname '/nix/store/*' -delete
                find "$target" -depth -type d -empty -delete
              fi
              ln -sfn "$entry" "$target"
            done
          done
        else
          echo "claudeConfig: $src is empty, run git submodule update --init" >&2
        fi
      '';

      home.activation.claudeReadonlyGh = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p ${readonlyGhConfig}
        if [ -r ${readonlyToken} ]; then
          printf 'github.com:\n    git_protocol: https\n    oauth_token: %s\n' \
            "$(tr -d '[:space:]' < ${readonlyToken})" > ${readonlyGhConfig}/hosts.yml
          chmod 600 ${readonlyGhConfig}/hosts.yml
        else
          rm -f ${readonlyGhConfig}/hosts.yml
        fi
      '';

      home.activation.claudePlugins = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        settings="$HOME/.claude/settings.json"
        mkdir -p "$HOME/.claude"
        [ -s "$settings" ] || echo '{}' > "$settings"
        tmp="$(mktemp)"
        ${lib.getExe pkgs.jq} --slurpfile p ${pluginSettings} '
          .extraKnownMarketplaces = ((.extraKnownMarketplaces // {}) + $p[0].extraKnownMarketplaces)
          | .enabledPlugins = ((.enabledPlugins // {}) + $p[0].enabledPlugins)
        ' "$settings" > "$tmp" && mv "$tmp" "$settings"
      '';
    };
}
