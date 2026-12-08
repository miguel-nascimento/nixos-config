let
  inherit (import ./keys.nix) miguel m4-pro;
in
{
  "tailscale.age".publicKeys = [ miguel ];
  "cloudflare-dns.age".publicKeys = [
    miguel
    m4-pro
  ];
  "camera-quarto.age".publicKeys = [
    miguel
    m4-pro
  ];
  "couchdb-admin.age".publicKeys = [
    miguel
    m4-pro
  ];
  # Emissor de NFS-e (hosts/m4-pro/emissor-nfse.nix). The .pfx/.p12 is binary, so encrypt the file itself:
  #   age -r "<miguel>" -r "<m4-pro>" -o nfse-certificate.age certificado.pfx
  # and the password with `agenix -e nfse-certificate-password.age`.
  "nfse-certificate.age".publicKeys = [
    miguel
    m4-pro
  ];
  "nfse-certificate-password.age".publicKeys = [
    miguel
    m4-pro
  ];
  # Bearer token of the memory server (hosts/m4-pro/mingas-memory.nix); clients keep it in ~/.config/mingas-memory/token
  "mingas-memory-token.age".publicKeys = [
    miguel
    m4-pro
  ];
}
