{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nightjar";
  version = "7.4.2";

  src = fetchurl {
    url = "https://github.com/RamazanKara/nightjar/releases/download/v${finalAttrs.version}/nightjar-desktop-${finalAttrs.version}-macos-universal.dmg";
    hash = "sha256-fztlQbaA+xNNGqn4kSi8LsGr9MebnfdLUxGPx+QLKRc=";
  };

  # An APFS image, which undmg can't read
  nativeBuildInputs = [ _7zz ];

  sourceRoot = ".";
  unpackPhase = ''
    runHook preUnpack
    7zz x -snld $src >/dev/null
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R Nightjar.app $out/Applications/
    runHook postInstall
  '';

  meta = {
    description = "Game-streaming client for Rubylight, Sunshine, Apollo and other Moonlight hosts";
    homepage = "https://ramazankara.github.io/nightjar/";
    changelog = "https://github.com/RamazanKara/nightjar/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.platforms.darwin;
    mainProgram = "nightjar";
  };
})
