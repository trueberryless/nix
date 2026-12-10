# A separate ssh-agent that holds only ~/.ssh/signing, a key registered on GitHub and
# Tangled for signing but not for login. Git and jj sign through it, so Claude can
# sign commits without ever reading a key file, and the key can't push anywhere.
{ pkgs, username, ... }:
let
  home = "/Users/${username}";
  dir = "${home}/.local/state/ssh-signing";
  socket = "${dir}/agent.sock";

  startAgent = pkgs.writeShellScript "ssh-signing-agent" ''
    mkdir -p ${dir} ${home}/.config/git
    chmod 700 ${dir}
    rm -f ${socket}
    /usr/bin/ssh-agent -D -a ${socket} &
    agent=$!
    for _ in $(seq 50); do [ -S ${socket} ] && break; sleep 0.1; done
    if [ -f ${home}/.ssh/signing ]; then
      export SSH_AUTH_SOCK=${socket}
      /usr/bin/ssh-add --apple-use-keychain ${home}/.ssh/signing </dev/null
      /usr/bin/ssh-add -L > ${home}/.config/git/signing.pub
    fi
    wait "$agent"
  '';

  # gpg.ssh.program for git and jj
  gitSshSign = pkgs.writeShellScriptBin "git-ssh-sign" ''
    SSH_AUTH_SOCK=${socket} exec /usr/bin/ssh-keygen "$@"
  '';
in
{
  environment.systemPackages = [ gitSshSign ];

  launchd.user.agents.ssh-signing = {
    serviceConfig = {
      ProgramArguments = [ "${startAgent}" ];
      RunAtLoad = true;
      KeepAlive = true;
      StandardErrorPath = "/tmp/ssh-signing-agent.log";
    };
  };
}
