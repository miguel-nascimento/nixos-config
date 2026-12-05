_: {
  programs.keychain = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
    keys = [ "id_ed25519" ];
  };
}
