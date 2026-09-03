{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  undmg,
  makeWrapper,
}:

let
  sources = import ./sources.nix { inherit fetchurl; };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");
  pname = "lightmakeslicer";
  inherit (source) version src;
in
stdenvNoCC.mkDerivation {
  inherit pname version src;

  nativeBuildInputs = [
    undmg
    makeWrapper
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications $out/bin
    cp -R LightMakeSlicer.app $out/Applications
    makeWrapper $out/Applications/LightMakeSlicer.app/Contents/MacOS/LightMakeSlicer $out/bin/lightmakeslicer

    runHook postInstall
  '';

  # LightMakeSlicer is notarized and signed; don't modify the binary.
  dontFixup = true;

  passthru.updateScript = ./update.sh;

  meta = {
    description = "3D printing slicer for LightMake L4 printers, based on OrcaSlicer";
    longDescription = ''
      LightMake Slicer is open-source desktop slicing software for the
      LightMake L4 3D printer. It is a fork of OrcaSlicer with project-based
      workflow, multi-device task distribution, and print farm management
      features.
    '';
    homepage = "https://lightmake.tech/pages/download";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ deftdawg ];
    mainProgram = "lightmakeslicer";
    platforms = [
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
