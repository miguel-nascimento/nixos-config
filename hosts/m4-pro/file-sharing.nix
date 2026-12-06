# macOS file sharing (smbd) with one SMB share, "Casa": a home folder other things put theirs in
# (torrential's downloads go to Casa/torrents). Other Macs mount smb://miguel-m4/Casa (tailnet; miguel-m4-pro.local on the LAN) and sign
# in as miguel. No guests.
#
# smbd needs the account's SMB password hash for that sign-in, which `pwpolicy -u miguel
# -sethashtypes SMB-NT on` plus setting the same password again turned on (done once by hand,
# 2026-12-05). smbd is started by launchd on demand at :445, on every address.
{
  config,
  lib,
  user,
  ...
}:
let
  cfg = config.services.fileSharing;
in
{
  options.services.fileSharing = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "Casa";
      description = "The SMB share's name.";
    };
    dir = lib.mkOption {
      type = lib.types.str;
      default = "/Users/${user}/Casa";
      description = "The folder the share serves.";
    };
  };

  config.system.activationScripts.postActivation.text = ''
    install -d -o ${user} -g staff ${cfg.dir}
    launchctl enable system/com.apple.smbd
    launchctl print system/com.apple.smbd >/dev/null 2>&1 \
      || launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.smbd.plist
    # Before Casa, torrential's downloads were shared on their own
    if sharing -l | grep -q '^name:[[:space:]]*Torrents$'; then sharing -r Torrents; fi
    sharing -l | grep -q '^path:[[:space:]]*${cfg.dir}$' \
      || sharing -a ${cfg.dir} -S ${cfg.name} -s 001 -g 000
  '';
}
