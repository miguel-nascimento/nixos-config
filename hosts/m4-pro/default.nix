# The home server: lid closed in a corner, reached over Tailscale.
# Everything it serves sits behind `tailscale serve`, never on the LAN.
{ inputs, ... }:
{
  imports = [
    inputs.agenix.darwinModules.default
    ./obsidian-livesync.nix
    ./notes-sync.nix
    ./home-assistant.nix
    ./zigbee2mqtt.nix
    ./caddy.nix
    ./go2rtc.nix
    ./atuin.nix
    ./emissor-nfse.nix
    ./file-sharing.nix
    ./torrential.nix
    ./mingas-memory.nix
  ];

  power.clamshell = true;
  power.sleep.display = 10;
}
