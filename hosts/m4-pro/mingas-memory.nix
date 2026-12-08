# Mingas memory (whitebase/mingas-memory; was OptChat): the one copy of the
# chat every Claude Code session on every Mac logs to and reads from. It
# replaced the files in ~/notes/memory that LiveSync merged between Macs, which
# forked the message ids. Caddy serves it at https://memory.miguelnascimento.dev
# (LAN and tailnet only, caddy.nix); every route but /health needs the bearer token.
#
# It runs from the whitebase checkout, next to the hooks that talk to it, and
# its `claude -p` compactions use this Mac's Claude Code login. Once a day it
# puts a backup in the private R2 bucket mingas-memory-backups (10-day expiry
# rule, at most 7 copies and 4 GB: R2 is free to 10 GB), encrypted with age to
# the keys below, with this Mac's `wrangler login`.
{
  config,
  pkgs,
  inputs,
  user,
  ...
}:
let
  home = "/Users/${user}";
  src = "${home}/dev/whitebase/mingas-memory";
  keys = import "${inputs.self}/secrets/keys.nix";
  recipients = pkgs.writeText "mingas-memory-backup-recipients" ''
    ${keys.miguel}
    ${keys.m4-pro}
  '';
  start = pkgs.writeShellScript "mingas-memory" ''
    set -eu
    cd ${src}
    ${pkgs.bun}/bin/bun install --frozen-lockfile --production
    exec ${pkgs.bun}/bin/bun src/server.ts
  '';
in
{
  age.secrets.mingas-memory-token = {
    file = "${inputs.self}/secrets/mingas-memory-token.age";
    owner = user;
  };

  launchd.user.agents.mingas-memory.serviceConfig = {
    ProgramArguments = [ "${start}" ];
    EnvironmentVariables = {
      HOME = home;
      PATH = "${pkgs.bun}/bin:/usr/bin:/bin";
      PORT = "8890";
      MINGAS_MEMORY_DB = "${home}/.local/share/mingas-memory/mingas-memory.db";
      MINGAS_MEMORY_TOKEN_FILE = config.age.secrets.mingas-memory-token.path;
      MINGAS_MEMORY_CLAUDE = "${home}/.local/bin/claude";
      MINGAS_MEMORY_AGE = "${pkgs.age}/bin/age";
      MINGAS_MEMORY_BACKUP_RECIPIENTS = "${recipients}";
      MINGAS_MEMORY_BACKUP_BUCKET = "mingas-memory-backups";
      MINGAS_MEMORY_WRANGLER = "${pkgs.wrangler}/bin/wrangler";
      MINGAS_MEMORY_BACKUP_KEEP = "7";
    };
    RunAtLoad = true;
    KeepAlive = true;
    StandardOutPath = "${home}/Library/Logs/mingas-memory.log";
    StandardErrorPath = "${home}/Library/Logs/mingas-memory.log";
  };
}
