# m5: the daily laptop
{ pkgs, ... }:
{
  # Nightjar, to play on the Windows PC running Rubylight
  environment.systemPackages = [ (pkgs.callPackage ./nightjar.nix { }) ];
}
