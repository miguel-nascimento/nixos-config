# torrential (github.com/nexxeln/torrential): find a film or show, press Play, and it streams
# while the torrent downloads. It never seeds. The engine runs here as a server: it listens on
# every address at :47919, and only paired devices get past the pairing page. Pair one with
# `torrential devices add` on this Mac, then open http://miguel-m4-pro:47919 on the tailnet.
#
# What `torrential get` keeps lands in ~/Torrents, which macOS file sharing serves over SMB as
# "Torrents" (smb://miguel-m4-pro/Torrents, as miguel): other Macs open the original files in
# IINA, untouched (the web app re-encodes audio to AAC stereo and ASS subtitles to WebVTT). Plays
# (watch while it downloads) are a 20 GiB cache in ~/.local/share/torrential/plays, not shared.
#
# No Caddy in front: the engine trusts anything that reaches it over 127.0.0.1, so a reverse
# proxy here would let everyone past pairing.
#
# Settings live in ~/.config/torrential/config.yaml (`torrential setup` edits them). The first
# start writes it: downloads to ~/Torrents, and releases ranked for a 4K screen with no size cap
# (the best release, not one sized for this lid-closed Mac). `updates` must stay notify or off:
# the binary is in the store.
{ pkgs, user, ... }:
let
  torrents = "/Users/${user}/Torrents";
  config = pkgs.writeText "torrential-config.yaml" ''
    downloads:
      dir: ${torrents}
    preferences:
      screen: tv-4k
      max_size: none
  '';
  start = pkgs.writeShellScript "torrential" ''
    mkdir -p ${torrents} ~/.config/torrential
    [ -e ~/.config/torrential/config.yaml ] || install -m 600 ${config} ~/.config/torrential/config.yaml
    exec ${torrential}/bin/torrential daemon run --service --server --http-port 47919
  '';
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
    ProgramArguments = [ "${start}" ];
    RunAtLoad = true;
    KeepAlive = true;
    StandardOutPath = "/Users/${user}/Library/Logs/torrential.log";
    StandardErrorPath = "/Users/${user}/Library/Logs/torrential.log";
  };

  # macOS file sharing (smbd) with one SMB-only share, no guests. A Mac signs in as miguel; smbd
  # needs the account's SMB password hash for that, which `pwpolicy -u miguel -sethashtypes
  # SMB-NT on` plus setting the same password again turns on (done once by hand).
  system.activationScripts.postActivation.text = ''
    install -d -o ${user} -g staff ${torrents}
    launchctl enable system/com.apple.smbd
    launchctl print system/com.apple.smbd >/dev/null 2>&1 \
      || launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.smbd.plist
    sharing -l | grep -q '^path:.*${torrents}$' \
      || sharing -a ${torrents} -S Torrents -s 001 -g 000
  '';
}
