# torrential (github.com/nexxeln/torrential): find a film or show, press Play, and it streams
# while the torrent downloads. It never seeds. The engine runs here as a server: it listens on
# every address at :47919, and only paired devices get past the pairing page. Pair one with
# `torrential devices add` on this Mac, then open http://miguel-m4-pro:47919 on the tailnet.
#
# Other Macs watch in the browser. `torrential play` (IINA/mpv) only plays from the engine on the
# same machine, so from another Mac `torrential connect miguel-m4-pro --code <code>` drives this
# engine for get/status/pull, and a finished download can be pulled and opened in IINA there.
#
# No Caddy in front: the engine trusts anything that reaches it over 127.0.0.1, so a reverse
# proxy here would let everyone past pairing.
#
# Settings live in ~/.config/torrential/config.yaml (`torrential setup` edits them); downloads
# go to ~/Downloads/torrential. `updates` should stay notify or off: the binary is in the store.
{ pkgs, user, ... }:
let
  version = "0.7.1";
  # The release's own binary: building needs libtorrent, Boost and the web app's bun build
  torrential = pkgs.stdenvNoCC.mkDerivation {
    pname = "torrential";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/nexxeln/torrential/releases/download/v${version}/torrential-aarch64-apple-darwin.tar.gz";
      sha256 = "13d04zv2cr341aaz6sybigf4fp56xpbaibba1c2hypsz3fk8p5v2";
    };
    sourceRoot = ".";
    installPhase = "install -Dm755 torrential $out/bin/torrential";
  };
in
{
  environment.systemPackages = [ torrential ];

  launchd.user.agents.torrential.serviceConfig = {
    ProgramArguments = [
      "${torrential}/bin/torrential"
      "daemon"
      "run"
      "--service"
      "--server"
      "--http-port"
      "47919"
    ];
    RunAtLoad = true;
    KeepAlive = true;
    StandardOutPath = "/Users/${user}/Library/Logs/torrential.log";
    StandardErrorPath = "/Users/${user}/Library/Logs/torrential.log";
  };
}
