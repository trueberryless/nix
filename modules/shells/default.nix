# Each shell is a zsh wrapper named dev-<name>: `dev-node -c 'pnpm build'`
{ pkgs, lib, ... }:
let
  mkShell =
    name:
    { packages, env ? { }, init ? [ ] }:
    pkgs.runCommand "dev-${name}" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
      mkdir -p $out/bin
      ln -s ${pkgs.zsh}/bin/zsh $out/bin/dev-${name}
      wrapProgram $out/bin/dev-${name} \
        --prefix PATH : ${lib.makeBinPath (packages ++ [ pkgs.zsh ])} \
        --set DEV_SHELL ${name} \
        ${lib.concatMapStringsSep " " (k: "--set ${k} \"${env.${k}}\"") (lib.attrNames env)} \
        ${lib.concatMapStringsSep " " (line: "--run ${lib.escapeShellArg line}") init}
    '';

  pnpmInit = [
    ''export PNPM_HOME="$HOME/Library/pnpm"''
    ''export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH"''
  ];
in
lib.mapAttrsToList mkShell {
  go = {
    packages = with pkgs; [ delve go golangci-lint gopls gotools ];
    init = [
      ''export GOPATH="$HOME/go" GOBIN="$HOME/go/bin" GOMODCACHE="$HOME/go/pkg/mod"''
      ''export GOCACHE="$HOME/.cache/go-build"''
    ];
  };
  node = {
    packages = with pkgs; [ bun corepack nodejs_26 ];
    init = pnpmInit;
  };
  node24 = {
    packages = with pkgs; [ bun corepack nodejs_24 ];
    init = pnpmInit;
  };
  python = {
    packages = with pkgs; [ python3 uv ];
    init = [
      ''export UV_TOOL_DIR="$HOME/.local/share/uv/tools" UV_TOOL_BIN_DIR="$HOME/.local/bin"''
      ''export PATH="$UV_TOOL_BIN_DIR:$PATH"''
    ];
  };
}
