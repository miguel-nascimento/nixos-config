# m5: the daily laptop
{ pkgs, ... }:
{
  # Nightjar, to play on the Windows PC running Rubylight. Mac VRR is off by
  # default; NIGHTJAR_MAC_VRR=1 turns it on.
  environment.systemPackages = [ (pkgs.callPackage ./nightjar.nix { }) ];
}
