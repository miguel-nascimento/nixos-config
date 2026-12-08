# OptChat's memory server (whitebase/optchat): the one copy of the chat every
# Claude Code session on every Mac logs to and reads from. It replaced the
# files in ~/notes/memory that LiveSync merged between Macs, which forked the
# message ids. Caddy serves it at https://memory.miguelnascimento.dev (LAN and
# tailnet only, caddy.nix); every route but /health needs the bearer token.
#
# It runs from the whitebase checkout, next to the hooks that talk to it, and
# its `claude -p` compactions use this Mac's Claude Code login. Once a day it
# puts a backup in the private R2 bucket optchat-backups, encrypted with age to
# the keys below, with this Mac's `wrangler login` (R2 has to be enabled on the
# Cloudflare account first).
{
  config,
  pkgs,
  inputs,
  user,
  ...
}:
let
  home = "/Users/${user}";
  src = "${home}/dev/whitebase/optchat";
  keys = import "${inputs.self}/secrets/keys.nix";
  recipients = pkgs.writeText "optchat-backup-recipients" ''
    ${keys.miguel}
    ${keys.m4-pro}
  '';
  start = pkgs.writeShellScript "optchat" ''
    set -eu
    cd ${src}
    ${pkgs.bun}/bin/bun install --frozen-lockfile --production
    exec ${pkgs.bun}/bin/bun src/server.ts
  '';
in
{
  age.secrets.optchat-token = {
    file = "${inputs.self}/secrets/optchat-token.age";
    owner = user;
  };

  launchd.user.agents.optchat.serviceConfig = {
    ProgramArguments = [ "${start}" ];
    EnvironmentVariables = {
      HOME = home;
      PATH = "${pkgs.bun}/bin:/usr/bin:/bin";
      PORT = "8890";
      OPTCHAT_DB = "${home}/.local/share/optchat/optchat.db";
      OPTCHAT_TOKEN_FILE = config.age.secrets.optchat-token.path;
      OPTCHAT_CLAUDE = "${home}/.local/bin/claude";
      OPTCHAT_AGE = "${pkgs.age}/bin/age";
      OPTCHAT_BACKUP_RECIPIENTS = "${recipients}";
      OPTCHAT_BACKUP_BUCKET = "optchat-backups";
      OPTCHAT_WRANGLER = "${pkgs.wrangler}/bin/wrangler";
      OPTCHAT_BACKUP_KEEP = "7";
    };
    RunAtLoad = true;
    KeepAlive = true;
    StandardOutPath = "${home}/Library/Logs/optchat.log";
    StandardErrorPath = "${home}/Library/Logs/optchat.log";
  };
}
