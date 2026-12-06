# m5: the daily laptop
{ pkgs, ... }:
{
  # Nightjar, to play on the Windows PC running Rubylight
  environment.systemPackages = [ (pkgs.callPackage ./nightjar.nix { }) ];

  # Nightjar's real VRR on the Mac (a port of Nonary's moonlight-qt) is off
  # unless this is set, and upstream hasn't tested it on a screen yet. Set for
  # the login session so it reaches the app when opened from Finder or Raycast.
  launchd.user.envVariables.NIGHTJAR_MAC_VRR = "1";
}
