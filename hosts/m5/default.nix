# m5: the daily laptop
{ lib, pkgs, ... }:
let
  # Apps copied out of GitHub release DMGs, pinned in apps.json. To update
  # them, run ./update-apps.sh (nix flake update can't reach these).
  # The DMGs are APFS images, which undmg can't read. Unsigned apps are fine
  # from the store (no quarantine flag).
  #
  # - moonlight: Nonary's Moonlight fork (VRR, PyroWave, DualSense haptics),
  #   to play on the Windows PC. Only the nightlies ship a macOS build.
  # - nightjar: the client made for the PC's Rubylight host. Mac VRR is off
  #   by default; NIGHTJAR_MAC_VRR=1 turns it on.
  dmgApp =
    pname: pin:
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname;
      version = lib.removePrefix "v" pin.version;
      src = pkgs.fetchurl { inherit (pin) url sha256; };
      nativeBuildInputs = [ pkgs._7zz ];
      unpackPhase = "7zz x -snld $src >/dev/null";
      installPhase = ''
        mkdir -p "$out/Applications"
        cp -R "$(find . -maxdepth 3 -name '${pin.app}' | head -1)" "$out/Applications/"
      '';
    };
in
{
  environment.systemPackages = lib.mapAttrsToList dmgApp (lib.importJSON ./apps.json);
}
