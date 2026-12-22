# Small options of our own, so the Mac configs read as settings, not scripts
{
  imports = [
    ./user-activation.nix
    ./raycast.nix
    ./trackpad.nix
    ./openssh.nix
    ./couchdb.nix
    ./clamshell.nix
  ];

  # Determinate manages Nix on macOS, so nix-darwin's nix.gc is disabled.
  # Only expire system generations. Leave user profiles and their rollbacks alone.
  launchd.daemons.nix-weekly-gc.serviceConfig = {
    ProgramArguments = [
      "/bin/sh"
      "-ec"
      ''
        bin=/nix/var/nix/profiles/default/bin
        "$bin/nix-env" --profile /nix/var/nix/profiles/system --delete-generations 14d
        exec "$bin/nix" store gc
      ''
    ];
    StartCalendarInterval = {
      Weekday = 0;
      Hour = 4;
      Minute = 30;
    };
    LowPriorityIO = true;
    ProcessType = "Background";
  };
}
