{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
  makeWrapper,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nightjar";
  version = "7.4.2";

  src = fetchurl {
    url = "https://github.com/RamazanKara/nightjar/releases/download/v${finalAttrs.version}/nightjar-desktop-${finalAttrs.version}-macos-universal.dmg";
    hash = "sha256-fztlQbaA+xNNGqn4kSi8LsGr9MebnfdLUxGPx+QLKRc=";
  };

  # An APFS image, which undmg can't read
  nativeBuildInputs = [
    _7zz
    makeWrapper
  ];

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
    # Real VRR on the Mac (a port of Nonary's moonlight-qt) is off unless this
    # is set; upstream hasn't tested it on a screen yet
    wrapProgram $out/Applications/Nightjar.app/Contents/MacOS/nightjar \
      --set NIGHTJAR_MAC_VRR 1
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
